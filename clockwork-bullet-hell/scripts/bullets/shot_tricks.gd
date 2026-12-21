class_name ShotTricks
extends BulletTricks
## The Gear Train fittings that change a shot's flight: Fletched Rounds (a kill hops on),
## Shrapnel Wheel (a wall breaks it into shards) and Orbit Cam (a miss circles the
## player and blocks one enemy bullet). Shards and orbiting shots never wind the watch,
## and nothing here repeats itself: shards have no tricks, an orbit happens once.

const SHARD_SCENE: String = "res://scenes/bullets/shard.tscn"
const HOP_RANGE: float = 160.0
const SHARD_FAN: float = 1.2  # radians either side of the wall's normal
const SHARD_SPEED: float = 0.8  # share of the shot's speed
const ORBIT_RADIUS: float = 30.0
const ORBIT_SPIN: float = 7.0  # radians per second round the player
const ORBIT_CATCH: float = 520.0  # px per second while it flies in to the circle
const ORBIT_NEAR: float = 40.0  # laps only count this close
const BLOCK_RADIUS: float = 7.0

## Fletched Rounds: kills it may still fly on from.
var kill_hops: int = 0
## Shrapnel Wheel: shards when it breaks on a wall.
var wall_shards: int = 0
## Orbit Cam: laps round `pivot` when it misses.
var orbit_laps: int = 0
var pivot: Node2D

var _orbiting: bool = false
var _angle: float = 0.0
var _turned: float = 0.0


func is_idle() -> bool:
	return super() and kill_hops <= 0 and wall_shards <= 0 and orbit_laps <= 0


func tick(bullet: Bullet, delta: float) -> void:
	if _orbiting:
		_orbit(bullet, delta)
	else:
		super(bullet, delta)


func turns_at_wall(bullet: Bullet, normal: Vector2) -> bool:
	if super(bullet, normal):
		return true
	if _orbiting or normal == Vector2.ZERO or bullet.bounces > 0:
		return false
	_shatter(bullet, normal)
	return _start_orbit(bullet)


func outlives(bullet: Bullet) -> bool:
	return not _orbiting and _start_orbit(bullet)


## Fletched Rounds: the shot killed `body` and turns to the next enemy close by.
func flies_on(bullet: Bullet, body: Node2D) -> bool:
	if _orbiting or kill_hops <= 0 or not _killed(body):
		return false
	var next := _next_enemy(bullet, body)
	if next == null:
		return false
	kill_hops -= 1
	ignored = body
	var speed: float = bullet.velocity.length()
	var to: Vector2 = next.global_position - bullet.global_position
	bullet.velocity = to.normalized() * speed
	bullet.rotation = bullet.velocity.angle()
	bullet.lifetime = maxf(bullet.lifetime, to.length() / maxf(speed, 1.0) + 0.3)
	return true


func _killed(body: Node2D) -> bool:
	if body.is_queued_for_deletion():
		return true
	var health = body.get(&"health")
	return health is Health and not (health as Health).is_alive()


func _next_enemy(bullet: Bullet, dead: Node2D) -> Node2D:
	var found: Node2D = null
	var best: float = HOP_RANGE
	var space := bullet.get_world_2d().direct_space_state
	for enemy: Node2D in bullet.get_tree().get_nodes_in_group(&"enemies"):
		if enemy == dead or enemy.is_queued_for_deletion() or not enemy.is_visible_in_tree() or _killed(enemy):
			continue
		var dist: float = bullet.global_position.distance_to(enemy.global_position)
		if dist >= best:
			continue
		var ray := PhysicsRayQueryParameters2D.create(bullet.global_position, enemy.global_position, Bullet.WORLD_LAYER)
		if space.intersect_ray(ray).is_empty():
			found = enemy
			best = dist
	return found


## Shrapnel Wheel: small shots fanned out from the wall, half the damage.
func _shatter(bullet: Bullet, normal: Vector2) -> void:
	if wall_shards <= 0:
		return
	var scene: PackedScene = load(SHARD_SCENE)
	var speed: float = bullet.velocity.length() * SHARD_SPEED
	for i in wall_shards:
		var side: float = 0.0 if wall_shards == 1 else lerpf(-SHARD_FAN, SHARD_FAN, float(i) / (wall_shards - 1))
		var shard: Bullet = scene.instantiate()
		shard.setup(bullet.global_position, normal.rotated(side) * speed, maxi(1, bullet.damage / 2))
		shard.winds_watch = false
		bullet.get_tree().current_scene.add_child.call_deferred(shard)
	wall_shards = 0


## Orbit Cam: true when the shot now circles the player instead of going.
func _start_orbit(bullet: Bullet) -> bool:
	if orbit_laps <= 0 or not is_instance_valid(pivot):
		return false
	_orbiting = true
	kill_hops = 0
	bullet.winds_watch = false
	bullet.bounces = 0
	bullet.homing = 0.0
	bullet.lifetime = TAU * orbit_laps / ORBIT_SPIN + 3.0
	_angle = (bullet.global_position - pivot.global_position).angle()
	return true


func _orbit(bullet: Bullet, delta: float) -> void:
	if not is_instance_valid(pivot):
		bullet.queue_free()
		return
	if delta <= 0.0:
		return
	var center: Vector2 = pivot.global_position
	_angle += ORBIT_SPIN * delta
	if bullet.global_position.distance_to(center) <= ORBIT_NEAR:
		_turned += ORBIT_SPIN * delta
	if _turned >= TAU * orbit_laps:
		bullet.queue_free()
		return
	var step: Vector2 = center + Vector2.from_angle(_angle) * ORBIT_RADIUS - bullet.global_position
	step = step.limit_length(ORBIT_CATCH * delta)
	bullet.velocity = step / delta
	bullet.rotation = _angle + PI / 2.0
	for theirs: Node2D in bullet.get_tree().get_nodes_in_group(&"enemy_bullets"):
		if theirs.global_position.distance_to(bullet.global_position) <= BLOCK_RADIUS:
			Fx.spawn(theirs, Fx.PICKUP_FLASH, theirs.global_position)
			theirs.queue_free()
			bullet.queue_free()
			return
