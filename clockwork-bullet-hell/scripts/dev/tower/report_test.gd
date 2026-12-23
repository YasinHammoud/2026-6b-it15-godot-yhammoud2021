extends "res://scripts/dev/tower/notes_test_base.gd"
## Dev test (not part of the game): the pin barrel in the workshop and its report.
##   godot --headless --path . -s res://scripts/dev/tower/report_test.gd
## Uses real input events for keyboard, controller and mouse. Exit code 1 when a check fails.

const FINDINGS := preload("res://scripts/dev/tower/made_up_findings.gd")
const MADE := preload("res://scripts/dev/tower/made_up_climbs.gd")
const WORKSHOP := "res://scenes/hub/workshop.tscn"
const MARKS := NOTES + "/marks.json"
const UNKNOWN := "The tower doesn't know you yet."
const THINKING := "The tower is still thinking..."

var _findings := FINDINGS.new()


func _run() -> void:
	await _set_language("en")
	await _open_workshop()
	_check("normal save: no barrel in the workshop", _barrel() == null and _at("Props/Bench") != null)
	_fresh()
	await _open_workshop()
	if _barrel() == null or _panel() == null:
		_check("tower save: the pin barrel is there", false)
		return
	await _check_open_and_close()
	await _check_prompts()
	await _check_no_way_behind()
	await _check_order()
	await _check_language()
	await _check_thinking()
	await _check_marks()
	await _check_details()
	await _check_fits()
	await _check_release()


func _check_open_and_close() -> void:
	for close: String in ["Esc", "circle", "Back"]:
		await _stand_at_barrel()
		await _press(&"interact")
		_check("interact opens it, focus on Back", _panel().visible and _focus() == "Back")
		_check("no notes: %s" % _status(), _status() == UNKNOWN and _sentences().is_empty())
		var before: Vector2 = _at("Player").position
		await _walk()
		_check("the player stands still", _at("Player").position == before)
		match close:
			"Esc":
				await _key(KEY_ESCAPE)
			"circle":
				await _pad(JOY_BUTTON_B)
			"Back":
				await _press(&"ui_accept")
		_check("%s closes it, still in the workshop" % close, not _panel().visible and current_scene.scene_file_path == WORKSHOP)
		await _walk()
		_check("and the player can walk", _at("Player").position.distance_to(before) > 5.0)


## Nothing of the prompt sticks out beside an open panel, at any station.
func _check_prompts() -> void:
	var prompt: Label = _at("Player/Interactor/Prompt")
	for station: Array in [["Barrel", "BarrelPanel", 66], ["Bench", "BenchPanel", 22], ["Rack", "RackPanel", 22], ["Lectern", "CodexPanel", 22]]:
		_at("Player").global_position = _at("Props/" + station[0]).global_position + Vector2(0, station[2])
		await _settle_player()
		var before := prompt.visible
		await _press(&"interact")
		await _settle_player()
		var panel: Control = _at("UI/" + station[1])
		_check("%s: interact opens its panel" % station[0], before and panel.visible)
		_check("%s: the prompt is gone then" % station[0], not prompt.visible)
		panel.close()
		await _settle_player()
		_check("%s: and comes back" % station[0], prompt.visible)


## The prompt would cover the player's head there.
func _check_no_way_behind() -> void:
	var player: Node2D = _at("Player")
	player.global_position = Vector2(120, 56)
	Input.action_press(&"move_left")
	await _physics(120)
	Input.action_release(&"move_left")
	_check("no way in between the barrel and the wall (x %d)" % player.global_position.x, player.global_position.x > 85.0 and player.global_position.x < 115.0)
	_check("no prompt over the head beside its top", not _at("Player/Interactor/Prompt").visible)


