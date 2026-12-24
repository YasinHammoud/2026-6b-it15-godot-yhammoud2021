class_name DangerForecast
extends RefCounted
## Which of the bullets the player could see will hit them, and whether they could walk out of
## it. The idea is BulletSense's (the clone's eyes), but exact: every bullet flies on as it does
## now, through slow time and the river, until a wall stops it.

const DRAFTING_WALLS: StringName = &"drafting_walls"
## No bullet reaches further from its middle to the player's, px.
const BIGGEST: float = 20.0

var _player: Player
var _rules: TrackingRules
var _size: float
## The physics frame of the last look; the bullets near enough to matter then.
var _looked: int = -1
var _near: Array[Bullet] = []
var _spots: PackedVector2Array = []
var _flights: PackedVector2Array = []
var _reaches: PackedFloat32Array = []
## Seconds until a wall stops it, below 0 = not asked yet.
var _stops: PackedFloat32Array = []
## One query for all of them. The world and the drafted walls are those of the last look.
var _ray := PhysicsRayQueryParameters2D.create(Vector2.ZERO, Vector2.ZERO, Bullet.WORLD_LAYER)
var _space: PhysicsDirectSpaceState2D
var _drafted: Array[Node] = []


func _init(player: Player, rules: TrackingRules) -> void:
	_player = player
	_rules = rules
	_ray.hit_from_inside = true
	_size = ((player.get_node(^"CollisionShape2D") as CollisionShape2D).shape as CircleShape2D).radius


## The seen bullets that hit within `seconds` if the player goes on with `velocity`.
func hits_within(velocity: Vector2, seconds: float) -> Array[Bullet]:
	_scan_if_old()
	var hits: Array[Bullet] = []
	if _near.is_empty():
		return hits
	var path := WalkPath.new(_player, velocity, seconds)
	for i in _near.size():
		if _is_there(_near[i]) and _meets(i, path, _reaches[i], seconds):
			hits.append(_near[i])
	return hits


## True if standing still or walking in one of the directions avoids every seen bullet.
func safe_walk_exists() -> bool:
	_scan_if_old()
	if _is_safe(_player.drift):
		return true
	for i in _rules.walk_directions:
		var way := Vector2.from_angle(TAU * i / _rules.walk_directions)
		if _is_safe(way * _player.walk_speed() + _player.drift):
			return true
	return false


## From the player's middle to the bullet's when it touches them.
func reach_of(bullet: Bullet) -> float:
	return _size + bullet.hit_radius()


## How a bullet really moves right now, px/s. A note hangs or flies at the average speed of
## its beat, never at the peak of a step.
static func flight_of(bullet: Bullet, warp: float) -> Vector2:
	if bullet is NoteBullet and NoteBullet.flow <= 0.0:
		return bullet.carried
	return bullet.velocity * (warp if bullet.affected_by_time_warp else 1.0) + bullet.carried


## The bullets of the last two frames are as good: scan, search and the question whether a walk
## saves come one frame after the other.
func _scan_if_old() -> void:
	if Engine.get_physics_frames() - _looked > 2:
		scan()


## Untyped: it may be freed since the scan.
func _is_there(bullet: Variant) -> bool:
	return is_instance_valid(bullet) and not bullet.is_queued_for_deletion()


func _is_safe(velocity: Vector2) -> bool:
	var path := WalkPath.new(_player, velocity, _rules.look_ahead)
	for i in _near.size():
		if _meets(i, path, _reaches[i] + _rules.walk_margin, _rules.look_ahead):
			return false
	return true


func _meets(i: int, path: WalkPath, reach: float, seconds: float) -> bool:
	var time: float = path.meets(_spots[i], _flights[i], reach, seconds)
	return time >= 0.0 and time < _stop_of(i)


## Collects the bullets that could touch the player within `look_ahead`, wherever they walk.
## Once per physics frame at most: this is the part that looks at every bullet.
func scan() -> void:
	var frame: int = Engine.get_physics_frames()
	if frame == _looked:
		return
	_looked = frame
	_near.clear()
	_spots.clear()
	_flights.clear()
	_reaches.clear()
	_stops.clear()
	_space = _player.get_world_2d().direct_space_state
	_drafted = _player.get_tree().get_nodes_in_group(DRAFTING_WALLS)
	var me: Vector2 = _player.global_position
	var warp: float = TimeWarp.bullet_scale()
	var ahead: float = _rules.look_ahead
	var walk: float = (_player.walk_speed() + _player.drift.length()) * ahead + _rules.walk_margin
	var newest: int = frame - ceili(_rules.seen_time * Engine.physics_ticks_per_second)
	var screen: Rect2 = _screen()
	for bullet: Bullet in _player.get_tree().get_nodes_in_group(&"enemy_bullets"):
		if bullet.born > newest:
			continue
		var spot: Vector2 = bullet.global_position
		var far: float = walk + BIGGEST + (bullet.velocity + bullet.carried).length() * ahead
		if spot.distance_squared_to(me) > far * far or bullet.is_queued_for_deletion():
			continue
		var flight: Vector2 = flight_of(bullet, warp)
		var reach: float = reach_of(bullet)
		# One that touches the player already can't hit any more (it flew in while they were safe).
		if spot.distance_squared_to(me) <= reach * reach or not screen.has_point(spot - flight * _rules.seen_time):
			continue
		var passes: Vector2 = Geometry2D.get_closest_point_to_segment(me, spot, spot + flight * ahead)
		if passes.distance_to(me) > walk + reach:
			continue
		_near.append(bullet)
		_spots.append(spot)
		_flights.append(flight)
		_reaches.append(reach)
		_stops.append(-1.0)


## What the player sees of the room.
func _screen() -> Rect2:
	return _player.get_viewport().get_canvas_transform().affine_inverse() * _player.get_viewport().get_visible_rect()


## Walls and cover stop a bullet, and so does a wall from the Drafting Watch.
func _stop_of(i: int) -> float:
	if _stops[i] >= 0.0:
		return _stops[i]
	_stops[i] = INF
	_ray.from = _spots[i]
	_ray.to = _spots[i] + _flights[i] * _rules.look_ahead
	var hit: Dictionary = _space.intersect_ray(_ray)
	var is_stopped: bool = not hit.is_empty()
	if is_stopped:
		_ray.to = hit.position
	for wall: Node in _drafted:
		var cut: Variant = wall.call(&"cut", _ray.from, _ray.to)
		if cut != null:
			_ray.to = cut
			is_stopped = true
	if is_stopped:
		_stops[i] = _ray.from.distance_to(_ray.to) / maxf(_flights[i].length(), 1.0)
	return _stops[i]
