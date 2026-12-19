class_name PlayerAim
extends Sprite2D
## Where the player aims, placed under the Player as `Aim`: at the mouse, or with a
## controller along the right stick. The sprite is the crosshair, only shown with a
## controller (the mouse has its own, see Cursor). An untouched right stick keeps its
## last direction; after `follow_delay` without aiming or shooting you look where you walk.

@export var distance: float = 110.0
@export var follow_delay: float = 0.6

var _dir: Vector2 = Vector2.LEFT
var _idle: float = 0.0

@onready var _player: Player = get_parent() as Player


func _ready() -> void:
	top_level = true
	hide()


func point() -> Vector2:
	if not Pad.active:
		return get_global_mouse_position()
	var stick: Vector2 = Pad.aim_stick()
	if stick != Vector2.ZERO:
		_dir = stick.normalized()
	return _player.global_position + _dir * distance


func _process(delta: float) -> void:
	var at: Vector2 = point()
	visible = Pad.active and _player.armed
	global_position = at
	if not Pad.active:
		_dir = _player.global_position.direction_to(at)
		return
	var busy: bool = Pad.aim_stick() != Vector2.ZERO or (_player.armed and Input.is_action_pressed(&"shoot"))
	_idle = 0.0 if busy else _idle + delta
	var walk := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if _idle > follow_delay and walk != Vector2.ZERO:
		_dir = walk.normalized()


## The player is held still for a scene: no crosshair in it.
func _notification(what: int) -> void:
	if what == NOTIFICATION_DISABLED:
		hide()
