class_name Bullet
extends Area2D
## Straight-flying projectile. Layers decide who it can hit (see the scene).

const WORLD_LAYER: int = 1
const SLOW_TINT: Color = Color(0.6, 0.8, 1.0)

@export var lifetime: float = 4.0
## Enemy bullets: slowed by slow-time watches (see TimeWarp).
@export var affected_by_time_warp: bool = false
## Shown instead of the normal sprite when the bullet is charged (e.g. Gearheart).
@export var charged_texture: Texture2D

var velocity: Vector2 = Vector2.ZERO
var damage: int = 1
## Enemy bullets: the EnemyData of who fired it (null = a boss).
var shooter: Resource
## Piercing bullets fly on after hitting a target (walls still stop them).
var pierce: bool = false
## Player bullets: a landed hit winds the watch's spring (GameState.report_damage).
var winds_watch: bool = true
## Turn rate toward the nearest enemy ahead, radians per second (0 = straight).
var homing: float = 0.0
## Only enemies this close and within HOMING_CONE of the flight direction pull.
var homing_range: float = 140.0
## Wall bounces left (Crown Wheel fitting); 0 = a wall stops it.
var bounces: int = 0
const HOMING_CONE: float = 0.5  # cos of ~60 degrees
## Physics frame it was made in: since when it can be seen (DangerForecast).
var born: int = Engine.get_physics_frames()
## What carries it on top of its flight, px/s (set by the Water Wheel's River).
var carried: Vector2 = Vector2.ZERO
## What tuned fittings add to a gun shot, or null.
var tricks: BulletTricks
static var _wall_query: PhysicsRayQueryParameters2D


func setup(start: Vector2, start_velocity: Vector2, hit_damage: int) -> void:
	global_position = start
	velocity = start_velocity
	damage = hit_damage
	rotation = velocity.angle()


## Double damage (or `multiplier`) and pierce, with the charged sprite.
func charge(multiplier: float) -> void:
	damage = ceili(damage * multiplier)
	pierce = true
	if charged_texture:
		$Sprite2D.texture = charged_texture


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if affected_by_time_warp:
		var warp: float = TimeWarp.bullet_scale()
		delta *= warp
		var tint: Color = SLOW_TINT if warp < 1.0 else Color.WHITE
		if modulate != tint:  # setting it redraws the bullet, so only on a change
			modulate = tint
	if homing > 0.0:
		_steer(delta)
	if tricks:
		tricks.tick(self, delta)
	var motion: Vector2 = velocity * delta
	var hit: Dictionary = _world_hit(motion)
	if not hit.is_empty():
		if is_in_group(&"player_bullets"):
			get_tree().call_group(SecretCrack.GROUP, &"bullet_hit", hit.position)
			_spark(hit.position, hit.normal)
		elif is_in_group(&"enemy_bullets"):
			get_tree().call_group(WindFittings.GROUP, &"enemy_bullet_hit_wall", hit.position)
		_bounce_or_free(hit)
		return
	position += motion
	lifetime -= delta
	if lifetime <= 0.0 and not (tricks and tricks.outlives(self)):
		queue_free()


## Radius of what can hit, px.
func hit_radius() -> float:
	return (($CollisionShape2D as CollisionShape2D).shape as CircleShape2D).radius * absf(global_scale.x)


## Gentle homing: turn at most `homing` rad/s toward the closest enemy in front.
func _steer(delta: float) -> void:
	var dir: Vector2 = velocity.normalized()
	var best: Node2D = null
	var best_dist: float = homing_range
	for enemy: Node2D in get_tree().get_nodes_in_group(&"enemies"):
		var to: Vector2 = enemy.global_position - global_position
		var dist: float = to.length()
		if dist < best_dist and dist > 0.0 and dir.dot(to / dist) > HOMING_CONE:
			best = enemy
			best_dist = dist
	if best == null:
		return
	var turn: float = dir.angle_to(best.global_position - global_position)
	velocity = velocity.rotated(clampf(turn, -homing * delta, homing * delta))
	rotation = velocity.angle()


## Walls and pillars (layer 1 "world") are checked with a ray along this frame's
## motion: the Area2D does not report static bodies, and a ray can't tunnel.
## All bullets share one query, so hundreds of them don't make a new one every frame.
func _world_hit(motion: Vector2) -> Dictionary:
	if _wall_query == null:
		_wall_query = PhysicsRayQueryParameters2D.create(Vector2.ZERO, Vector2.ZERO, WORLD_LAYER)
		_wall_query.hit_from_inside = true
	var from: Vector2 = global_position
	_wall_query.from = from
	_wall_query.to = from + motion
	return get_world_2d().direct_space_state.intersect_ray(_wall_query)


## Bounces off the wall if any `bounces` are left (Crown Wheel), else stops.
func _bounce_or_free(hit: Dictionary) -> void:
	var normal: Vector2 = hit.normal
	if tricks and tricks.turns_at_wall(self, normal):
		return
	if bounces <= 0 or normal == Vector2.ZERO:  # zero normal: started inside the wall
		if tricks:
			tricks.burst(self, normal, null)
		queue_free()
		return
	bounces -= 1
	if tricks:
		tricks.on_bounce(self)
	velocity = velocity.bounce(normal)
	rotation = velocity.angle()
	global_position = hit.position + normal * 2.0


## Sparks fly off a hit: away from the wall, or back where the shot came from.
func _spark(at: Vector2, normal: Vector2 = Vector2.ZERO) -> void:
	Fx.spawn(self, Fx.HIT_SPARK, at, (normal if normal != Vector2.ZERO else -velocity).angle())


func _on_body_entered(body: Node2D) -> void:
	if tricks and body == tricks.ignored:
		return
	if body.has_method("blocks_bullet") and body.blocks_bullet(self):
		_spark(global_position)
		queue_free()  # a shield took it (Pavise Automaton): no damage, no winding
		return
	if body.has_method("take_hit"):
		# A target that ignores the hit (e.g. mid-dash) lets the bullet fly on.
		var landed: bool = (body as Player).take_hit(damage, shooter) if body is Player else body.take_hit(damage)
		if not landed:
			if body is Player and (body as Player).is_dodging():
				(body as Player).dodge(self)
			return
		if is_in_group(&"player_bullets"):
			_spark(global_position)
		if winds_watch and is_in_group(&"player_bullets"):
			GameState.report_damage(damage)
		if tricks:
			tricks.on_hit(self, body)
		if (tricks and tricks.flies_on(self, body)) or pierce:
			return
	queue_free()
