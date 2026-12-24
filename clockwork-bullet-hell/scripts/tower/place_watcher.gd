class_name PlaceWatcher
extends Node
## Where the player chooses to fight (child `Place` of the HabitTracker, which runs it): how far
## from the nearest enemy (DistanceSense), behind cover or not (CoverSense), and near which
## walls. It looks several times a second and makes one note per stretch from where they spent
## most of it. No clear winner, no note.

const CORNER: StringName = &"corner"
const WALL: StringName = &"wall"
const FLOOR: StringName = &"floor"

var _tracker: HabitTracker
var _player: Player
var _rules: TrackingRules
var _distance: DistanceSense
var _cover: CoverSense
var _careless: CarelessPlayers
## Since the last look; also runs while nothing is recorded.
var _since_look: float = 0.0
var _look_left: float = 0.0
var _looks: int = 0
## Question -> answer -> looks in this stretch.
var _counts: Dictionary[StringName, Dictionary] = {}
## The same for the pieces of the situation: a note tells how it was most of the time.
var _situations: Dictionary[StringName, Dictionary] = {}


func setup(tracker: HabitTracker) -> void:
	_tracker = tracker
	_player = tracker.player
	_rules = tracker.rules
	_distance = DistanceSense.new(_player, _rules)
	_cover = CoverSense.new(_player, _rules)
	_careless = CarelessPlayers.new(_player, _rules)


## The fight is over: half a stretch says nothing.
func drop() -> void:
	_begin_stretch()
	_look_left = 0.0
	_since_look = 0.0
	_distance.forget()
	_careless.forget()


func tick(delta: float) -> void:
	_since_look += delta
	if not _tracker.is_recording() or _player.drift != Vector2.ZERO or _player.soaked_left > 0.0:
		return
	_look_left -= delta
	if _look_left > 0.0:
		return
	_look_left += _rules.place_every
	_look()
	if _looks >= roundi(_rules.stretch_time / _rules.place_every):
		_finish()
		_begin_stretch()


func _begin_stretch() -> void:
	_counts.clear()
	_situations.clear()
	_careless.forget_stretch()
	_looks = 0


func _look() -> void:
	_looks += 1
	var at: Dictionary[StringName, StringName] = _tracker.situation()
	for piece in at:
		_count(_situations, piece, at[piece])
	_distance.look(FoeDistance.bodies(_tracker.current_room()), _since_look)
	_careless.stroll(_tracker.current_room().floor_rect(), _since_look)
	_since_look = 0.0
	# Every fight starts there, in a wall and far from the enemies: nobody chose that.
	if _player.global_position.distance_to(_tracker.current_room().entry) <= _rules.door_reach:
		return
	# An inner wall is neither open floor nor a wall to stand at.
	if not _is_fenced() and not _cover.is_beside(_rules.wall_near):
		_count(_counts, &"spot", _spot())
	var distance: StringName = _distance.answer()
	if distance != &"":
		_count(_counts, &"distance", distance)
		_careless.look(_distance.answer_at)
	if _distance.is_settled():
		_count(_counts, &"cover", _cover.answer(_distance.nearest))


## An empty answer: this look says nothing about it.
func _count(counts: Dictionary[StringName, Dictionary], about: StringName, answer: StringName) -> void:
	if answer != &"":
		var answers: Dictionary = counts.get_or_add(about, {})
		answers[answer] = answers.get(answer, 0) + 1


func _finish() -> void:
	var at: Dictionary[StringName, StringName] = {}
	for piece in _situations:
		at[piece] = _rules.most(_situations[piece])
	for question in _counts:
		var answer: StringName = _rules.clear_winner(_counts[question], _looks)
		if answer == &"":
			continue
		match question:
			&"spot":
				_tracker.note(question, answer, [CORNER, WALL, FLOOR], at.duplicate())
			&"cover":
				_tracker.note(question, answer, [CoverSense.BEHIND, CoverSense.OPEN], at.duplicate())
			&"distance":
				_note_distance(answer, at.duplicate())


## In a big room nearly everybody is far from an enemy that never moves. The note says how likely
## each distance was, and there is none if there was hardly a choice.
func _note_distance(answer: StringName, at: Dictionary[StringName, StringName]) -> void:
	var chances: Dictionary[StringName, float] = _careless.chances(answer, _looks)
	if chances.size() > 1 and chances.values().max() <= _rules.most_likely:
		_tracker.note(&"distance", answer, chances.keys(), at, chances)


func _spot() -> StringName:
	var ground: Rect2 = _tracker.current_room().floor_rect()
	var at: Vector2 = _player.global_position
	var beside: bool = minf(at.x - ground.position.x, ground.end.x - at.x) <= _rules.wall_near
	var above: bool = minf(at.y - ground.position.y, ground.end.y - at.y) <= _rules.wall_near
	return CORNER if beside and above else (WALL if beside or above else FLOOR)


## The rail round the Master Mechanism's dial keeps the player away from the walls.
func _is_fenced() -> bool:
	return _tracker.living_enemies().any(func(enemy: Node) -> bool:
		return enemy is MasterMechanism and (enemy as MasterMechanism).phase_index > 0)
