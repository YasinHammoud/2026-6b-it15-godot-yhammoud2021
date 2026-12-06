class_name Bullet
extends Area2D
## Straight-flying projectile. Layers decide who it can hit (see the scene).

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
	position += velocity * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_hit"):
		# A target that ignores the hit (e.g. mid-dash) lets the bullet fly on.
		if not body.take_hit(damage):
			return
	queue_free()
