extends SceneTree
## Dev test (not part of the game): the main menu's buttons for The Tower Remembers.
##   godot --headless --path . -s res://scripts/dev/tower/menu_test.gd
## Presses real ui actions, so it also checks that keyboard and controller reach everything.
## Writes its own user://save.cfg: point APPDATA at a scratch folder first. Exit code 1 when
## a check fails.

const SAVE := "user://save.cfg"
const MENU := "res://ui/menu/main_menu.tscn"
const TOWER := "user://tower_save.cfg"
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
	_check("not beaten yet: a debug build has the button all the same", _button("Buttons/Tower").visible and not _button("StartOver").visible)
	await _press([&"ui_down"])
	_check("not beaten yet: down goes to it", _focus() == "Tower")
	await _check_first_start()
	await _check_with_save()
	await _check_dev_unlock()
	await _check_progress_kept()
	await _check_unreadable()
	await _check_failed_start()
	print("FAILED" if _failed else "ALL PASSED")
	quit(1 if _failed else 0)


func _check_first_start() -> void:
	await _open_menu(false)
	_check("no tower save yet: the button is there, Start over is not", _button("Buttons/Tower").visible and not _button("StartOver").visible)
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


## What a climb changed only in memory is saved on the way to the menu, in both saves.
func _check_progress_kept() -> void:
	_tower_save.remove()
	await _open_menu(false)
	var boss: Resource = load("res://data/bosses/master_mechanism.tres")
	_unlocks.stats.runs = 22
	_unlocks.stats.bosses_beaten = 1
	_unlocks.codex.note_killed(boss)
	_unlocks.codex.note_killed(boss)
	await _quit_to_menu()
	_check("final boss beaten, then quit: the button is offered", _button("Buttons/Tower").visible)
	_unlocks.start_tower_save()
	_unlocks.stats.runs += 1
	_unlocks.codex.note_killed(boss)
	await _quit_to_menu()
	_check("the normal save kept its progress", not _unlocks.is_tower_save() and _unlocks.stats.runs == 22
		and _unlocks.stats.bosses_beaten == 1 and _unlocks.codex.kills(boss) == 2)
	_check("Start over is offered", _button("StartOver").visible)
	_unlocks.use_tower_save()
	_check("the tower save kept its progress", _unlocks.stats.runs == 1 and _unlocks.codex.kills(boss) == 3)
	_unlocks.stats.runs = 9
	var held := Thread.new()
	held.start(_hold_file.bind(TOWER, 150))
	OS.delay_msec(20)
	await _quit_to_menu()
	held.wait_to_finish()
	_unlocks.use_tower_save()
	_check("save file in use for a moment on the way to the menu: nothing lost", _unlocks.stats.runs == 9)
	_unlocks.use_normal_save()
	var before := FileAccess.get_file_as_bytes(SAVE)
	root.get_node(^"GameState").practice = load("res://scripts/dev/practice_setup.gd").new()
	_unlocks.stats.runs += 5
	await _quit_to_menu()
	_check("a practice game saves nothing", FileAccess.get_file_as_bytes(SAVE) == before)


func _check_unreadable() -> void:
	await _open_menu(true)
	_check("save readable: no note", not _shown(^"SaveNote"))
	_unlocks.start_tower_save()
	var good := FileAccess.get_file_as_bytes(SAVE)
	FileAccess.open(SAVE, FileAccess.WRITE).store_string("[unlocks]\nwatches=Packed(")
	var damaged := FileAccess.get_file_as_bytes(SAVE)
	await _quit_to_menu()
	_check("damaged save: the menu says so", _shown(^"SaveNote"))
	await _check_note_fits()
	await _quit_to_menu()
	_check("damaged save: still there, still said", _shown(^"SaveNote") and FileAccess.get_file_as_bytes(SAVE) == damaged)
	FileAccess.open(SAVE, FileAccess.WRITE).store_buffer(good)
	await _quit_to_menu()
	_check("readable again: no note, 123 cogs", not _shown(^"SaveNote") and _unlocks.banked == 123)
	FileAccess.open(TOWER, FileAccess.WRITE).store_buffer(damaged)
	await _press([&"ui_down", &"ui_accept"])
	await _wait(10)
	_check("damaged tower save: said in the menu, normal save in use", current_scene.scene_file_path == MENU
		and _shown(^"SaveNote") and not _unlocks.is_tower_save() and _unlocks.banked == 123)
	_check("damaged tower save: left alone", FileAccess.get_file_as_bytes(TOWER) == damaged)


## What to do about it is on the screen in both languages, next to nothing else.
func _check_note_fits() -> void:
	var settings: Node = root.get_node(^"Settings")
	var note := current_scene.get_node(^"SaveNote") as Control
	for language: String in ["de", "en"]:
		settings.language = language
		settings.apply()
		await _wait(3)
		var text := note.get_node_or_null(^"Lines/Text") as Label
		var path := note.get_node_or_null(^"Lines/Path") as Label
		_check("%s: the note names the file to move or delete" % language, text != null and "save.cfg" in text.atr(text.text)
			and (language == "en") == ("delete save.cfg" in text.atr(text.text)))
		if text == null or path == null:
			continue
		current_scene.show_path("C:/Users/yhamm/AppData/Roaming/Godot/app_userdata/Clockwork Bullet Hell/save.cfg")
		await _wait(3)
		var clear := Rect2(0, 0, 640, 360).encloses(note.get_global_rect())
		for button: Control in current_scene.get_node(^"Buttons").get_children():
			clear = clear and not (button.visible and button.get_global_rect().intersects(note.get_global_rect()))
		_check("%s: it fits, with the path" % language, clear and path.visible and text.get_line_count() == 2
			and path.get_minimum_size().x <= path.size.x)
		current_scene.show_path("C:/" + "a_long_folder/".repeat(9) + "save.cfg")
		_check("%s: a path that is too long is left out" % language, not path.visible)


func _check_failed_start() -> void:
	await _open_menu(true)
	FileAccess.set_read_only_attribute(TOWER, true)
	await _press([&"ui_down", &"ui_right", &"ui_accept", &"ui_left", &"ui_accept"])
	await _wait(10)
	_check("start fails: the panel stays and says so", _shown(^"TowerPanel") and _shown(^"TowerPanel/Failed"))
	FileAccess.set_read_only_attribute(TOWER, false)
	await _press([&"ui_cancel", &"ui_accept"])
	_check("opened again: no old message", _shown(^"TowerPanel") and not _shown(^"TowerPanel/Failed"))
	await _press([&"ui_left", &"ui_accept"])
	await _wait(10)
	_check("the next try works", current_scene.scene_file_path == WORKSHOP and _unlocks.is_tower_save())


func _hold_file(path: String, msec: int) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	OS.delay_msec(msec)
	file.close()


func _quit_to_menu() -> void:
	root.get_node(^"GameState").go_to_menu()
	await _wait(5)


func _shown(path: NodePath) -> bool:
	var node := current_scene.get_node_or_null(path) as Control
	return node != null and node.is_visible_in_tree()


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