func _check_order() -> void:
	var known := _findings.seven()
	_know(known)
	_panel().open()
	_check("7 findings: the 5 strongest in order", _sentences() == known.slice(0, 5).map(_say))
	_check("each with its proof", _texts("Proof") == known.slice(0, 5).map(_prove) and not _at("UI/BarrelPanel/Status").visible)
	_panel().close()
	_know(known.slice(0, 2))
	_panel().open()
	_check("then 2: only those", _sentences() == known.slice(0, 2).map(_say))


## The panel stays open.
func _check_language() -> void:
	_know(_findings.seven())
	_panel().open()
	var english := _sentences() + _texts("Proof")
	await _set_language("de")
	var german := _sentences() + _texts("Proof")
	print("     %s" % "\n     ".join(german))
	_check("German while it is open: every line changed", german.size() == 10 and range(10).all(func(i: int) -> bool: return german[i] != english[i]))
	_check("also the pattern", german[1].begins_with("Bei wenig Leben"))
	await _set_language("en")
	_check("and back", _sentences() + _texts("Proof") == english)
	_know([])
	_panel().open()
	await _set_language("de")
	var label: Label = _at("UI/BarrelPanel/Status")
	_check("nothing known: %s" % label.atr(label.text), label.atr(label.text) == "Der Turm kennt dich noch nicht.")
	await _set_language("en")


func _check_thinking() -> void:
	_panel().close()
	_fill(3)
	_memory._think()
	_panel().open()
	_check("while thinking: %s" % _status(), _memory.is_thinking() and _status() == THINKING and _sentences().is_empty())
	_at("UI/BarrelPanel/Details").pressed.emit()
	_check("the details say so too", "THINKING" in _details_text())
	await _press(&"ui_cancel")
	while _memory.is_thinking():
		await process_frame
	await _frames(2)
	_check("then it fills in by itself", _sentences().size() > 0 and _sentences() == _memory.findings.slice(0, 5).map(_say))


func _check_marks() -> void:
	var first: RefCounted = _memory.findings[0]
	var second: RefCounted = _memory.findings[1]
	await _set_language("de")
	var row: Control = _at("UI/BarrelPanel/Rows").get_child(0)
	await _press(&"ui_up")
	_check("up from Back goes to the marks", _at("UI/BarrelPanel/Rows").is_ancestor_of(root.gui_get_focus_owner()))
	row.get_node(^"Marks/NotMe").grab_focus()
	await _press(&"ui_accept")
	_memory.mark(second.id, true)
	_memory.mark(&"nothing_like_that", true)
	await _set_language("en")
	_check("the row shows it", row.get_node(^"Marks/NotMe").button_pressed and not row.get_node(^"Marks/Me").button_pressed)
	var saved: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MARKS))
	print("     %s" % [saved.values()[0]])
	_check("both are in the file", saved.keys() == [String(first.id), String(second.id)])
	var mark: Dictionary = saved.values()[0]
	_check("with all it takes to understand it, in English", mark.id == String(first.id) and mark.kind == String(first.kind)
		and is_equal_approx(mark.share, first.share) and mark.climb == 3.0 and mark.is_me == false
		and mark.sentence == _say(first) and mark.proof == _prove(first))
	_reload()
	_check("they are there after a reload", _memory.marks.size() == 2 and _memory.marks[String(first.id)].is_me == false
		and _memory.marks[String(second.id)].is_me == true)
	_check("no climb got lost or added", _memory.climbs.size() == 3 and _files().size() == 4)  # marks.json is the fourth
	_memory.marks = {}  # as if the file had been held by another program while loading
	_memory.mark(second.id, true)
	_reload()
	_check("marks that weren't loaded aren't lost", _memory.marks.size() == 2)
	_check_new_rules(first)
	_check_broken_marks()
	_fresh()
	_check("start over deletes marks and knowledge", _memory.marks.is_empty() and _memory.findings.is_empty() and _all_files().is_empty())


