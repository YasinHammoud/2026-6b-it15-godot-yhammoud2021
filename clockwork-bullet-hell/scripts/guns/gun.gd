class_name Gun
extends Node2D
## Points at a target and spawns bullets described by GunData.

@export var data: GunData

var _cooldown: float = 0.0

@onready var _muzzle: Marker2D = $Muzzle


func _process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)


func aim_at(target: Vector2) -> void:
	look_at(target)
	# Flip the sprite so the gun is never upside down when aiming left.
	scale.y = -1.0 if absf(wrapf(rotation, -PI, PI)) > PI / 2.0 else 1.0


func try_fire() -> void:
	if data == null or _cooldown > 0.0:
		return
	_cooldown = data.fire_interval
	var spread: float = deg_to_rad(randf_range(-data.spread_degrees, data.spread_degrees))
	var direction := Vector2.RIGHT.rotated(global_rotation + spread)
	var bullet: Bullet = data.bullet_scene.instantiate()
	bullet.setup(_muzzle.global_position, direction * data.bullet_speed, data.damage)
	get_tree().current_scene.add_child(bullet)
