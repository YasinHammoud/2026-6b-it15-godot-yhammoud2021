extends RefCounted
## Where a scripted player (bot_player.gd) goes when no shot is coming: anywhere, or to the
## places its style likes. Like a person it picks a spot, walks there round the cover, stays a
## moment and picks the next one.

const WALK_LAYERS: int = 33
const EDGE: float = 12.0
## Hiding is no way to win: it comes out this often and this long to shoot, s.
const HIDE := Vector2(1.5, 3.5)
const PEEK := Vector2(0.7, 1.3)

## `any`, `far`, `close`, `cover`, `wall`, `middle` (keeps some distance), `still`, or `door`
## (stays where it came in for the first seconds, then anywhere), or `random` (any key at any time).
var likes: String = "any"
## How often it goes just anywhere instead.
var slips: float = 0.15

var _player: Player
var _room: Room
var _goal: Vector2
var _path: PackedVector2Array = []
var _way: Vector2
var _left: float = 0.0
var _peeking: bool = false
var _time: float = 0.0
var _door_time: float = 0.0


func enter(player: Player, room: Room) -> void:
	_player = player
	_room = room
	_goal = player.global_position
	_path = []
	_left = randf_range(0.1, 0.5)
	_time = 0.0
	_door_time = randf_range(4.0, 7.0)
	_peeking = false


## Where to steer now, at most 1 long.
func steer(delta: float) -> Vector2:
	_time += delta
	_left -= delta
	if likes == "random":
		if _left <= 0.0:
			_left = randf_range(0.3, 0.8)
			_way = Vector2.ZERO if randf() < 0.1 else Vector2.from_angle(TAU / 8.0 * randi_range(0, 7))
		return _way
	if _left <= 0.0:
		_pick()
		_path = NavigationServer2D.map_get_path(_player.get_world_2d().navigation_map, _player.global_position, _goal, true)
	while not _path.is_empty() and _player.global_position.distance_to(_path[0]) < 8.0:
		_path.remove_at(0)
	if _path.is_empty():
		return Vector2.ZERO
	return _player.global_position.direction_to(_path[0])


func nearest_foe(from: Vector2 = _player.global_position) -> Node2D:
	var best: Node2D = null
	for foe: Node2D in _player.get_tree().get_nodes_in_group(&"enemies"):
		if foe.can_process() and (best == null or from.distance_squared_to(foe.global_position) < from.distance_squared_to(best.global_position)):
			best = foe
	return best


## The nearest enemy it could hit, else the nearest one.
func target() -> Node2D:
	var best: Node2D = null
	var here := _player.global_position
	for foe: Node2D in _player.get_tree().get_nodes_in_group(&"enemies"):
		if foe.can_process() and (best == null or here.distance_squared_to(foe.global_position) < here.distance_squared_to(best.global_position)) \
				and is_clear(here, foe.global_position):
			best = foe
	return best if best else nearest_foe()


func is_clear(from: Vector2, to: Vector2) -> bool:
	return _player.get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(from, to, 1)).is_empty()


func _pick() -> void:
	var foe := nearest_foe()
	var here := _player.global_position
	var wish := likes
	if wish == "still" or (wish == "door" and _time < _door_time):
		_goal = here
		_left = 0.5
		return
	if randf() < slips or foe == null or wish == "door":
		wish = "any"
	if wish == "cover":
		_peeking = not _peeking
	_left = randf_range(0.6, 2.2)
	if wish == "any":
		_goal = here if randf() < 0.15 else _best(8, func(at: Vector2) -> float: return -absf(at.distance_to(here) - randf_range(40.0, 260.0)))
		return
	var shy: float = 8.0
	match wish:
		"far":
			_goal = _best(40, func(at: Vector2) -> float: return at.distance_to(nearest_foe(at).global_position) - at.distance_to(here) * 0.15)
		"close":
			_left = randf_range(0.3, 0.8)
			_goal = _best(60, func(at: Vector2) -> float:
				return -absf(at.distance_to(foe.global_position) - 45.0) - at.distance_to(here) * 0.1 - (0.0 if is_clear(at, foe.global_position) else 60.0))
		"middle":
			_left = randf_range(0.5, 1.4)
			var wanted := randf_range(110.0, 170.0)
			_goal = _best(40, func(at: Vector2) -> float:
				return -absf(at.distance_to(foe.global_position) - wanted) * 2.0 - absf(at.distance_to(here) - 60.0) * 0.5 - (0.0 if is_clear(at, foe.global_position) else 60.0))
		"wall":
			var ground := _room.floor_rect()
			_goal = _best(60, func(at: Vector2) -> float:
				var gap := minf(minf(at.x - ground.position.x, ground.end.x - at.x), minf(at.y - ground.position.y, ground.end.y - at.y))
				return -maxf(gap - 26.0, 0.0) * 4.0 - absf(at.distance_to(here) - 90.0) * 0.3)
		"cover":
			_left = randf_range(PEEK.x, PEEK.y) if _peeking else randf_range(HIDE.x, HIDE.y)
			_goal = _best(30, func(at: Vector2) -> float:
				return -at.distance_to(here) - (0.0 if is_clear(at, foe.global_position) else 400.0)) if _peeking else _hidden(foe)
	_goal += Vector2.from_angle(randf() * TAU) * randf() * shy if wish != "cover" else Vector2.ZERO


## The best of `count` random free spots.
func _best(count: int, worth: Callable) -> Vector2:
	var best := _player.global_position
	var most := -INF
	for i in count:
		var ground := _room.floor_rect().grow(-EDGE)
		var at := Vector2(randf_range(ground.position.x, ground.end.x), randf_range(ground.position.y, ground.end.y))
		if i % 2 == 1:  # half of them close by
			at = (_player.global_position + Vector2.from_angle(randf() * TAU) * randf_range(20.0, 130.0)).clamp(ground.position, ground.end)
		if not _is_free(at):
			continue
		var value: float = worth.call(at)
		if value > most:
			most = value
			best = at
	return best


## Right behind the nearest piece of cover, seen from the enemy. Where there is none: anywhere.
func _hidden(foe: Node2D) -> Vector2:
	var best := Vector2.INF
	var here := _player.global_position
	for node in _room.get_node(^"Obstacles").find_children("*", "CollisionShape2D", true, false):
		var shape := node as CollisionShape2D
		if not shape.shape is RectangleShape2D or not (shape.get_parent() as CollisionObject2D).collision_layer & 1:
			continue
		var half: Vector2 = (shape.shape as RectangleShape2D).size / 2.0
		var way := foe.global_position.direction_to(shape.global_position)
		var out := minf(half.x / maxf(absf(way.x), 0.01), half.y / maxf(absf(way.y), 0.01))
		var at := shape.global_position + way * (out + 16.0)
		if _is_free(at) and not is_clear(at, foe.global_position) and (best == Vector2.INF or at.distance_to(here) < best.distance_to(here)):
			best = at
	return best if best != Vector2.INF else _best(8, func(_at: Vector2) -> float: return randf())


func _is_free(at: Vector2) -> bool:
	var circle := CircleShape2D.new()
	circle.radius = 9.0
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = circle
	query.transform = Transform2D(0.0, at)
	query.collision_mask = WALK_LAYERS
	return _room.floor_rect().grow(-6.0).has_point(at) and _player.get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()
