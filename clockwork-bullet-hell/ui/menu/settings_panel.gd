extends Control
## Settings screen. It is placed (hidden) in the main menu and in the HUD.
## Every control writes straight into the Settings autoload and applies it;
## Back (or Esc) saves to user://settings.cfg and closes the panel.

signal closed

## In the order of the Language tab's options.
const LANGUAGES: Array[String] = ["en", "de"]

var _waiting_action: StringName = &""
## The key asked for is the controller's.
var _waiting_pad: bool = false

@onready var _master: HSlider = $Tabs/Audio/Master/Slider
@onready var _music: HSlider = $Tabs/Audio/Music/Slider
@onready var _sfx: HSlider = $Tabs/Audio/Sfx/Slider
@onready var _mute: CheckBox = $Tabs/Audio/Mute
@onready var _fullscreen: CheckBox = $Tabs/Video/Fullscreen
@onready var _scale: OptionButton = $Tabs/Video/Scale/Option
@onready var _vsync: CheckBox = $Tabs/Video/VSync
@onready var _show_fps: CheckBox = $Tabs/Video/ShowFps
@onready var _shake: HSlider = $Tabs/Accessibility/Shake/Slider
@onready var _reduce_flashes: CheckBox = $Tabs/Accessibility/ReduceFlashes
@onready var _aim_assist: CheckBox = $Tabs/Accessibility/AimAssist
@onready var _language: OptionButton = $Tabs/Language/Choice/Option
@onready var _bindings: VBoxContainer = $Tabs/Controls/Scroll/List


func _ready() -> void:
	hide()
	_connect_slider(_master, "master_volume")
	_connect_slider(_music, "music_volume")
	_connect_slider(_sfx, "sfx_volume")
	_connect_slider(_shake, "shake")
	_connect_toggle(_mute, "muted")
	_connect_toggle(_fullscreen, "fullscreen")
	_connect_toggle(_vsync, "vsync")
	_connect_toggle(_show_fps, "show_fps")
	_connect_toggle(_reduce_flashes, "reduce_flashes")
	_connect_toggle(_aim_assist, "aim_assist")
	_scale.item_selected.connect(func(index: int) -> void: _set_value("window_scale", _scale.get_item_id(index)))
	_language.item_selected.connect(_on_language_selected)
	for row in _bindings.get_children():
		(row.get_node("Key") as Button).pressed.connect(_start_rebind.bind(StringName(row.name), false))
		(row.get_node("Pad") as Button).pressed.connect(_start_rebind.bind(StringName(row.name), true))
	$Tabs/Controls/Reset.pressed.connect(_on_reset_controls)
	$Back.pressed.connect(close)


func open() -> void:
	_refresh()
	show()
	$Back.grab_focus()


func close() -> void:
	_waiting_action = &""
	Settings.save_settings()
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or _waiting_action != &"":
		return
	if Pad.switch_tab(event, $Tabs):
		get_viewport().set_input_as_handled()
		if get_viewport().gui_get_focus_owner() == null:
			$Back.grab_focus()
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func _input(event: InputEvent) -> void:
	if _waiting_action == &"":
		return
	if Pad.is_pad(event):
		get_viewport().set_input_as_handled()  # the stick must not move on meanwhile
	if _cancels(event):
		pass
	elif _fits(event):
		Settings.rebind(_waiting_action, Settings.text_to_event(Settings.event_to_text(event)))
	else:
		return
	get_viewport().set_input_as_handled()
	_waiting_action = &""
	_refresh_bindings()
	Settings.changed.emit()  # e.g. the HUD's controls hint


## Esc always; B on a controller while a key is asked for (there is no key to press on it).
func _cancels(event: InputEvent) -> bool:
	var key := event as InputEventKey
	if key and key.pressed and key.physical_keycode == KEY_ESCAPE:
		return true
	return not _waiting_pad and Pad.is_pad(event) and event.is_action_pressed(&"ui_cancel")


func _fits(event: InputEvent) -> bool:
	if not _waiting_pad:
		return (event is InputEventKey or event is InputEventMouseButton) and event.is_pressed() and not event.is_echo()
	var pull := event as InputEventJoypadMotion
	if pull:
		var trigger: bool = pull.axis == JOY_AXIS_TRIGGER_LEFT or pull.axis == JOY_AXIS_TRIGGER_RIGHT
		return trigger and pull.axis_value > 0.5 and _waiting_action in Settings.TRIGGER_ACTIONS
	return event is InputEventJoypadButton and event.is_pressed()

func _refresh() -> void:
	_master.set_value_no_signal(Settings.master_volume)
	_music.set_value_no_signal(Settings.music_volume)
	_sfx.set_value_no_signal(Settings.sfx_volume)
	_shake.set_value_no_signal(Settings.shake)
	for slider in [_master, _music, _sfx, _shake]:
		_show_percent(slider)
	_mute.set_pressed_no_signal(Settings.muted)
	_fullscreen.set_pressed_no_signal(Settings.fullscreen)
	_vsync.set_pressed_no_signal(Settings.vsync)
	_show_fps.set_pressed_no_signal(Settings.show_fps)
	_reduce_flashes.set_pressed_no_signal(Settings.reduce_flashes)
	_aim_assist.set_pressed_no_signal(Settings.aim_assist)
	var max_scale: int = Settings.max_window_scale()
	for i in _scale.item_count:
		_scale.set_item_disabled(i, _scale.get_item_id(i) > max_scale)
	_scale.select(_scale.get_item_index(Settings.window_scale))
	_scale.disabled = Settings.fullscreen or Settings.is_embedded()
	_fullscreen.disabled = Settings.is_embedded()
	$Tabs/Video/EmbedNote.visible = Settings.is_embedded()
	_language.select(LANGUAGES.find(TranslationServer.get_locale().left(2)))
	_refresh_bindings()


func _refresh_bindings() -> void:
	for row in _bindings.get_children():
		var action := StringName(row.name)
		for pad: bool in [false, true]:
			var button := row.get_node("Pad" if pad else "Key") as Button
			if action == _waiting_action and pad == _waiting_pad:
				button.text = "Press..."
			else:
				button.text = Settings.event_label(Settings.primary_event(action, pad))


func _start_rebind(action: StringName, pad: bool) -> void:
	_waiting_action = action
	_waiting_pad = pad
	_refresh_bindings()


func _on_language_selected(index: int) -> void:
	_set_value("language", LANGUAGES[index])
	_refresh_bindings()


func _on_reset_controls() -> void:
	Settings.reset_controls()
	_refresh_bindings()
	Settings.changed.emit()


func _connect_slider(slider: HSlider, key: String) -> void:
	slider.value_changed.connect(func(value: float) -> void:
		_show_percent(slider)
		_set_value(key, value))


func _connect_toggle(box: CheckBox, key: String) -> void:
	box.toggled.connect(func(on: bool) -> void:
		_set_value(key, on)
		_scale.disabled = Settings.fullscreen or Settings.is_embedded())


func _set_value(key: String, value: Variant) -> void:
	Settings.set(key, value)
	Settings.apply()


func _show_percent(slider: HSlider) -> void:
	(slider.get_parent().get_node("Value") as Label).text = "%d%%" % roundi(slider.value * 100.0)
