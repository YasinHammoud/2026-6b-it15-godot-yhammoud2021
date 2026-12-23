class_name DistanceSense
extends RefCounted
## How far the player is from the nearest enemy, as an answer for the PlaceWatcher. It only
## answers when that is the player's doing. An enemy that just came into the room gets the time it
## needs to walk to where it wants to be. One that charged or searched for them also has to have
## been there again, or the player has to have gone somewhere since.

const CLOSE: StringName = &"close"
const MIDDLE: StringName = &"middle"
const FAR: StringName = &"far"

## The enemy next to the player at the last look, or null.
var nearest: Node2D
var _player: Player
var _rules: TrackingRules
var _foes: Array[Node2D] = []
var _nearest_id: int = 0
## Enemy (instance id) -> seconds it still has to get to its place.
var _on_the_way: Dictionary[int, float] = {}
## Enemy -> where the player was when it last came near by itself.
var _came_to: Dictionary[int, Vector2] = {}
## > 0: the nearest enemy is another one, but not because the player went somewhere.
var _settle_left: float = 0.0


func _init(player: Player, rules: TrackingRules) -> void:
	_player = player
	_rules = rules


func forget() -> void:
	nearest = null
	_foes.clear()
	_nearest_id = 0
	_on_the_way.clear()
	_came_to.clear()
	_settle_left = 0.0


## `delta` is the time since the last look.
func look(foes: Array[Node2D], delta: float) -> void:
	_foes = foes
	_settle_left -= delta
	nearest = _nearest_to(_player.global_position)
	var before: Dictionary[int, float] = _on_the_way
	_on_the_way = {}
	for foe in foes:
		var id: int = foe.get_instance_id()
		var is_busy: bool = FoeDistance.is_busy(foe, _player)
		_on_the_way[id] = _time_left(foe, before.get(id, -1.0), is_busy, delta)
		if foe == nearest and (is_busy or not before.has(id)):
			_settle_left = _rules.settle_time
	if _nearest_id != 0 and not _on_the_way.has(_nearest_id):
		_settle_left = _rules.settle_time  # it fell
	_nearest_id = nearest.get_instance_id() if nearest else 0


## How long this enemy may still need to its place; `before` is below 0 for one that is new.
func _time_left(foe: Node2D, before: float, is_busy: bool, delta: float) -> float:
	var id: int = foe.get_instance_id()
	var at: Vector2 = _player.global_position
	var came_itself: bool = is_busy or FoeDistance.is_searching(foe)
	if came_itself:
		_came_to[id] = at
	elif _came_to.has(id) and (_answer_at(at, foe) == MIDDLE or at.distance_to(_came_to[id]) > _rules.distance_band):
		_came_to.erase(id)
	if came_itself or before < 0.0:
		return maxf(_rules.settle_time, FoeDistance.time_to_place(foe, foe.global_position.distance_to(at), _rules))
	return before if FoeDistance.is_rooted(foe) else maxf(before - delta, 0.0)


## The nearest enemy was there a moment ago too, and minds the player.
func is_settled() -> bool:
	return nearest != null and _settle_left <= 0.0


## Empty when the player can't be judged by it now.
func answer() -> StringName:
	if not is_settled() or FoeDistance.is_searching(nearest):
		return &""
	var found: StringName = _answer_at(_player.global_position, nearest)
	if found != MIDDLE and (_on_the_way[_nearest_id] > 0.0 or _came_to.has(_nearest_id)):
		return &""
	return found


## Among many enemies there may be no place far from all of them. Looks round the player for
## free places they could have walked to.
func possible(given: StringName, ground: Rect2) -> Array[StringName]:
	var found: Array[StringName] = [given]
	var query := PhysicsPointQueryParameters2D.new()
	query.collision_mask = EnemyBrain.WALK_LAYERS
	var reach: float = _rules.place_step
	while reach <= _rules.place_reach and found.size() < 3:
		for i in _rules.walk_directions:
			var spot: Vector2 = _player.global_position + Vector2.from_angle(TAU * i / _rules.walk_directions) * reach
			var foe: Node2D = _nearest_to(spot) if ground.has_point(spot) else null
			if foe == null or _answer_at(spot, foe) in found:
				continue
			query.position = spot
			if _player.get_world_2d().direct_space_state.intersect_point(query, 1).is_empty():
				found.append(_answer_at(spot, foe))
		reach += _rules.place_step
	return found


func _nearest_to(spot: Vector2) -> Node2D:
	var best: Node2D = null
	var gap: float = INF
	for foe in _foes:
		var to_foe: float = foe.global_position.distance_squared_to(spot)
		if to_foe < gap:
			gap = to_foe
			best = foe
	return best


func _answer_at(spot: Vector2, foe: Node2D) -> StringName:
	var limits: Vector2 = FoeDistance.limits(foe, _rules)
	var gap: float = foe.global_position.distance_to(spot)
	return CLOSE if gap < limits.x else (FAR if gap > limits.y else MIDDLE)
