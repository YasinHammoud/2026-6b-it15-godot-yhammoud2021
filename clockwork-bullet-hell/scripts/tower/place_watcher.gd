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
## Since the last look; also runs while nothing is recorded.
var _since_look: float = 0.0
var _look_left: float = 0.0
var _looks: int = 0
## Question -> answer -> looks in this stretch.
var _counts: Dictionary[StringName, Dictionary] = {}


func setup(tracker: HabitTracker) -> void:
	_tracker = tracker
	_player = tracker.player
	_rules = tracker.rules
	_distance = DistanceSense.new(_player, _rules)
	_cover = CoverSense.new(_player, _rules)


## The fight is over: half a stretch says nothing.
func drop() -> void:
	_counts.clear()
	_looks = 0
	_look_left = 0.0
	_since_look = 0.0
	_distance.forget()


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
		_counts.clear()
		_looks = 0


func _look() -> void:
	_looks += 1
	if not _is_fenced():
		_count(&"spot", _spot())
	_distance.look(FoeDistance.bodies(_tracker.current_room()), _since_look)
	_since_look = 0.0
	_count(&"distance", _distance.answer())
	if _distance.is_settled():
		_count(&"cover", _cover.answer(_distance.nearest))


## An empty answer: this look says nothing about it.
func _count(question: StringName, answer: StringName) -> void:
	if answer != &"":
		var answers: Dictionary = _counts.get_or_add(question, {})
		answers[answer] = answers.get(answer, 0) + 1


func _finish() -> void:
	var at: Dictionary[StringName, StringName] = _tracker.situation()  # once: it counts bullets
	for question in _counts:
		var answer: StringName = _most(_counts[question])
		if answer == &"":
			continue
		var possible: Array[StringName] = _possible(question, answer)
		if possible.size() > 1:
			_tracker.note(question, answer, possible, at.duplicate())


## Where they spent most of the stretch, or empty: seen too rarely, or no clear winner.
func _most(answers: Dictionary) -> StringName:
	var seen: int = 0
	var best: StringName = &""
	for answer: StringName in answers:
		seen += answers[answer]
		if best == &"" or answers[answer] > answers[best]:
			best = answer
	if seen < _looks * _rules.least_seen or answers[best] < seen * _rules.clear_share:
		return &""
	return best


func _possible(question: StringName, answer: StringName) -> Array[StringName]:
	match question:
		&"spot":
			return [CORNER, WALL, FLOOR]
		&"cover":
			return [CoverSense.BEHIND, CoverSense.OPEN]
	return _distance.possible(answer, _tracker.current_room().floor_rect())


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
