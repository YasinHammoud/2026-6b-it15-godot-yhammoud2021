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
## Piercing bullets fly on after hitting a target (walls still stop them).
var pierce: bool = false
## Player bullets: a landed hit winds the watch's spring (GameState.report_damage).
var winds_watch: bool = true
## Turn rate toward the nearest enemy ahead, radians per second (0 = straight).
var homing: float = 0.0
## Only enemies this close and within HOMING_CONE of the flight direction pull.
var homing_range: float = 140.0
const HOMING_CONE: float = 0.5  # cos of ~60 degrees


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
		delta *= TimeWarp.enemy_scale()
		modulate = SLOW_TINT if TimeWarp.is_slowed() else Color.WHITE
	if homing > 0.0:
		_steer(delta)
	var motion: Vector2 = velocity * delta
	if _hits_world(motion):
		queue_free()
		return
	position += motion
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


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
func _hits_world(motion: Vector2) -> bool:
	var query := PhysicsRayQueryParameters2D.create(global_position, global_position + motion, WORLD_LAYER)
	query.hit_from_inside = true
	return not get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_hit"):
		# A target that ignores the hit (e.g. mid-dash) lets the bullet fly on.
		if not body.take_hit(damage):
			return
		if winds_watch and is_in_group(&"player_bullets"):
			GameState.report_damage(damage)
		if pierce:
			return
	queue_free()