## The same finding with another sentence (new rules, or more fights) is not marked yet, and the
## old mark is kept beside the new one.
func _check_new_rules(first: RefCounted) -> void:
	var knowledge: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(NOTES + "/knowledge.json"))
	knowledge["rules"] = "old"
	_write(NOTES + "/knowledge.json", JSON.stringify(knowledge).to_utf8_buffer())
	_reload()
	_check("marks survive new rules", _memory.marks.size() == 2 and not _memory.findings.is_empty())
	var old := _say(first)
	var changed: RefCounted = first.get_script().from_data(_through_json(first.to_data()))
	changed.share = 0.31
	_know([changed])
	_panel().open()
	var marks: Node = _at("UI/BarrelPanel/Rows").get_child(0).get_node(^"Marks")
	_check("another sentence isn't marked yet", not marks.get_node(^"Me").button_pressed and not marks.get_node(^"NotMe").button_pressed)
	_memory.mark(changed.id, true)
	_memory.mark(changed.id, false)
	_memory.mark(changed.id, true)
	_reload()
	var mark: Dictionary = _memory.marks[String(first.id)]
	_check("the old mark stays beside the new one", mark.is_me == true and mark.sentence == _say(changed)
		and mark.earlier.size() == 1 and mark.earlier[0].is_me == false and mark.earlier[0].sentence == old)


func _check_broken_marks() -> void:
	_write(MARKS, "{\"a\": {\"is_me\"".to_utf8_buffer())
	_reload()
	_check("a broken marks file: no marks, the climbs are fine", _memory.marks.is_empty() and _memory.climbs.size() == 3)
	_memory.mark(_memory.findings[0].id, true)
	_reload()
	var good: Dictionary = _memory.marks.values()[0].duplicate()
	var bad := {"no_words": {"is_me": true, "climb": 3}, "a_number": 5}
	for wrong: Array in [["sentence", 7], ["is_me", "yes"], ["climb", "three"], ["climb", null]]:
		var entry := good.duplicate()
		entry[wrong[0]] = wrong[1]
		bad["%s %s" % wrong] = entry
	_write(MARKS, JSON.stringify(bad.merged({"good": good})).to_utf8_buffer())
	_reload()
	_check("marks with wrong types are left out: %s" % [_memory.marks.keys()], _memory.marks.keys() == ["good"])
	good["earlier"] = "nothing"
	_write(MARKS, JSON.stringify({String(_memory.findings[0].id): good}).to_utf8_buffer())
	_reload()
	_memory.mark(_memory.findings[0].id, false)
	_reload()
	_check("marking works again, the broken file is kept", _memory.marks.size() == 1 and FileAccess.file_exists(MARKS + ".broken"))


func _check_details() -> void:
	_fill(3)
	_memory.begin_climb()
	_fight(3)
	var tracker: Node = load("res://scripts/tower/habit_tracker.gd").new()
	for kind: StringName in [&"forced", &"forced", &"false_alarm"]:
		tracker.discard(kind)
	tracker.free()
	_memory.add_discarded(&"something_new")
	_fight(3)
	_memory.end_climb()
	_settle()
	_reload()
	_check("thrown-away moments are kept per climb", _memory.climbs[-1].get("discarded") == {"forced": 2.0, "false_alarm": 1.0, "something_new": 1.0})
	_panel().open()
	var button: Button = _at("UI/BarrelPanel/Details")
	button.grab_focus()
	await _press(&"ui_accept")
	var text := _details_text()
	print(text.indent("     | "))
	_check("Details: its own view, Back has the focus", _at("UI/BarrelPanel/DetailsText").visible and not _at("UI/BarrelPanel/Rows").visible and _focus() == "Back")
	_check("every habit with its numbers", _memory.last_judged.all(func(f: RefCounted) -> bool:
		return f.kind != &"habit" or "%s: share %.2f, chance %.2f, error %.2f" % [f.id, f.share, f.chance, f.error] in text))
	_check("chance and error are real", _memory.last_judged.any(func(f: RefCounted) -> bool:
		return f.kind == &"habit" and f.chance > 0.1 and f.error > 0.0 and f.error < 0.5))
	var rejected: Array = _memory.last_judged.filter(func(f: RefCounted) -> bool: return f.kind == &"pattern" and not f.proven)
	rejected.sort_custom(load("res://scripts/tower/habit_judge.gd").is_stronger)
	var places: Array = rejected.slice(0, 10).map(func(f: RefCounted) -> int: return text.find("- %s:" % f.id))
	_check("rejected patterns: strongest first", places[0] > 0 and range(1, 10).all(func(i: int) -> bool: return places[i] > places[i - 1]))
	_check("the 10 strongest of %d rejected patterns with reasons" % rejected.size(), rejected.size() > 10
		and rejected.slice(0, 10).all(func(f: RefCounted) -> bool: return f.id in text and f.reason in text) and not rejected[10].id + ":" in text)
	_check("the thrown-away moments", "forced 2, false_alarm 1, something_new 1" in text)
	await _check_scrolling()
	await _key(KEY_ESCAPE)
	_check("Esc goes back to the report", _panel().visible and _at("UI/BarrelPanel/Rows").visible and _focus() == "Details")
	await _key(KEY_ESCAPE)
	_check("and then closes it", not _panel().visible)


