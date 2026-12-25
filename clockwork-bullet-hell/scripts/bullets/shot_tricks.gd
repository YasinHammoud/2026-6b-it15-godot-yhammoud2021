class_name ShotTricks
extends BulletTricks
## The Gear Train fittings that change a shot's flight: Fletched Rounds (a kill hops on),
## Shrapnel Wheel (a wall or an enemy breaks it into shards, which may shatter again)
## and Orbit Cam (a miss circles the player and blocks one enemy bullet). Shards and
## orbiting shots never wind the watch; shards only carry the Shrapnel numbers, a
## generation count and a cap (Shrapnel), and an orbit happens once.

const HOP_RANGE: float = 160.0
const ORBIT_RADIUS: float = 30.0
const ORBIT_SPIN: float = 7.0  # radians per second round the player
const ORBIT_CATCH: float = 520.0  # px per second while it flies in to the circle
const ORBIT_NEAR: float = 40.0  # laps only count this close
const BLOCK_RADIUS: float = 7.0
const STUCK: StringName = &"shrapnel_stuck"

## Fletched Rounds: kills it may still fly on from.
var kill_hops: int = 0
## Shrapnel Wheel: shards when it breaks on a wall (and on an enemy with `shard_on_hit`).
var wall_shards: int = 0
var shard_on_hit: int = 0
var shard_split_chance: float = 0.0
var shard_generations: int = 1
var shard_cap: int = 0
## Every `stuck_every` gun damage one enemy takes, the shards stuck in it deal `stuck_damage`.
var stuck_every: int = 0
var stuck_damage: int = 0
## 0 = a gun shot, 1 and up = a shard of that generation.
var generation: int = 0
## Orbit Cam: laps round `pivot` when it misses.
var orbit_laps: int = 0
var pivot: Node2D

var _orbiting: bool = false
var _angle: float = 0.0
var _turned: float = 0.0


func is_idle() -> bool:
	return super() and kill_hops <= 0 and wall_shards <= 0 and orbit_laps <= 0


## The Shrapnel Wheel's numbers (null: none worn).
func take_shrapnel(fitting: FittingData) -> void:
	if fitting == null:
		return
	wall_shards = fitting.wall_shards
	shard_on_hit = fitting.shard_on_hit
	shard_split_chance = fitting.shard_split_chance
	shard_generations = fitting.shard_generations
	shard_cap = fitting.shard_cap
	stuck_every = fitting.shard_stuck_every
	stuck_damage = fitting.shard_stuck_damage


## A shard this shot breaks into: it shatters again by chance, and no shard is ever
## of a later generation than `shard_generations`.
func shard_tricks(hit: Node2D) -> ShotTricks:
	var child := ShotTricks.new()
	child.generation = generation + 1
	child.shard_on_hit = shard_on_hit
	child.shard_split_chance = shard_split_chance
	child.shard_generations = shard_generations
	child.shard_cap = shard_cap
	child.ignored = hit
	if child.generation < shard_generations and randf() < shard_split_chance:
		child.wall_shards = wall_shards
	return child


func on_hit(bullet: Bullet, body: Node2D) -> void:
	super(bullet, body)
	if stuck_every > 0:
		_stick(bullet, body)
	if shard_on_hit > 0 and not _orbiting:
		shatter(bullet, bullet.velocity.normalized(), body)


## Counts gun shots only: neither shards nor what the stuck ones deal add to it.
func _stick(bullet: Bullet, body: Node2D) -> void:
	var taken: int = int(body.get_meta(STUCK, 0)) + bullet.damage
	body.set_meta(STUCK, taken % stuck_every)
	var times: int = taken / stuck_every
	if times > 0 and not _killed(body):
		body.call(&"take_hit", times * stuck_damage)
		Fx.spawn(body, Fx.HIT_SPARK, body.global_position, randf() * TAU)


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
	shatter(bullet, normal, null)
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


## Shrapnel Wheel: breaks once, into shards fanned round `way` (the wall's normal, or
## on through the enemy `hit`).
func shatter(bullet: Bullet, way: Vector2, hit: Node2D) -> void:
	if wall_shards <= 0:
		return
	Shrapnel.spawn(bullet, way, self, hit)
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
