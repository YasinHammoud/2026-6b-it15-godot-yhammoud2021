class_name Ballista
extends TimedEnemy
## Ballista: shows a long aim line that follows the player, locks it (`lock_time`, the line
## blinks), then fires one very fast bolt along it. Moving after the lock dodges it.

const WORLD_LAYER: int = 1
## Longest the aim line gets. It stops at walls and pillars first, so this only has
## to be longer than the biggest room's diagonal (1152x752 is about 1380 px).
const MAX_RANGE: float = 2000.0
## Closer than this share of keep_distance it backs off at PANIC_SPEED times its speed.
const PANIC_SHARE: float = 0.55
const PANIC_SPEED: float = 3.0

var _aim: float = 0.0

@onready var _line: Sprite2D = $AimLine


func _on_wait() -> void:
	_line.visible = false


func _on_windup() -> void:
	_line.visible = true


func _on_attack() -> void:
	_line.visible = false
	emitter.fire(_aim)


## Repositions only between shots; scrambles back fast when the player gets close.
func _move(player: Node2D) -> Vector2:
	if phase != Phase.WAIT:
		return Vector2.ZERO
	var close: bool = global_position.distance_to(player.global_position) < data.keep_distance * PANIC_SHARE
	return _steer(player) * (PANIC_SPEED if close else 1.0)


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
