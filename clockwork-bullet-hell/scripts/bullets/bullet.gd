class_name Bullet
extends Area2D
## Straight-flying projectile. Layers decide who it can hit (see the scene).

const WORLD_LAYER: int = 1

@export var lifetime: float = 4.0

var velocity: Vector2 = Vector2.ZERO
var damage: int = 1


func setup(start: Vector2, start_velocity: Vector2, hit_damage: int) -> void:
	global_position = start
	velocity = start_velocity
	damage = hit_damage
	rotation = velocity.angle()


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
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
	queue_free()
