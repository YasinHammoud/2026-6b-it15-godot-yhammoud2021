extends Node
## Autoload "Cursor": the mouse cursor. A brass crosshair while you can shoot, a clock hand
## everywhere else. It is the system's own cursor with our picture (so it never lags behind),
## enlarged by the same whole number as the game's pixels.

const POINTER: Texture2D = preload("res://assets/ui/cursor/pointer.png")
const CROSSHAIR: Texture2D = preload("res://assets/ui/cursor/crosshair.png")
const POINTER_TIP: Vector2 = Vector2(1, 1)
const CROSSHAIR_MIDDLE: Vector2 = Vector2(8.5, 8.5)

var aiming: bool = false
var _scale: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_update()


func _process(_delta: float) -> void:
	_update()


func _update() -> void:
	var now_aiming: bool = _can_shoot()
	var size: Vector2i = get_window().size
	var now_scale: int = clampi(mini(size.x / 640, size.y / 360), 1, 8)
	if now_aiming == aiming and now_scale == _scale:
		return
	aiming = now_aiming
	_scale = now_scale
	var image: Image = (CROSSHAIR if aiming else POINTER).get_image()
	image.resize(image.get_width() * _scale, image.get_height() * _scale, Image.INTERPOLATE_NEAREST)
	var spot: Vector2 = CROSSHAIR_MIDDLE if aiming else POINTER_TIP
	Input.set_custom_mouse_cursor(ImageTexture.create_from_image(image), Input.CURSOR_ARROW, spot * _scale)


func _can_shoot() -> bool:
	if GameState.state != GameState.State.PLAYING:
		return false
	var player := get_tree().get_first_node_in_group(&"player") as Player
	return player != null and player.armed and player.visible
