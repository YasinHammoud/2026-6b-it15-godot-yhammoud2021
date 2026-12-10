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
	var motion: Vector2 = velocity * delta
	if _hits_world(motion):
		queue_free()
		return
	position += motion
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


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
