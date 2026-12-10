class_name EnemyBrain
extends RefCounted
## Movement decisions for one Enemy, tuned by EnemyData's "AI" group: flanking approach,
## keeping distance, circling (strafing), finding a line of sight around cover,
## not stacking on other enemies, and sidestepping player bullets.

const WORLD_LAYER: int = 1
const LOS_CHECK_TIME: float = 0.15
const DISTANCE_BAND: float = 20.0
## How far ahead (seconds) a player bullet is looked at for dodging.
const DODGE_LOOKAHEAD: float = 0.35
const DODGE_TIME: float = 0.22
const DODGE_COOLDOWN: float = 0.9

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
	var move: Vector2
	if _data.needs_line_of_sight and not has_line_of_sight:
		move = (around + toward * 0.4).normalized() * speed  # walk around the cover
	elif distance > _data.keep_distance + DISTANCE_BAND:
		var flank: float = deg_to_rad(_data.flank_angle_degrees) * _flank_side
		move = toward.rotated(flank) * speed
	elif distance < _data.keep_distance - DISTANCE_BAND:
		move = (-toward + around * 0.5).normalized() * speed  # back off sideways, not into a corner
	else:
		move = around * speed * _data.strafe
	return move + _separation() * speed


## True when nothing on the world layer blocks the line to `target`.
func _check_line_of_sight(target: Node2D) -> bool:
	var query := PhysicsRayQueryParameters2D.create(_enemy.global_position, target.global_position, WORLD_LAYER)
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


func _hit_wall() -> bool:
	for i in _enemy.get_slide_collision_count():
		if not _enemy.get_slide_collision(i).get_collider() is CharacterBody2D:
			return true
	return false


func _next_switch_time() -> float:
	_strafe_switch = _data.strafe_switch_time * randf_range(0.6, 1.4)
	return _strafe_switch
