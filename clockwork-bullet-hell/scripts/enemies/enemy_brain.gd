class_name EnemyBrain
extends RefCounted
## Movement decisions for one Enemy, tuned by EnemyData's "AI" group: flanking approach,
## keeping distance, circling (strafing), finding a line of sight around cover,
## not stacking on other enemies, and sidestepping player bullets.

const WORLD_LAYER: int = 1
## What a walker can't step into: world and water (layer 6). Sight lines only use WORLD_LAYER.
const WALK_LAYERS: int = 33
const LOS_CHECK_TIME: float = 0.15
const DISTANCE_BAND: float = 20.0
## How far ahead (seconds) a player bullet is looked at for dodging.
const DODGE_LOOKAHEAD: float = 0.35
const DODGE_TIME: float = 0.22
const DODGE_COOLDOWN: float = 0.9
## How often the path to the player is asked again from the room's navigation.
const PATH_TIME: float = 0.25
## A path corner closer than this counts as reached.
const CORNER_REACHED: float = 4.0
## How far ahead a flank or retreat direction must be free of walls and cover.
const FEEL_AHEAD: float = 28.0
## A path whose next corner is this close to the straight line (cos ~5°) counts as straight.
const STRAIGHT_DOT: float = 0.996
## Extra distance kept from a hazard's danger area (about an enemy's body radius).
const HAZARD_MARGIN: float = 10.0

## True while nothing solid is between the enemy and the player.
var has_line_of_sight: bool = true

var _enemy: Enemy
var _data: EnemyData
var _strafe_dir: float = 1.0
var _strafe_timer: float = 0.0
var _strafe_switch: float = 0.0
var _flank_side: float = 1.0
var _los_timer: float = 0.0
var _dodge_velocity: Vector2 = Vector2.ZERO
var _dodge_timer: float = 0.0
var _dodge_cooldown: float = 0.0
var _path: PackedVector2Array = PackedVector2Array()
var _path_timer: float = 0.0
## Where it wants to walk instead of to the player, or null (set by velocity_to()).
var goal: Variant = null


func _init(enemy: Enemy) -> void:
	_enemy = enemy
	_data = enemy.data
	_strafe_dir = 1.0 if randf() < 0.5 else -1.0
	_flank_side = 1.0 if randf() < 0.5 else -1.0
	_strafe_timer = _next_switch_time()
	_los_timer = randf() * LOS_CHECK_TIME  # spread the ray casts over frames


## Updates timers and the line of sight. Call once per physics frame.
func tick(delta: float, player: Node2D) -> void:
	_los_timer -= delta
	if _los_timer <= 0.0:
		_los_timer = LOS_CHECK_TIME
		has_line_of_sight = _check_line_of_sight(player)
	_path_timer -= delta
	if _path_timer <= 0.0 and _data.move_speed > 0.0:
		_path_timer = PATH_TIME
		var map: RID = _enemy.get_world_2d().navigation_map
		_path = NavigationServer2D.map_get_path(map, _enemy.global_position, goal if goal != null else player.global_position, true)
	_strafe_timer -= delta
	var since_flip: float = _strafe_switch - _strafe_timer
	if _strafe_timer <= 0.0 or (since_flip > 0.5 and _hit_wall()):
		_strafe_dir = -_strafe_dir
		_strafe_timer = _next_switch_time()
	_dodge_timer -= delta
	_dodge_cooldown -= delta


## The velocity the enemy wants this frame (before acceleration and time warp).
func desired_velocity(player: Node2D) -> Vector2:
	if _data.move_speed <= 0.0:
		return Vector2.ZERO
	var escape: Vector2 = _hazard_escape()
	if escape != Vector2.ZERO:
		return escape * _data.move_speed
	if _dodge_timer > 0.0:
		return _dodge_velocity
	_try_dodge()
	var offset: Vector2 = player.global_position - _enemy.global_position
	var distance: float = offset.length()
	if distance < 0.01:
		return Vector2.ZERO
	var toward: Vector2 = offset / distance
	var around: Vector2 = toward.orthogonal() * _strafe_dir
	var speed: float = _data.move_speed
	var detour: Vector2 = _detour()
	var move: Vector2
	if _data.needs_line_of_sight and not has_line_of_sight:
		# Ranged: walk around the cover only until the player is in sight again.
		move = (detour if detour != Vector2.ZERO else (around + toward * 0.4).normalized()) * speed
	elif distance > _data.keep_distance + DISTANCE_BAND:
		if detour != Vector2.ZERO:
			move = detour * speed  # cover in the way: follow the path around it
		else:
			var flank: Vector2 = toward.rotated(deg_to_rad(_data.flank_angle_degrees) * _flank_side)
			move = (flank if _is_clear(flank) else toward) * speed
	elif distance < _data.keep_distance - DISTANCE_BAND:
		var back: Vector2 = (-toward + around * 0.5).normalized()  # back off sideways, not into a corner
		move = (back if _is_clear(back) else around) * speed
	else:
		move = around * speed * _data.strafe
	return move + _separation() * speed


