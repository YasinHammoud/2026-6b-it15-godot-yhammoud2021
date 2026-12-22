class_name PathGhost
extends MechanismAttack
## The hint before the duel. While it records, a red lamp on the barrel blinks and clicks.
## Started once, a faint ghost of the player walks their last seconds again and fires a few
## shots at where they are now. It can't be hit.

const APPEAR_TIME: float = 0.9
const ALPHA: float = 0.5
const CLICK_EVERY: float = 1.0
const WALK_FPS: float = 12.0

var recording: bool = false

var _path: PackedVector2Array = PackedVector2Array()
var _step: float = 0.0
var _appear: float = 0.0
var _shot: float = 0.0
var _walking: bool = false
var _click: float = 0.0

@onready var _ghost: Sprite2D = $Ghost
@onready var _lamp: Sprite2D = $Lamp


## Called every physics frame while `recording`.
func record(delta: float, player: Player, seconds: float) -> void:
	_path.append(player.global_position)
	if _path.size() > int(seconds * Engine.physics_ticks_per_second):
		_path.remove_at(0)
	_click -= delta
	if _click <= 0.0:
		_click = CLICK_EVERY
		AudioManager.play(&"mechanism_record", -9.0)
	_lamp.show()
	_lamp.frame = 1 if _click > CLICK_EVERY * 0.5 else 0


func start(new_phase: MechanismPhase, player: Player) -> void:
	super(new_phase, player)
	if not recording or _path.is_empty():
		return
	recording = false
	_lamp.frame = 1
	_walking = true
	_step = 0.0
	_appear = APPEAR_TIME
	_shot = phase.ghost_shot_every
	_ghost.global_position = _path[0]
	_ghost.modulate.a = 0.0
	_ghost.show()
	AudioManager.play(&"mechanism_record")


func is_busy() -> bool:
	return _walking


func tick(delta: float, player: Player) -> void:
	if not _walking:
		return
	if _appear > 0.0:
		_appear -= delta
		_ghost.modulate.a = ALPHA * (1.0 - maxf(_appear, 0.0) / APPEAR_TIME)
		return
	_step += delta * Engine.physics_ticks_per_second
	if int(_step) >= _path.size():
		stop()
		return
	var next: Vector2 = _path[int(_step)]
	var walks: bool = next.distance_squared_to(_ghost.global_position) > 0.2
	_ghost.global_position = next
	_ghost.flip_h = player.global_position.x > next.x
	_ghost.frame = (6 if walks else 0) + int(_step / Engine.physics_ticks_per_second * WALK_FPS) % 6
	_shot -= delta
	if _shot <= 0.0:
		_shot = phase.ghost_shot_every
		shoot(next, next.direction_to(player.global_position) * phase.ghost_shot_speed)
		AudioManager.play(&"shoot", -10.0)


func stop() -> void:
	_walking = false
	recording = false
	_path.clear()
	_ghost.hide()
	_lamp.hide()
