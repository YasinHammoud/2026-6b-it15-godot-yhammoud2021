extends Node
## Autoload "Pad": knows whether the player uses a controller or the mouse and keyboard
## right now. The last thing touched wins; `changed` tells every label that names a key.
## With a controller the mouse cursor is hidden and the right stick aims (see PlayerAim).

signal changed

## A resting stick or a nudged table never switches the device.
const STICK_ON: float = 0.5
const MOUSE_ON: float = 3.0
## How far the right stick looks ahead, in screen pixels (FollowCamera leans by a share of it).
const LOOK: float = 220.0

var active: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# The window's signal comes before any node can swallow the event.
	get_window().window_input.connect(_on_window_input)
	Input.joy_connection_changed.connect(_on_connection_changed)


## True for anything that comes from a controller.
static func is_pad(event: InputEvent) -> bool:
	return event is InputEventJoypadButton or event is InputEventJoypadMotion


## The right stick, 0 to 1 long.
func aim_stick() -> Vector2:
	return Input.get_vector(&"aim_left", &"aim_right", &"aim_up", &"aim_down")


## Where the player looks, from the middle of the screen.
func look_offset() -> Vector2:
	if active:
		return aim_stick() * LOOK
	return get_viewport().get_mouse_position() - get_viewport().get_visible_rect().size / 2.0


## The shoulder buttons turn the pages of a panel. True when `event` did.
func switch_tab(event: InputEvent, tabs: TabContainer) -> bool:
	var button := event as InputEventJoypadButton
	if button == null or not button.pressed:
		return false
	if button.button_index == JOY_BUTTON_LEFT_SHOULDER:
		return tabs.select_previous_available()
	if button.button_index == JOY_BUTTON_RIGHT_SHOULDER:
		return tabs.select_next_available()
	return false


func _on_window_input(event: InputEvent) -> void:
	if event is InputEventJoypadButton:
		_use(true)
	elif event is InputEventJoypadMotion:
		if absf((event as InputEventJoypadMotion).axis_value) > STICK_ON:
			_use(true)
	elif event is InputEventMouseMotion:
		if (event as InputEventMouseMotion).relative.length() > MOUSE_ON:
			_use(false)
	elif event is InputEventKey or event is InputEventMouseButton:
		_use(false)


func _use(pad: bool) -> void:
	if pad == active:
		return
	active = pad
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if pad else Input.MOUSE_MODE_VISIBLE
	changed.emit()


## The controller's battery died mid-fight: pause instead of standing still.
func _on_connection_changed(_device: int, connected: bool) -> void:
	if connected or not active:
		return
	if GameState.state == GameState.State.PLAYING:
		GameState.toggle_pause()
