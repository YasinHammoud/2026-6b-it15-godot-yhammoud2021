extends SceneTree
## Dev test (not part of the game): the main menu's buttons for The Tower Remembers.
##   godot --headless --path . -s res://scripts/dev/tower/menu_test.gd
## Presses real ui actions, so it also checks that keyboard and controller reach everything.
## Writes its own user://save.cfg: point APPDATA at a scratch folder first. Exit code 1 when
## a check fails.

const SAVE := "user://save.cfg"
const MENU := "res://ui/menu/main_menu.tscn"
const WORKSHOP := "res://scenes/hub/workshop.tscn"

var _failed: bool = false
var _started: bool = false
var _unlocks: Node
var _tower_save: GDScript


func _process(_delta: float) -> bool:
	if not _started:
		_started = true
		_run()
	return false


func _run() -> void:
	if OS.get_environment("APPDATA").to_lower().ends_with("appdata\\roaming"):
		print("FAIL this is the real user folder: set APPDATA to a scratch folder")
		quit(1)
		return
	_unlocks = root.get_node(^"Unlocks")
	_tower_save = load("res://scripts/unlocks/tower_save.gd")
	_tower_save.remove()
	await _open_menu(false)
	_check("not beaten yet: no button", not _button("Buttons/Tower").visible and not _button("StartOver").visible)
	await _press([&"ui_down"])
	_check("not beaten yet: down goes to Tutorial", _focus() == "Tutorial")
	await _check_first_start()
	await _check_with_save()
	await _check_dev_unlock()
	print("FAILED" if _failed else "ALL PASSED")
	quit(1 if _failed else 0)


func _check_first_start() -> void:
	await _open_menu(true)
	_check("beaten: the button is there, Start over is not", _button("Buttons/Tower").visible and not _button("StartOver").visible)
	await _press([&"ui_down"])
	_check("down from Play reaches it", _focus() == "Tower")
	await _press([&"ui_right"])
	_check("right goes nowhere hidden", root.gui_get_focus_owner().is_visible_in_tree())
	_button("Buttons/Tower").grab_focus()
	await _press([&"ui_accept"])
	var panel: Control = current_scene.get_node(^"TowerPanel")
	_check("it opens the explanation", panel.visible and panel.get_node(^"Explain").visible and not panel.get_node(^"Confirm").visible)
	await _press([&"ui_down", &"ui_right", &"ui_down", &"ui_right"])
	_check("the focus stays in the panel, on Back", _focus() == "Back")
	await _press([&"ui_accept"])
	_check("Back closes it, focus on the button", not panel.visible and _focus() == "Tower" and not _tower_save.exists())
	await _press([&"ui_accept", &"ui_accept"])
	await _wait(10)
	_check("Start leads to the new save's workshop", current_scene.scene_file_path == WORKSHOP and _unlocks.is_tower_save())


func _check_with_save() -> void:
	_unlocks.end_run(true, 100, 40)
	await _open_menu(true)
	_check("with a save: both buttons, normal save shown", _button("StartOver").visible and _unlocks.banked == 123)
	await _press([&"ui_down", &"ui_right"])
	_check("right of the button is Start over", _focus() == "StartOver")
	await _press([&"ui_accept"])
	var panel: Control = current_scene.get_node(^"TowerPanel")
	_check("it asks first, focus on Back", panel.visible and panel.get_node(^"Confirm").visible
		and not panel.get_node(^"Explain").visible and _focus() == "Back")
	await _press([&"ui_cancel"])
	_check("cancel closes it, focus on Start over", not panel.visible and _focus() == "StartOver")
	await _press([&"ui_left", &"ui_accept"])
	await _wait(10)
	_check("the button goes straight to the workshop", current_scene.scene_file_path == WORKSHOP
		and _unlocks.is_tower_save() and _unlocks.banked == 40)
	await _open_menu(true)
	await _press([&"ui_down", &"ui_right", &"ui_accept", &"ui_left", &"ui_accept"])
	await _wait(10)
	_check("Start over gives a new save", current_scene.scene_file_path == WORKSHOP
		and _unlocks.is_tower_save() and _unlocks.banked == 0)


func _check_dev_unlock() -> void:
	await _open_menu(true)
	var dev: Control = current_scene.get_node(^"DevPanel")
	for on: bool in [true, false]:
		dev.open()
		dev.get_node(^"Buttons/UnlockAll").button_pressed = on
		dev.close()
		_check("unlock all %s: buttons %s" % ["on" if on else "off", "off" if on else "on"],
			_button("Buttons/Tower").disabled == on and _button("StartOver").disabled == on)


## A fresh main menu over a normal save with 123 cogs.
func _open_menu(beaten: bool) -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("unlocks", "banked_cogs", 123)
	cfg.set_value("unlocks", "story_seen", PackedStringArray(["flashback", "intro"]))
	if beaten:
		cfg.set_value("codex", "bosses/master_mechanism", 1)
	cfg.save(SAVE)
	if not _unlocks.is_tower_save():
		_unlocks._forget()
		_unlocks._load()
	change_scene_to_file(MENU)
	await _wait(5)


func _press(actions: Array[StringName]) -> void:
	for action in actions:
		for down: bool in [true, false]:
			var event := InputEventAction.new()
			event.action = action
			event.pressed = down
			Input.parse_input_event(event)
			await _wait(2)


func _wait(frames: int) -> void:
	for i in frames:
		await process_frame


func _button(path: String) -> Button:
	return current_scene.get_node(path)


func _focus() -> String:
	var owner := root.gui_get_focus_owner()
	return String(owner.name) if owner else ""


func _check(what: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", what])
	_failed = _failed or not ok
