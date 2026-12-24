class_name CarelessPlayers
extends RefCounted
## How far from the enemies would somebody be who doesn't care? A few imaginary players come in by
## the same door into the same fight (nobody sees them, nothing hits them). Every other one strolls
## through the room, the rest fidget and hardly get away from the door. Their stretches are judged
## like the real one, so a note can say how likely each answer was (used by PlaceWatcher). Counting
## free places is not enough: the little ring close to an enemy is quickly walked through, and
## hardly anybody stays there for most of a stretch by chance.

## Steps through places so that any few in a row are spread out (the R2 sequence).
const SPREAD := Vector2(0.7548777, 0.5698403)
const TRIES: int = 4

var _player: Player
var _rules: TrackingRules
var _spots: PackedVector2Array = []
var _goals: PackedVector2Array = []
var _rests: PackedFloat32Array = []
## For each of them: answer -> looks in this stretch.
var _counts: Array[Dictionary] = []
## The number of the last place that was picked. No random numbers: the game's own stay as they are.
var _place: int = 0


func _init(player: Player, rules: TrackingRules) -> void:
	_player = player
	_rules = rules


## The next fight begins at its own door.
func forget() -> void:
	_spots.clear()
	forget_stretch()


func forget_stretch() -> void:
	_counts.clear()


func stroll(ground: Rect2, delta: float) -> void:
	if _spots.is_empty():
		_come_in(ground)
	for i in _spots.size():
		if _rests[i] > 0.0:
			_rests[i] -= delta
			continue
		_spots[i] = _spots[i].move_toward(_goals[i], _player.stats.move_speed * delta)
		if _spots[i] == _goals[i]:
			_go_on(i, ground)


## `answer_at` tells the answer for a place.
func look(answer_at: Callable) -> void:
	_counts.resize(_spots.size())
	for i in _spots.size():
		var there: StringName = answer_at.call(_spots[i])
		_counts[i][there] = _counts[i].get(there, 0) + 1


## The answers that were possible, `given` always among them, and how likely each was: the share
## of them that got it, among those that got any.
func chances(given: StringName, looks: int) -> Dictionary[StringName, float]:
	var won: Dictionary[StringName, int] = {given: 0}
	var judged: int = 0
	for counts in _counts:
		var answer: StringName = _rules.clear_winner(counts, looks)
		if answer != &"":
			won[answer] = won.get(answer, 0) + 1
			judged += 1
	var found: Dictionary[StringName, float] = {}
	for answer in won:
		found[answer] = snappedf(float(won[answer]) / maxi(judged, 1), 0.01)
	return found


func _come_in(ground: Rect2) -> void:
	_spots.resize(_rules.careless_players)
	_goals.resize(_rules.careless_players)
	_rests.resize(_rules.careless_players)
	for i in _spots.size():
		_spots[i] = _player.global_position
		_go_on(i, ground)
		_rests[i] = _rules.careless_rest * i / _spots.size()


func _go_on(i: int, ground: Rect2) -> void:
	if i % 2 == 0:
		_goals[i] = _next_place(ground)
		_rests[i] = _rules.careless_rest
	else:
		_place += 1
		var way := Vector2.from_angle(TAU * fmod(_place * SPREAD.x, 1.0))
		_goals[i] = (_spots[i] + way * _rules.careless_step).clamp(ground.position, ground.end)


## Somewhere on the free floor.
func _next_place(ground: Rect2) -> Vector2:
	var query := PhysicsPointQueryParameters2D.new()
	query.collision_mask = EnemyBrain.WALK_LAYERS
	for i in TRIES:
		_place += 1
		query.position = ground.position + ground.size * Vector2(fmod(_place * SPREAD.x, 1.0), fmod(_place * SPREAD.y, 1.0))
		if _player.get_world_2d().direct_space_state.intersect_point(query, 1).is_empty():
			break
	return query.position
