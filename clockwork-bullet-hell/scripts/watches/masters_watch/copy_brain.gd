class_name CopyBrain
extends RefCounted
## Decides for the Master's Watch copy: it takes on an enemy the player is not aiming at,
## or goes to the far side of the only one, and keeps out of the way of enemy bullets.

const THINK_TIME: float = 0.05
const CHOOSE_TIME: float = 0.35
## Enemies further from the player than this are in another room.
const ROOM_REACH: float = 620.0
const DASH_RISK: float = 0.45
const FEEL_AHEAD: float = 26.0
## Px that count against an enemy the player already aims at, and against one behind cover;
## and for the one it is fighting already, so it doesn't hop between two.
const TAKEN: float = 400.0
const HIDDEN: float = 120.0
const STAY: float = 70.0
## Turns tried when the far side of a lone enemy is inside a wall.
const SIDE_TURNS: Array[float] = [0.0, 0.7, -0.7, 1.4, -1.4]

var target: Node2D
var sees_target: bool = false

var _me: CopyFighter
var _stats: CopyStats
var _sense: BulletSense
var _alone: bool = false
var _direction: Vector2 = Vector2.ZERO
var _strafe: float = 1.0
var _strafe_left: float = 1.0
var _think_left: float = 0.0
var _choose_left: float = 0.0
var _dash_roll_left: float = 0.0


func _init(me: CopyFighter) -> void:
	_me = me
	_stats = me.stats
	_sense = BulletSense.new(me, &"enemy_bullets", _stats.reaction)


## Thinks and returns the direction to walk in (length 0 or 1).
func walk(delta: float, player: Player) -> Vector2:
	_sense.tick(delta)
	_think_left -= delta
	_choose_left -= delta
	_dash_roll_left -= delta
	_strafe_left -= delta
	if _strafe_left <= 0.0:
		_strafe_left = randf_range(0.8, 1.8)
		_strafe = -_strafe
	if not _is_fair_game(target, player):
		target = null
		_choose_left = minf(_choose_left, 0.1)
	if _choose_left <= 0.0:
		_choose_left = CHOOSE_TIME
		_choose(player)
	if _think_left <= 0.0:
		_think_left = THINK_TIME
		_sense.notice()
		sees_target = target != null and not _sense.is_blocked(target.global_position, 1)
		_direction = _best_direction(player)
	return _direction


## Direction to dash in right now, or zero if there is no need (or it slipped up).
func dash() -> Vector2:
	if _dash_roll_left > 0.0:
		return Vector2.ZERO
	var seen := _sense.bullets()
	if _sense.risk(_direction * _stats.move_speed, seen) < DASH_RISK:
		return Vector2.ZERO
	_dash_roll_left = 0.3
	if randf() > _stats.dash_skill:
		return Vector2.ZERO
	return _sense.safest_dash(_stats.dash_speed * _stats.dash_time, _stats.dash_time, seen)


## Untyped: the enemy may have been freed since.
func _is_fair_game(enemy: Variant, player: Player) -> bool:
	return is_instance_valid(enemy) and not enemy.is_queued_for_deletion() and enemy.is_in_group(&"enemies") \
			and enemy.is_visible_in_tree() and enemy.global_position.distance_to(player.global_position) < ROOM_REACH


func _choose(player: Player) -> void:
	var enemies: Array[Node2D] = []
	var aimed: Node2D = null
	var least_turn: float = INF
	var aim := Vector2.from_angle(player.gun.global_rotation)
	for enemy in _me.get_tree().get_nodes_in_group(&"enemies"):
		if not enemy is Node2D or not _is_fair_game(enemy, player):
			continue
		enemies.append(enemy)
		var turn: float = absf(aim.angle_to((enemy as Node2D).global_position - player.global_position))
		if turn < least_turn:
			least_turn = turn
			aimed = enemy
	_alone = enemies.size() == 1
	var best: Node2D = null
	var best_score: float = INF
	for enemy in enemies:
		var score: float = _me.global_position.distance_to(enemy.global_position)
		score += TAKEN if enemy == aimed else 0.0
		score += HIDDEN if _sense.is_blocked(enemy.global_position, 1) else 0.0
		score -= STAY if enemy == target else 0.0
		if score < best_score:
			best_score = score
			best = enemy
	target = best


func _best_direction(player: Player) -> Vector2:
	var from: Vector2 = _me.global_position
	var goal: Vector2 = _goal(player)
	var foe: Vector2 = target.global_position if target else player.global_position
	var near_goal: bool = from.distance_to(goal) < 45.0
	var around: Vector2 = from.direction_to(foe).orthogonal() * (_strafe if near_goal else 0.0)
	var path: Vector2 = Vector2.ZERO if target == null or sees_target else _path_direction(goal)
	var room: float = _distance() * 0.6 if target else 24.0
	var seen := _sense.bullets()
	var best := Vector2.ZERO
	var best_score: float = -INF
	for i in BulletSense.DIRECTIONS + 1:
		var dir: Vector2 = Vector2.from_angle(TAU * i / BulletSense.DIRECTIONS) if i < BulletSense.DIRECTIONS else Vector2.ZERO
		var spot: Vector2 = from + dir * 30.0
		var score: float = _sense.risk(dir * _stats.move_speed, seen) * -6.0
		score -= spot.distance_to(goal) / 45.0 + maxf(room - spot.distance_to(foe), 0.0) / 20.0
		score += dir.dot(around) * 0.7 + dir.dot(_direction) * 0.25 + dir.dot(path) * 2.0
		if dir != Vector2.ZERO and _sense.is_blocked(from + dir * FEEL_AHEAD, BulletSense.WALK_LAYERS):
			score -= 4.0
		if score > best_score:
			best_score = score
			best = dir
	return best


## Where it wants to stand: beside the player, at its gun's distance from its enemy, or
## behind the only one or a shield bearer, so that it is shot at from two sides.
func _goal(player: Player) -> Vector2:
	if target == null:
		return player.global_position + player.global_position.direction_to(_me.global_position) * 34.0
	var at: Vector2 = target.global_position
	if _alone or CopyFighter.has_shield(target):
		var behind: Vector2 = player.global_position.direction_to(at) * _distance()
		for turn in SIDE_TURNS:
			if _is_open(at, at + behind.rotated(turn) * 1.15):
				return at + behind.rotated(turn)
	return at + at.direction_to(_me.global_position) * _distance()


## No wall between an enemy (which may be solid itself) and a spot beside it.
func _is_open(from: Vector2, to: Vector2) -> bool:
	var query := PhysicsRayQueryParameters2D.create(from, to, BulletSense.WALK_LAYERS)
	if target is CollisionObject2D:
		query.exclude = [(target as CollisionObject2D).get_rid()]
	return _me.get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func _distance() -> float:
	return _stats.keep_distance.get(_me.gun.data, _stats.default_distance)


func _path_direction(goal: Vector2) -> Vector2:
	var map: RID = _me.get_world_2d().navigation_map
	for point in NavigationServer2D.map_get_path(map, _me.global_position, goal, true):
		if point.distance_to(_me.global_position) > 6.0:
			return _me.global_position.direction_to(point)
	return Vector2.ZERO
