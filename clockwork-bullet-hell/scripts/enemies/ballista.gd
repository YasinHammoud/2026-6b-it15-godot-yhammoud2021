class_name Ballista
extends TimedEnemy
## Ballista: shows a long aim line that follows the player, locks it (`lock_time`, the line
## blinks), then fires one very fast bolt along it. Moving after the lock dodges it.

const WORLD_LAYER: int = 1
## Longest the aim line gets (it stops at walls and pillars).
const MAX_RANGE: float = 640.0

var _aim: float = 0.0

@onready var _line: Sprite2D = $AimLine


func _on_wait() -> void:
	_line.visible = false


func _on_windup() -> void:
	_line.visible = true


func _on_attack() -> void:
	_line.visible = false
	emitter.fire(_aim)


func _move(player: Node2D) -> Vector2:
	return _steer(player) if phase == Phase.WAIT else Vector2.ZERO


func _update(_delta: float, _player: Node2D) -> void:
	if not is_locked():
		_aim = emitter.aim_angle()
	_body.rotation = _aim
	if not _line.visible:
		return
	_line.rotation = _aim
	_line.scale.x = _line_length() / _line.texture.get_width()
	var blink: bool = is_locked() and int(_timer * 20.0) % 2 == 0
	_line.modulate.a = 1.0 if blink or not is_locked() else 0.35


func _line_length() -> float:
	var end: Vector2 = global_position + Vector2.RIGHT.rotated(_aim) * MAX_RANGE
	var query := PhysicsRayQueryParameters2D.create(global_position, end, WORLD_LAYER)
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	return global_position.distance_to(hit.position) if not hit.is_empty() else MAX_RANGE