func _check_scrolling() -> void:
	var scroll: ScrollContainer = _at("UI/BarrelPanel/DetailsText")
	var down := func(on: bool) -> void: _send_key(KEY_DOWN, on)
	var stick := func(on: bool) -> void: _send_axis(JOY_AXIS_RIGHT_Y, float(on))
	var cross := func(on: bool) -> void: _send_button(JOY_BUTTON_DPAD_DOWN, on)
	for way: Array in [["arrow key", down], ["right stick", stick], ["d-pad", cross]]:
		scroll.scroll_vertical = 0
		way[1].call(true)
		await _frames(30)
		way[1].call(false)
		await _frames(2)
		_check("it scrolls with the %s, focus stays" % way[0], scroll.scroll_vertical > 5 and _focus() == "Back")
	scroll.scroll_vertical = 100000
	await _frames(2)
	var room := scroll.get_global_rect().end.y - _details_label().get_global_rect().end.y
	_check("room below the last line (%d px)" % room, room >= 6.0)
	scroll.scroll_vertical = 0
	await _key(KEY_PAGEDOWN)
	_check("Page Down goes a page on", scroll.scroll_vertical > 100)
	scroll.scroll_vertical = 0
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.position = scroll.get_global_rect().get_center()
	wheel.global_position = wheel.position
	wheel.pressed = true
	root.push_input(wheel, true)
	await _frames(2)
	_check("and with the mouse wheel", scroll.scroll_vertical > 5)
	await _press(&"ui_up")


## The five sentences that need the most room.
func _check_fits() -> void:
	for language: String in ["en", "de"]:
		await _set_language(language)
		_know(_findings.seven())
		_panel().open()
		await _frames(3)
		_know(_findings.longest(_room_for))
		_panel().open()
		await _frames(3)
		print("     %s" % "\n     ".join(_sentences()))
		var rows: Control = _at("UI/BarrelPanel/Rows")
		var fits: bool = _sentences().size() == 5 and rows.get_global_rect().end.y <= _at("UI/BarrelPanel/Back").global_position.y
		for row: Control in rows.get_children():
			for label: Label in [row.get_node(^"Texts/Sentence"), row.get_node(^"Texts/Proof")]:
				fits = fits and label.get_visible_line_count() == label.get_line_count() and rows.get_global_rect().encloses(label.get_global_rect())
		_check("%s: the five longest sentences fit" % language, fits)
		var title: Label = _at("UI/BarrelPanel/Title")
		_check("%s: so does the title" % language, title.get_minimum_size().x <= title.size.x)
		_panel().close()
	await _set_language("en")