## Walks to `spot` round cover and water, out of hazards and apart from other enemies.
func velocity_to(spot: Vector2) -> Vector2:
	if goal == null:
		_path = PackedVector2Array()  # the old path led to the player
		_path_timer = 0.0
	goal = spot
	var escape: Vector2 = _hazard_escape()
	if escape != Vector2.ZERO:
		return escape * _data.move_speed
	# Corners it has passed are dropped, so it never turns back to them.
	while _path.size() > 2 and _enemy.global_position.distance_to(_path[1]) <= CORNER_REACHED:
		_path.remove_at(0)
	var way: Vector2 = _detour(1)
	if way == Vector2.ZERO:
		way = _enemy.global_position.direction_to(spot)
	return (way + _separation()).limit_length() * _data.move_speed


## False in the first moments of a room, before its floor is ready.
func has_floor() -> bool:
	return NavigationServer2D.map_get_iteration_id(_enemy.get_world_2d().navigation_map) > 0


## The point of the walkable floor nearest to `point`.
func nearest_floor(point: Vector2) -> Vector2:
	return NavigationServer2D.map_get_closest_point(_enemy.get_world_2d().navigation_map, point)


## True when it can stand at `point`.
func is_walkable(point: Vector2) -> bool:
	return nearest_floor(point).distance_to(point) < 2.0


## Direction to the next corner of the navigation path when the way to the player
## bends around cover, or zero when the straight line is free (or there is no path).
## Looks from path point `first` on (0 is where the path began).
func _detour(first: int = 0) -> Vector2:
	if _path.size() < 2:
		return Vector2.ZERO
	var from: Vector2 = _enemy.global_position
	var straight: Vector2 = (_path[_path.size() - 1] - from).normalized()
	for i in range(first, _path.size()):
		var to_point: Vector2 = _path[i] - from
		if to_point.length() > CORNER_REACHED:
			var dir: Vector2 = to_point.normalized()
			return Vector2.ZERO if dir.dot(straight) > STRAIGHT_DOT else dir
	return Vector2.ZERO


## True when nothing solid is within FEEL_AHEAD px in `direction`.
func _is_clear(direction: Vector2) -> bool:
	var from: Vector2 = _enemy.global_position
	var query := PhysicsRayQueryParameters2D.create(from, from + direction * FEEL_AHEAD, WALK_LAYERS)
	return _enemy.get_world_2d().direct_space_state.intersect_ray(query).is_empty()


## True when nothing on the world layer blocks the line to `target`.
func _check_line_of_sight(target: Node2D) -> bool:
	return is_clear_line(_enemy.global_position, target.global_position)


## How far it can walk in the direction `angle` before a wall, cover or water, at most `reach`.
func free_way(angle: float, reach: float) -> float:
	var from: Vector2 = _enemy.global_position
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2.from_angle(angle) * reach, WALK_LAYERS)
	var hit: Dictionary = _enemy.get_world_2d().direct_space_state.intersect_ray(query)
	return reach if hit.is_empty() else from.distance_to(hit["position"])


## True when nothing on the world layer is between the two points.
func is_clear_line(from: Vector2, to: Vector2) -> bool:
	var query := PhysicsRayQueryParameters2D.create(from, to, WORLD_LAYER)
	return _enemy.get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func _separation() -> Vector2:
	var push := Vector2.ZERO
	var radius: float = _data.separation_radius
	if radius <= 0.0:
		return push
	for other: Node2D in _enemy.get_tree().get_nodes_in_group("enemies"):
		if other == _enemy:
			continue
		var away: Vector2 = _enemy.global_position - other.global_position
		var d: float = away.length()
		if d < radius:
			push += (away / d if d > 0.01 else Vector2.RIGHT.rotated(randf() * TAU)) * (1.0 - d / radius)
	return push.limit_length(1.2)


func _try_dodge() -> void:
	if _data.dodge_chance <= 0.0 or _dodge_cooldown > 0.0:
		return
	var reach: float = 14.0
	for bullet: Bullet in _enemy.get_tree().get_nodes_in_group("player_bullets"):
		var rel: Vector2 = _enemy.global_position - bullet.global_position
		var along: float = rel.dot(bullet.velocity.normalized())
		if along <= 0.0 or along > bullet.velocity.length() * DODGE_LOOKAHEAD:
			continue
		var side: Vector2 = rel - bullet.velocity.normalized() * along
		if side.length() > reach:
			continue
		_dodge_cooldown = DODGE_COOLDOWN
		if randf() < _data.dodge_chance:
			if side.length() < 1.0:
				side = bullet.velocity.orthogonal() * _strafe_dir
			_dodge_velocity = side.normalized() * _data.dodge_speed
			_dodge_timer = DODGE_TIME
		return


## Direction out of a room hazard (Hazard) that will hurt this spot within the next beat,
## or zero when the spot is safe.
func _hazard_escape() -> Vector2:
	var pos: Vector2 = _enemy.global_position
	for hazard: Hazard in _enemy.get_tree().get_nodes_in_group(&"hazards"):
		if hazard.is_dangerous_soon(pos, HAZARD_MARGIN):
			var away: Vector2 = pos - hazard.danger_center()
			return away.normalized() if away.length() > 0.5 else Vector2.RIGHT.rotated(randf() * TAU)
	return Vector2.ZERO


func _hit_wall() -> bool:
	for i in _enemy.get_slide_collision_count():
		if not _enemy.get_slide_collision(i).get_collider() is CharacterBody2D:
			return true
	return false


func _next_switch_time() -> float:
	_strafe_switch = _data.strafe_switch_time * randf_range(0.6, 1.4)
	return _strafe_switch
