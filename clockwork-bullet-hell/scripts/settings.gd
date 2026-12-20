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
	&"watch_ability", &"interact", &"pause", &"restart", &"menu", &"map"]
## The sticks are fixed.
const MOVES: Array[StringName] = [&"move_up", &"move_left", &"move_down", &"move_right"]
## Actions a controller's trigger can do. The others listen to events, and a trigger sends
## many of them per pull.
const TRIGGER_ACTIONS: Array[StringName] = [&"shoot", &"reload", &"dash", &"watch_ability", &"map"]

## "en" or "de"; empty = the system's language (English if there is no translation).
var language: String = ""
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
## With a controller the aim leans a little toward enemies (PlayerAim).
var aim_assist: bool = true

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
	_apply_language()
	changed.emit()


func save_settings(path: String = PATH) -> void:
	var cfg := ConfigFile.new()
	for key in _keys():
		cfg.set_value(key[0], key[1], get(key[1]))
	for action in REBINDABLE:
		for pad: bool in [false, true]:
			var event := primary_event(action, pad)
			if event and not (pad and action in MOVES):
				cfg.set_value(_section(pad), action, event_to_text(event))
	cfg.save(path)


func load_settings(path: String = PATH) -> void:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return
	for key in _keys():
		set(key[1], cfg.get_value(key[0], key[1], get(key[1])))
	window_scale = clampi(window_scale, 1, max_window_scale())
	for action in REBINDABLE:
		for pad: bool in [false, true]:
			var text: String = cfg.get_value(_section(pad), action, "")
			var event := text_to_event(text)
			if event and Pad.is_pad(event) == pad:
				rebind(action, event)


## Back to the project's default controls (project.godot).
func reset_controls() -> void:
	InputMap.load_from_project_settings()


func _section(pad: bool) -> String:
	return "controls_pad" if pad else "controls"


## The action's first key or mouse button, or its first controller input.
func primary_event(action: StringName, pad: bool = false) -> InputEvent:
	for event in InputMap.action_get_events(action):
		if Pad.is_pad(event) == pad:
			return event
	return null


## Replaces the action's first event of the same device; its others (e.g. arrow keys) stay.
func rebind(action: StringName, event: InputEvent) -> void:
	var events := InputMap.action_get_events(action)
	var at: int = events.find(primary_event(action, Pad.is_pad(event)))
	if at < 0:
		events.append(event)
	else:
		events[at] = event
	InputMap.action_erase_events(action)
	for kept in events:
		InputMap.action_add_event(action, kept)


## The key or button to press for ction, on the device in use.
func action_label(action: StringName) -> String:
	return event_label(primary_event(action, Pad.active))


## Translates the text and fills in "{dash}" and so on with "[Space]"; also {move} and {aim}.
func fill_keys(text: String) -> String:
	text = tr(text)
	var moves: String = "[%s]" % tr("Left Stick") if Pad.active else "".join(MOVES.map(func(a: StringName) -> String: return "[%s]" % action_label(a)))
	text = text.replace("{move}", moves).replace("{aim}", tr("the right stick") if Pad.active else tr("the mouse"))
	for action in InputMap.get_actions():
		var token := "{%s}" % action
		if text.contains(token):
			text = text.replace(token, PadNames.framed(action_label(action)))
	return text


func event_to_text(event: InputEvent) -> String:
	if event is InputEventKey:
		return "key:%d" % (event as InputEventKey).physical_keycode
	if event is InputEventMouseButton:
		return "mouse:%d" % (event as InputEventMouseButton).button_index
	if event is InputEventJoypadButton:
		return "button:%d" % (event as InputEventJoypadButton).button_index
	if event is InputEventJoypadMotion:
		return "trigger:%d" % (event as InputEventJoypadMotion).axis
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
	if parts[0] == "button":
		var button := InputEventJoypadButton.new()
		button.device = -1  # any controller
		button.button_index = int(parts[1]) as JoyButton
		return button
	if parts[0] == "trigger":
		var motion := InputEventJoypadMotion.new()
		motion.device = -1
		motion.axis = int(parts[1]) as JoyAxis
		motion.axis_value = 1.0
		return motion
	return null


## Readable name for a button label, e.g. "W" or "Mouse 1".
func event_label(event: InputEvent) -> String:
	if event is InputEventKey:
		return tr(OS.get_keycode_string(_printed_key((event as InputEventKey).physical_keycode)))
	if event is InputEventMouseButton:
		var index: int = (event as InputEventMouseButton).button_index
		return tr(["", "LMB", "RMB", "MMB"][index]) if index <= 3 else tr("Mouse %d") % index
	return tr(PadNames.label(event))


## Keys are bound by place; this is what stands on them here (Y and Z swap on a German keyboard).
func _printed_key(physical: Key) -> Key:
	if DisplayServer.get_name() == "headless":
		return physical
	var printed: Key = DisplayServer.keyboard_get_keycode_from_physical(physical)
	return printed if printed != KEY_NONE else physical


func max_window_scale() -> int:
	var screen: Vector2i = DisplayServer.screen_get_size()
	return maxi(1, mini(screen.x / 640, screen.y / 360))


func _keys() -> Array:
	return [
		["game", "language"],
		["audio", "master_volume"], ["audio", "music_volume"], ["audio", "sfx_volume"], ["audio", "muted"],
		["video", "fullscreen"], ["video", "window_scale"], ["video", "vsync"], ["video", "show_fps"],
		["accessibility", "shake"], ["accessibility", "reduce_flashes"],
		["accessibility", "aim_assist"]]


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


## Labels translate themselves; the ones that name keys are built again.
func _apply_language() -> void:
	var wanted: String = language
	if wanted == "":
		wanted = "de" if OS.get_locale_language() == "de" else "en"
	if TranslationServer.get_locale() != wanted:
		TranslationServer.set_locale(wanted)
		Pad.changed.emit()


func _apply_fps() -> void:
	if show_fps and _fps_counter == null:
		_fps_counter = (load(FPS_COUNTER) as PackedScene).instantiate()
		add_child(_fps_counter)
	elif not show_fps and _fps_counter != null:
		_fps_counter.queue_free()
		_fps_counter = null