## In a row as wide as they are: the height first, then the length.
func _room_for(finding: RefCounted) -> float:
	var label: Label = _at("UI/BarrelPanel/Rows").get_child(0).get_node(^"Texts/Sentence")
	var font := label.get_theme_font(&"font")
	var height: float = 0.0
	for text: String in [_say(finding), _prove(finding)]:
		height += font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, label.size.x, label.get_theme_font_size(&"font_size")).y
	return height * 1000.0 + _say(finding).length()


func _check_release() -> void:
	_know(_findings.seven())
	_panel().remove_debug()
	_panel().open()
	await _frames(2)
	_check("a release build has no Details and no marks", _sentences().size() == 5 and _panel().get_node_or_null(^"Details") == null
		and _panel().get_node_or_null(^"DetailsText") == null and _panel().find_children("Marks").is_empty())
	await _set_language("de")
	await _key(KEY_ESCAPE)
	_check("and still opens, changes language and closes", not _panel().visible)


func _open_workshop() -> void:
	change_scene_to_file(WORKSHOP)
	await _frames(10)


func _stand_at_barrel() -> void:
	_at("Player").global_position = _barrel().global_position + Vector2(0, 66)
	await _settle_player()


func _walk() -> void:
	Input.action_press(&"move_right")
	await _physics(20)
	Input.action_release(&"move_right")


## Closed climbs as if they had been played.
func _fill(climbs: int) -> void:
	var made: RefCounted = MADE.new(3)
	made.climbs = climbs
	made.questions = MADE.ANSWERS.keys()
	made.hidden = {question = &"danger", answer = &"watch", when = {&"health": &"low"}, inside = 0.9, outside = 0.3}
	_memory.climbs.assign(made.make()[0])
	for climb: Dictionary in _memory.climbs:
		_memory._save(climb)


func _know(known: Array) -> void:
	_memory.findings.assign(known)


func _say(finding: RefCounted) -> String:
	return load("res://scripts/tower/tower_words.gd").sentence(finding)


func _prove(finding: RefCounted) -> String:
	return load("res://scripts/tower/tower_words.gd").proof(finding)


func _at(path: String) -> Node:
	return current_scene.get_node_or_null(path)


func _barrel() -> Node2D:
	return _at("Props/Barrel")


func _panel() -> Control:
	return _at("UI/BarrelPanel")


func _status() -> String:
	var label: Label = _at("UI/BarrelPanel/Status")
	return label.text if label.is_visible_in_tree() else ""


func _details_text() -> String:
	return _details_label().text


func _details_label() -> Label:
	return _at("UI/BarrelPanel/DetailsText").find_child("Text")


func _sentences() -> Array:
	return _texts("Sentence")


func _texts(label: String) -> Array:
	return _at("UI/BarrelPanel/Rows").get_children().filter(func(row: Control) -> bool: return row.is_visible_in_tree()).map(
		func(row: Control) -> String: return row.get_node("Texts/" + label).text)


func _focus() -> String:
	var owner := root.gui_get_focus_owner()
	return String(owner.name) if owner else ""


func _set_language(language: String) -> void:
	TranslationServer.set_locale(language)
	await _frames(2)


func _press(action: StringName) -> void:
	for down: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = down
		Input.parse_input_event(event)
		await _frames(2)


func _key(code: Key) -> void:
	for down: bool in [true, false]:
		_send_key(code, down)
		await _frames(2)


func _pad(button: JoyButton) -> void:
	for down: bool in [true, false]:
		_send_button(button, down)
		await _frames(2)


func _send_key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	Input.parse_input_event(event)


func _send_button(button: JoyButton, down: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = down
	Input.parse_input_event(event)


func _send_axis(axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)


## A stopped player leaves the physics and is only found by the stations again a step later.
func _settle_player() -> void:
	await _frames(3)
	await _physics(5)
	await _frames(3)


func _physics(count: int) -> void:
	for i in count:
		await physics_frame


func _frames(count: int) -> void:
	for i in count:
		await process_frame
