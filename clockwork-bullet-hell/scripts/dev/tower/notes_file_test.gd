extends "res://scripts/dev/tower/notes_test_base.gd"
## Dev test (not part of the game): the tower's note files when something goes wrong with them.
##   godot --headless --path . -s res://scripts/dev/tower/notes_file_test.gd
## It damages files on purpose, so warnings are normal. Exit code 1 when a check fails.


func _run() -> void:
	_check_damage()
	_check_unknown()
	_check_numbers()
	_check_held()
	_check_failed_save()
	_check_failed_close()
	_check_failed_drop()


func _check_damage() -> void:
	var zeros := PackedByteArray()
	zeros.resize(300)
	var damages := {"cut in half": null, "empty": PackedByteArray(), "full of zeros": zeros,
		"a list": "[1, 2]".to_utf8_buffer(), "without notes": "{\"number\": 2}".to_utf8_buffer(),
		"notes are a number": "{\"notes\": 5}".to_utf8_buffer(),
		"notes are rubbish": "{\"closed\": 3, \"notes\": [1, null, [], {}, {\"question\": 4}]}".to_utf8_buffer()}
	for what: String in damages:
		_fresh()
		for i in 3:
			_play([2, 2, 2])
		var path := NOTES + "/climb_2.json"
		var bytes := FileAccess.get_file_as_bytes(path)
		_write(path, bytes.slice(0, bytes.size() / 2) if damages[what] == null else damages[what])
		_reload()
		_check("climb 2 %s: only that one is gone" % what, _numbers() == [1, 3] and _memory.climbs[0].notes.size() == 6
			and _unlocks.is_tower_save() and not _unlocks.save_unreadable and _memory.is_recording())
	_write(NOTES + "/climb_3.json", "{".to_utf8_buffer())
	_write(NOTES + "/climb_x.json", "{}".to_utf8_buffer())
	_write(NOTES + "/knowledge.json", "{}".to_utf8_buffer())
	_reload()
	_play([1])
	_check("a new climb doesn't write over a broken one", _numbers() == [1, 4])
	DirAccess.rename_absolute(NOTES + "/climb_4.json", NOTES + "/climb_4.json.new")
	_write(NOTES + "/climb_4.json.tmp", "{\"notes\": [".to_utf8_buffer())
	_reload()
	_check("stopped while saving: the finished file is read", _numbers() == [1, 4])


func _check_unknown() -> void:
	_fresh()
	_play([1])
	var data := {"number": 1, "closed": true, "fights": 1, "mood": "calm", "notes": [
		{"question": "danger", "answer": "swim", "possible": ["swim", "walk", 3], "fight": 0, "weather": "rain",
			"situation": {"health": "low", "moon": "full", "odd": [1]}},
		{"question": "danger"}, {"answer": "walk"}, {"question": "", "answer": "walk"}, {"question": "song", "answer": "la"}]}
	_write(NOTES + "/climb_1.json", JSON.stringify(data).to_utf8_buffer())
	_reload()
	_check("notes without question or answer are skipped", _memory.climbs.size() == 1 and _memory.climbs[0].notes.size() == 2)
	var note: RefCounted = _memory.climbs[0].notes[0]
	_check("unknown answer and piece are kept", note.answer == &"swim" and note.possible == [&"swim", &"walk"]
		and note.situation == {&"health": &"low", &"moon": &"full"})
	_check("a note without chances, from an older file: both the same", note.chances.is_empty()
		and is_equal_approx(note.chance_of([&"walk"] as Array[StringName]), 0.5))
	var chances := {"far": 0.7, "middle": 0.2, "close": 0.1}
	var file := {"question": "distance", "answer": "far", "possible": ["close", "middle", "far"], "chances": chances}
	var script: GDScript = load("res://scripts/tower/moment_note.gd")
	var far: RefCounted = script.from_data(JSON.parse_string(JSON.stringify(script.from_data(file).to_data())))
	_check("chances are saved and read", is_equal_approx(far.chance_of([&"far"] as Array[StringName]), 0.7)
		and is_equal_approx(far.chance_of([&"far", &"close"] as Array[StringName]), 0.8) and far.unknown.is_empty())
	for wrong: Variant in [{"far": 0.7}, {"far": 0.7, "middle": 0.2, "close": "0.1"}, {"far": 7, "middle": 2, "close": 1},
			{"far": 0.1, "middle": 0.1, "close": 0.1}, {"far": -1.0, "middle": 1.0, "close": 1.0}, [0.7], "far"]:
		file["chances"] = wrong
		var note_read: RefCounted = script.from_data(file)
		_check("chances %s: read without them" % str(wrong), note_read != null and note_read.chances.is_empty())
	_check("an unknown key is kept as text", note.to_data().get("weather") == "rain" and _memory.climbs[0].get("mood") == "calm")


