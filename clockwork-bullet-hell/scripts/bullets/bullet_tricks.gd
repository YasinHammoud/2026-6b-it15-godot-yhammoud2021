class_name BulletTricks
extends RefCounted
## What tuned fittings teach a gun shot (Gun sets it as `Bullet.tricks`; plain shots have
## none). Extra shots made here never wind the watch.

const SIGHT: float = 260.0
const BURST_SPREAD: float = 0.6
const BURST_LIFETIME: float = 0.45
const BACK_TURN: float = 14.0  # radians per second on the way back
const GROWN_LIFETIME: float = 4.0  # seconds left after a bounce, enough to cross any room

## Crown Wheel: after a bounce, turn to the nearest enemy (radians per second).
var bounce_homing: float = 0.0
## Cannon Differential: burst into this many where it hits.
var burst_count: int = 0
## Feather Vane: seconds until a shot that hit nothing turns to an enemy, once.
var turn_after: float = 0.0
## Thirteenth Bell: seconds until it flies back to `home`.
var return_after: float = 0.0
var home: Node2D
## Tiller Latch: enemy bullets this close to its path are gone.
var sweeps: float = 0.0
## A burst shot starts inside the enemy it came from: that one is not hit again.
var ignored: Node2D
## Crown Wheel + Cannon Differential: size and extra damage with every bounce.
var growth: float = 1.0
var growth_damage: int = 0

var _age: float = 0.0
var _hunting: bool = false
var _returning: bool = false


func is_idle() -> bool:
	return bounce_homing <= 0.0 and burst_count <= 0 and turn_after <= 0.0 and return_after <= 0.0 and sweeps <= 0.0 and growth_damage <= 0


## Every frame, before the bullet moves.
func tick(bullet: Bullet, delta: float) -> void:
	_age += delta
	if sweeps > 0.0:
		_sweep(bullet, delta)
	if _hunting:
		_steer(bullet, nearest_enemy(bullet), bounce_homing * delta)
	if turn_after > 0.0 and _age >= turn_after:
		var enemy := nearest_enemy(bullet)
		if enemy:
			bullet.velocity = bullet.global_position.direction_to(enemy.global_position) * bullet.velocity.length()
			bullet.rotation = bullet.velocity.angle()
			turn_after = 0.0
	if return_after > 0.0 and _age >= return_after and not _returning:
		_turn_back(bullet)
	if _returning and is_instance_valid(home):
		_steer(bullet, home, BACK_TURN * delta)
		if bullet.global_position.distance_to(home.global_position) < 12.0:
			bullet.queue_free()


func on_bounce(bullet: Bullet) -> void:
	_hunting = bounce_homing > 0.0
	if growth_damage > 0:
		bullet.damage += growth_damage
		bullet.scale *= growth
		bullet.lifetime = maxf(bullet.lifetime, GROWN_LIFETIME)


## A split shot of the pair: what each bounce adds to it.
func grow_with(pair: FittingPair, bullet: Bullet) -> void:
	growth = pair.bounce_growth
	growth_damage = maxi(roundi(bullet.damage * pair.bounce_damage), 1)


## True when the bullet turns back at a wall instead of breaking.
func turns_at_wall(bullet: Bullet, normal: Vector2) -> bool:
	if return_after <= 0.0 or _returning or normal == Vector2.ZERO:
		return false
	_turn_back(bullet)
	return true


## Straight back the way it came, so it meets the same enemies again.
func _turn_back(bullet: Bullet) -> void:
	_returning = true
	var way: Vector2 = -bullet.velocity.normalized()
	if is_instance_valid(home):
		way = bullet.global_position.direction_to(home.global_position)
	bullet.velocity = way * bullet.velocity.length()
	bullet.rotation = bullet.velocity.angle()


## True when a shot whose time ran out keeps going (Orbit Cam, in ShotTricks).
func outlives(_bullet: Bullet) -> bool:
	return false


## True when a shot that hit `body` flies on instead of stopping (Fletched Rounds).
func flies_on(_bullet: Bullet, _body: Node2D) -> bool:
	return false


func on_hit(bullet: Bullet, body: Node2D) -> void:
	turn_after = 0.0
	burst(bullet, bullet.velocity.normalized(), body)


func burst(bullet: Bullet, way: Vector2, body: Node2D) -> void:
	for i in burst_count:
		var shot: Bullet = load(bullet.scene_file_path).instantiate()
		var side: float = (i - (burst_count - 1) / 2.0) * BURST_SPREAD
		shot.setup(bullet.global_position, way.rotated(side) * bullet.velocity.length(), 1)
		shot.winds_watch = false
		shot.lifetime = BURST_LIFETIME
		shot.scale *= 0.7
		shot.tricks = BulletTricks.new()
		shot.tricks.ignored = body
		bullet.get_tree().current_scene.add_child.call_deferred(shot)
	burst_count = 0


## The closest enemy the bullet could fly straight at, or null.
func nearest_enemy(bullet: Bullet) -> Node2D:
	var found: Node2D = null
	var best: float = SIGHT
	var space := bullet.get_world_2d().direct_space_state
	for enemy: Node2D in bullet.get_tree().get_nodes_in_group(&"enemies"):
		var dist: float = bullet.global_position.distance_to(enemy.global_position)
		if dist >= best or not enemy.is_visible_in_tree():
			continue
		var ray := PhysicsRayQueryParameters2D.create(bullet.global_position, enemy.global_position, Bullet.WORLD_LAYER)
		if space.intersect_ray(ray).is_empty():
			found = enemy
			best = dist
	return found


func _steer(bullet: Bullet, target: Node2D, most: float) -> void:
	if target == null:
		return
	var turn: float = bullet.velocity.angle_to(target.global_position - bullet.global_position)
	bullet.velocity = bullet.velocity.rotated(clampf(turn, -most, most))
	bullet.rotation = bullet.velocity.angle()


func _sweep(bullet: Bullet, delta: float) -> void:
	var from: Vector2 = bullet.global_position
	var to: Vector2 = from + bullet.velocity * delta
	for theirs: Node2D in bullet.get_tree().get_nodes_in_group(&"enemy_bullets"):
		if Geometry2D.get_closest_point_to_segment(theirs.global_position, from, to).distance_to(theirs.global_position) <= sweeps:
			Fx.spawn(theirs, Fx.PICKUP_FLASH, theirs.global_position)
			theirs.queue_free()
