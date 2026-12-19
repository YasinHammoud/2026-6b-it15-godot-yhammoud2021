class_name MechanismAttack
extends Node2D
## Base of the Master Mechanism's attacks: placed children that the boss starts one after
## another and ticks every physics frame with the warped delta.

const BULLET: PackedScene = preload("res://scenes/bullets/enemy_bullet.tscn")

var phase: MechanismPhase


func start(new_phase: MechanismPhase, _player: Player) -> void:
	phase = new_phase


func is_busy() -> bool:
	return false


func tick(_delta: float, _player: Player) -> void:
	pass


## Ends at once and leaves nothing behind (a phase change).
func stop() -> void:
	pass


func shoot(from: Vector2, flight: Vector2) -> void:
	var bullet: Bullet = BULLET.instantiate()
	bullet.setup(from, flight, 1)
	get_tree().current_scene.add_child(bullet)
