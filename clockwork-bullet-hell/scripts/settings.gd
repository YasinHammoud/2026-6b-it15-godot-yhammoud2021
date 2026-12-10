extends Node
## Autoload "Settings": player options, saved to user://settings.cfg and
## applied on startup. The settings screen (ui/menu/settings_panel.tscn)
## changes the values here, then calls apply() and save().

signal changed

const PATH: String = "user://settings.cfg"
const FPS_COUNTER: String = "res://ui/fps_counter.tscn"
## Actions the player can rebind (their first input event is the one changed).
const REBINDABLE: Array[StringName] = [
	&"move_up", &"move_down", &"move_left", &"move_right", &"shoot", &"reload", &"dash",
	&"watch_ability", &"watch_1", &"watch_2", &"watch_3", &"pause", &"restart", &"menu", &"map"]

# Audio (0..1)
var master_volume: float = 1.0
var music_volume: float = 1.0
var sfx_volume: float = 1.0
var muted: bool = false
# Video
var fullscreen: bool = false
## Window size = 640x360 times this (pixel-perfect integer scale).
var window_scale: int = 2
var vsync: bool = true
var show_fps: bool = false
# Accessibility
## Screenshake strength (0 = off, 1 = normal).
var shake: float = 1.0
## Softer, shorter hit flashes and no effect flashes.
var reduce_flashes: bool = false

var _fps_counter: CanvasLayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_settings()
	apply()


func apply() -> void:
	_set_bus(&"Master", 0.0 if muted else master_volume)
	_set_bus(&"Music", music_volume)
	_set_bus(&"Sfx", sfx_volume)
	ShakeCamera.shake_scale = shake
	Fx.reduce_flashes = reduce_flashes
	_apply_video()
	_apply_fps()
	changed.emit()


func save_settings(path: String = PATH) -> void:
	var cfg := ConfigFile.new()
	for key in _keys():
		cfg.set_value(key[0], key[1], get(key[1]))
	for action in REBINDABLE:
		var event := primary_event(action)
		if event:
			cfg.set_value("controls", action, event_to_text(event))
	cfg.save(path)


func load_settings(path: String = PATH) -> void:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return
	for key in _keys():
		set(key[1], cfg.get_value(key[0], key[1], get(key[1])))
	window_scale = clampi(window_scale, 1, max_window_scale())
	for action in REBINDABLE:
		var text: String = cfg.get_value("controls", action, "")
		var event := text_to_event(text)
		if event:
			rebind(action, event)


## Back to the project's default controls (project.godot).
func reset_controls() -> void:
	InputMap.load_from_project_settings()


func primary_event(action: StringName) -> InputEvent:
	var events := InputMap.action_get_events(action)
	return events[0] if not events.is_empty() else null


## Replaces the action's first event; its other events (e.g. arrow keys) stay.
func rebind(action: StringName, event: InputEvent) -> void:
	var events := InputMap.action_get_events(action)
	InputMap.action_erase_events(action)
	InputMap.action_add_event(action, event)
	for i in range(1, events.size()):
		InputMap.action_add_event(action, events[i])


func event_to_text(event: InputEvent) -> String:
	if event is InputEventKey:
		return "key:%d" % (event as InputEventKey).physical_keycode
	if event is InputEventMouseButton:
		return "mouse:%d" % (event as InputEventMouseButton).button_index
	return ""


func text_to_event(text: String) -> InputEvent:
	var parts := text.split(":")
	if parts.size() != 2 or not parts[1].is_valid_int():
		return null
	if parts[0] == "key":
		var key := InputEventKey.new()
		key.physical_keycode = int(parts[1]) as Key
		return key
	if parts[0] == "mouse":
		var mouse := InputEventMouseButton.new()
		mouse.button_index = int(parts[1]) as MouseButton
		return mouse
	return null


## Readable name for a button label, e.g. "W" or "Mouse 1".
func event_label(event: InputEvent) -> String:
	if event is InputEventKey:
		return OS.get_keycode_string((event as InputEventKey).physical_keycode)
	if event is InputEventMouseButton:
		var index: int = (event as InputEventMouseButton).button_index
		return ["", "LMB", "RMB", "MMB"][index] if index <= 3 else "Mouse %d" % index
	return "-"


func max_window_scale() -> int:
	var screen: Vector2i = DisplayServer.screen_get_size()
	return maxi(1, mini(screen.x / 640, screen.y / 360))


func _keys() -> Array:
	return [
		["audio", "master_volume"], ["audio", "music_volume"], ["audio", "sfx_volume"], ["audio", "muted"],
		["video", "fullscreen"], ["video", "window_scale"], ["video", "vsync"], ["video", "show_fps"],
		["accessibility", "shake"], ["accessibility", "reduce_flashes"]]


func _set_bus(bus: StringName, linear: float) -> void:
	var index: int = AudioServer.get_bus_index(bus)
	if index >= 0:
		AudioServer.set_bus_mute(index, linear <= 0.001)
		AudioServer.set_bus_volume_db(index, _default_db(bus) + linear_to_db(maxf(linear, 0.001)))


## The bus levels from default_bus_layout.tres are "100%".
func _default_db(bus: StringName) -> float:
	match bus:
		&"Music":
			return -12.0
		&"Sfx":
			return -6.0
	return 0.0


## True when the game runs inside the editor's Game tab, which ignores
## window mode and size changes.
func is_embedded() -> bool:
	return Engine.is_embedded_in_editor()


func _apply_video() -> void:
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
	if is_embedded():
		return
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	var size := Vector2i(640, 360) * window_scale
	DisplayServer.window_set_size(size)
	var screen := DisplayServer.screen_get_size()
	DisplayServer.window_set_position(DisplayServer.screen_get_position() + (screen - size) / 2)


func _apply_fps() -> void:
	if show_fps and _fps_counter == null:
		_fps_counter = (load(FPS_COUNTER) as PackedScene).instantiate()
		add_child(_fps_counter)
	elif not show_fps and _fps_counter != null:
		_fps_counter.queue_free()
		_fps_counter = null