func _check_failed_save() -> void:
	_fresh()
	_memory.begin_climb()
	_fight(1)
	DirAccess.make_dir_absolute(NOTES + "/climb_1.json.tmp")
	var before := FileAccess.get_file_as_bytes(NOTES + "/climb_1.json")
	_fight(1)
	_check("a save that fails leaves the old file", FileAccess.get_file_as_bytes(NOTES + "/climb_1.json") == before)
	DirAccess.remove_absolute(NOTES + "/climb_1.json.tmp")
	_fight(1)
	_reload()
	_check("the next one has everything", _memory.climbs[0].fights == 3 and _memory.climbs[0].notes.size() == 3)


## Only files the game could have named itself are climbs.
func _check_numbers() -> void:
	_fresh()
	_play([1])
	var bytes := FileAccess.get_file_as_bytes(NOTES + "/climb_1.json")
	for file: String in ["climb_9223372036854775807", "climb_1234567890", "climb_-3", "climb_+4", "climb_0", "climb_07", "8"]:
		_write(NOTES + "/%s.json" % file, bytes)
	_reload()
	_check("files with odd numbers are no climbs", _numbers() == [1])
	_play([1])
	_play([2])
	_reload()
	_check("and new climbs don't overwrite each other", _numbers() == [1, 2, 3] and _memory.climbs[2].notes.size() == 2)


## Stopped while saving, and another program holds the finished copy.
func _check_held() -> void:
	_fresh()
	_play([1, 1])
	var path := NOTES + "/climb_1.json"
	DirAccess.rename_absolute(path, path + ".new")
	var held := FileAccess.open(path + ".new", FileAccess.READ)  # Windows can't rename an open file
	_reload()
	_check("finished copy in use elsewhere: it is read where it is", not FileAccess.file_exists(path)
		and _numbers() == [1] and _memory.climbs[0].notes.size() == 2)
	held = null
	_reload()
	_check("and put in its place later", FileAccess.file_exists(path) and _numbers() == [1])


## The last fight must not get lost when the climb can't be saved as it closes.
func _check_failed_close() -> void:
	_close_blocked()
	_memory.begin_climb()
	_check_closed("the next climb tries again")
	_close_blocked()
	DirAccess.make_dir_absolute(NOTES + "/climb_1.json.tmp")
	_memory.begin_climb()  # still blocked
	DirAccess.remove_absolute(NOTES + "/climb_1.json.tmp")
	_fight(1)
	_check_closed("so does the next save")
	_close_blocked()
	_unlocks.use_normal_save()
	_check_closed("so does the way to the menu")
	_close_blocked()
	_check("start over works", _unlocks.start_tower_save())
	_check("start over: the old climb doesn't come back", _files().is_empty() and _memory.climbs.is_empty())
	_play([1])
	_check("nor with the next save", _files().size() == 1 and _memory.climbs.size() == 1)


## One climb of 2 fights whose last save fails. After that the file can be written again.
func _close_blocked() -> void:
	_fresh()
	_memory.begin_climb()
	_fight(1)
	_memory.add_note(_note())
	DirAccess.make_dir_absolute(NOTES + "/climb_1.json.tmp")
	_memory.end_climb()
	DirAccess.remove_absolute(NOTES + "/climb_1.json.tmp")


func _check_closed(what: String) -> void:
	_reload()
	var climb: Dictionary = _memory.climbs[0]
	_check(what, climb.number == 1 and climb.closed and climb.fights == 2 and climb.notes.size() == 2)


## A climb that is too old but whose file can't be deleted.
func _check_failed_drop() -> void:
	_fresh()
	for i in 8:
		_play([1, 1, 1])
	FileAccess.set_read_only_attribute(NOTES + "/climb_1.json", true)
	_play([1, 1, 1])
	_check("too old, but the file stays", _numbers() == range(2, 10) and _files().size() == 9)
	_reload()
	_check("after loading it is still forgotten", _numbers() == range(2, 10))
	FileAccess.set_read_only_attribute(NOTES + "/climb_1.json", false)
	_reload()
	_check("and deleted once that works", _numbers() == range(2, 10) and _files().size() == 8)
