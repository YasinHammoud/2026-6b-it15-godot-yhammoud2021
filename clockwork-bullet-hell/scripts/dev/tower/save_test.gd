extends SceneTree
## Dev test (not part of the game): the second save file of The Tower Remembers.
##   godot --headless --path . -s res://scripts/dev/tower/save_test.gd
## Writes its own user://save.cfg, so it refuses to run in the real user folder: point the
## APPDATA environment variable at a scratch folder first. Exit code 1 when a check fails.

const SAVE := "user://save.cfg"
const TOWER := "user://tower_save.cfg"
const NOTES := "user://tower_notes"
const MENU := "res://ui/menu/main_menu.tscn"
const KILL := "bosses/master_mechanism"
const STATS := {"runs": 21, "wins": 3, "best_score": 9000, "bosses_beaten": 14, "abilities_used": 321, "fastest_room": 4.5}

var _failed: bool = false
var _unlocks: Node


func _process(_delta: float) -> bool:
	if OS.get_environment("APPDATA").to_lower().ends_with("appdata\\roaming"):
		print("FAIL this is the real user folder: set APPDATA to a scratch folder")
		quit(1)
		return true
	_unlocks = root.get_node(^"Unlocks")
	_check_old_save()
	var normal := _collection()
	var bytes := FileAccess.get_file_as_bytes(SAVE)
	if not _unlocks.has_method(&"start_tower_save"):
		_check("Unlocks has start_tower_save()", false)
	else:
		_check_copy(normal, bytes)
		_check_switching(bytes)
		_check_start_over(normal)
		_check_refusals(bytes)
		_check_unlocked()
		_check_unreadable()
		_check_failed_start_over()
	print("FAILED" if _failed else "ALL PASSED")
	quit(1 if _failed else 0)
	return true


func _check_old_save() -> void:
	_write_save(true)
	DirAccess.remove_absolute(TOWER)
	_reload()
	_check("old save: watches", str(_unlocks._unlocked) == str([&"tempo_regulator", &"orrery"]))
	_check("old save: feats, folios, parts", str(_unlocks._feats) == str([&"gearheart"])
		and str(_unlocks._folios) == str([&"floodgate"])
		and str(_unlocks._parts) == str([&"bowstring", &"peg_drum"]))
	_check("old save: picks, cogs, story", _unlocks.selected_id == &"orrery" and _unlocks.banked == 123
		and _unlocks.selected_gun_path == "res://data/guns/crossbow.tres" and _unlocks.has_seen(&"ending"))
	_check("old save: stats and codex", _unlocks.stats == STATS and str(_unlocks.codex._seen) == str({KILL: 2, "enemies/ballista": 40}))
	var before := FileAccess.get_file_as_bytes(SAVE)
	_unlocks.save()
	_check("saving it again writes the same file", FileAccess.get_file_as_bytes(SAVE) == before)


func _check_copy(normal: String, bytes: PackedByteArray) -> void:
	var switched: Array[bool] = []
	_unlocks.save_switched.connect(func() -> void: switched.append(true))
	_check("start_tower_save() works", _unlocks.start_tower_save())
	_check("it is the tower save now, told once", _unlocks.is_tower_save() and _unlocks.save_path == TOWER and switched.size() == 1)
	_check("everything owned came along", _collection() == normal)
	_check("no cogs", _unlocks.banked == 0)
	_check("every stat is 0", _unlocks.stats.values().all(func(v: Variant) -> bool: return v == 0))
	_check("the same stats as in the normal save", _unlocks.stats.keys() == STATS.keys())
	_unlocks.unlock(_watch(&"gearheart"))
	_unlocks.begin_run()
	_unlocks.end_run(true, 500, 40)
	_unlocks.mark_seen(&"x")
	_check("playing it leaves save.cfg alone", FileAccess.get_file_as_bytes(SAVE) == bytes)


func _check_switching(bytes: PackedByteArray) -> void:
	_unlocks.use_normal_save()
	_check("normal save: 123 cogs, no new watch", not _unlocks.is_tower_save() and _unlocks.banked == 123
		and not _unlocks.is_unlocked(_watch(&"gearheart")) and not _unlocks.has_seen(&"x"))
	_unlocks.use_tower_save()
	_check("tower save: 40 cogs and the new watch", _unlocks.is_tower_save() and _unlocks.banked == 40
		and _unlocks.is_unlocked(_watch(&"gearheart")) and _unlocks.stats.wins == 1)
	var menu: Node = (load(MENU) as PackedScene).instantiate()
	root.add_child(menu)
	_check("the main menu shows the normal save", not _unlocks.is_tower_save() and _unlocks.banked == 123)
	menu.free()
	_check("switching wrote nothing to save.cfg", FileAccess.get_file_as_bytes(SAVE) == bytes)


func _check_start_over(normal: String) -> void:
	DirAccess.make_dir_recursive_absolute(NOTES)
	FileAccess.open(NOTES + "/climb_1.cfg", FileAccess.WRITE).store_string("old notes")
	_unlocks.use_tower_save()  # also has to work while the old one is in use
	_check("start over works", _unlocks.start_tower_save() and _unlocks.is_tower_save())
	_check("start over: a fresh copy", _collection() == normal and _unlocks.banked == 0 and _unlocks.stats.wins == 0)
	_check("start over: the notes are gone", not FileAccess.file_exists(NOTES + "/climb_1.cfg"))


func _check_refusals(bytes: PackedByteArray) -> void:
	_unlocks.use_normal_save()
	var tower := FileAccess.get_file_as_bytes(TOWER)
	_unlocks.dev_unlock_all(true)
	_check("refused while everything is unlocked", not _unlocks.start_tower_save() and not _unlocks.is_tower_save())
	_check("refused: nothing written", FileAccess.get_file_as_bytes(TOWER) == tower and FileAccess.get_file_as_bytes(SAVE) == bytes)
	_unlocks.dev_unlock_all(false)
	DirAccess.remove_absolute(SAVE)
	_check("no normal save: refused, the tower save stays", not _unlocks.start_tower_save()
		and not _unlocks.is_tower_save() and FileAccess.get_file_as_bytes(TOWER) == tower)


func _check_unlocked() -> void:
	var tower_save: GDScript = load("res://scripts/unlocks/tower_save.gd")
	_write_save(true)
	_check("beaten once: unlocked", tower_save.is_unlocked())
	_write_save(false)
	_check("3 wins without a Master Mechanism kill: locked", not tower_save.is_unlocked())
	_check("exists() before and after remove()", tower_save.exists())
	tower_save.remove()
	_check("removed", not tower_save.exists() and not FileAccess.file_exists(TOWER))


## A save that is there but can't be read must survive the game.
func _check_unreadable() -> void:
	var zeros := PackedByteArray()
	zeros.resize(400)
	for damage: Array in [["damaged", "[unlocks]\nwatches=Packed(".to_utf8_buffer()], ["full of zeros", zeros], ["missing", null]]:
		_write_save(true)
		_reload()
		var normal := _collection()
		var good := FileAccess.get_file_as_bytes(SAVE)
		_unlocks.start_tower_save()
		_damage(SAVE, damage[1])
		_unlocks.use_normal_save()
		_play_on()
		_check("%s save.cfg: not touched after switching to it" % damage[0], _is_still(SAVE, damage[1]))
		_unlocks.use_normal_save()
		_play_on()
		_check("%s save.cfg: not touched after a second try" % damage[0], _is_still(SAVE, damage[1]))
		_damage(SAVE, good)
		_unlocks.use_normal_save()
		_check("%s save.cfg: readable again, everything is back" % damage[0], _collection() == normal
			and _unlocks.banked == 123 and _unlocks.stats == STATS)
		_play_on()
		_check("%s save.cfg: saving works again" % damage[0], FileAccess.get_file_as_bytes(SAVE) != good)
		_damage(TOWER, damage[1])
		_unlocks.use_tower_save()
		_play_on()
		_check("%s tower save: not touched" % damage[0], _is_still(TOWER, damage[1]))
		_unlocks.use_normal_save()
		if damage[1] != null:  # as at the start of the game
			_unlocks.set(&"_had_normal_save", false)
			_damage(SAVE, damage[1])
			_reload()
			_play_on()
			_check("%s save.cfg at startup: not touched" % damage[0], _is_still(SAVE, damage[1]))
	_unlocks.set(&"_had_normal_save", false)
	DirAccess.remove_absolute(SAVE)
	_reload()
	_play_on()
	_check("no save.cfg at startup: a new game, saved", FileAccess.file_exists(SAVE) and _unlocks.stats.wins == 1)


## The old save and its notes stay when the new copy can't be written or put in place.
func _check_failed_start_over() -> void:
	_write_save(true)
	_reload()
	_check("start over once more", _unlocks.start_tower_save())
	_play_on()
	DirAccess.make_dir_recursive_absolute(NOTES)
	FileAccess.open(NOTES + "/climb_1.cfg", FileAccess.WRITE).store_string("notes")
	var tower := FileAccess.get_file_as_bytes(TOWER)
	FileAccess.set_read_only_attribute(TOWER, true)
	_check_kept("read-only tower save", tower)
	FileAccess.set_read_only_attribute(TOWER, false)
	DirAccess.make_dir_absolute(TOWER + ".tmp")
	_check_kept("no room for the new copy", tower)
	DirAccess.remove_absolute(TOWER + ".tmp")
	_check("start over works again", _unlocks.start_tower_save() and not FileAccess.file_exists(NOTES + "/climb_1.cfg")
		and FileAccess.get_file_as_bytes(TOWER) != tower)


func _check_kept(why: String, tower: PackedByteArray) -> void:
	_check("%s: start over says no" % why, not _unlocks.start_tower_save())
	_check("%s: save and notes stay" % why, FileAccess.get_file_as_bytes(TOWER) == tower
		and FileAccess.file_exists(NOTES + "/climb_1.cfg") and not FileAccess.file_exists(TOWER + ".tmp"))


func _play_on() -> void:
	_unlocks.mark_seen(&"y")
	_unlocks.end_run(true, 700, 60)


## Puts `bytes` in the file's place; null deletes it.
func _damage(path: String, bytes: Variant) -> void:
	if bytes == null:
		DirAccess.remove_absolute(path)
	else:
		FileAccess.open(path, FileAccess.WRITE).store_buffer(bytes)


func _is_still(path: String, bytes: Variant) -> bool:
	if bytes == null:
		return not FileAccess.file_exists(path)
	return FileAccess.get_file_as_bytes(path) == bytes


## A save as the game wrote it before there was a second one, with every field filled.
func _write_save(beaten: bool) -> void:
	var cfg := ConfigFile.new()
	var values := {"watches": PackedStringArray(["tempo_regulator", "orrery"]), "feats": PackedStringArray(["gearheart"]),
		"folios": PackedStringArray(["floodgate"]), "parts": PackedStringArray(["bowstring", "peg_drum"]),
		"selected": "orrery", "gun": "res://data/guns/crossbow.tres", "banked_cogs": 123,
		"story_seen": PackedStringArray(["flashback", "intro", "ending", "hint_wound"])}
	for key: String in values:
		cfg.set_value("unlocks", key, values[key])
	cfg.set_value("codex", KILL, 2 if beaten else 0)
	cfg.set_value("codex", "enemies/ballista", 40)
	for key: String in STATS:
		cfg.set_value("stats", key, STATS[key])
	cfg.save(SAVE)


func _reload() -> void:
	_unlocks._forget()
	_unlocks._load()


## Everything that is copied, as text.
func _collection() -> String:
	return str([_unlocks._unlocked, _unlocks._feats, _unlocks._folios, _unlocks._parts, _unlocks._seen,
		_unlocks.selected_id, _unlocks.selected_gun_path, _unlocks.codex._seen])


func _watch(id: StringName) -> Resource:
	return _unlocks.LIST.unlocks.filter(func(u: Resource) -> bool: return u.id == id)[0]


func _check(what: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", what])
	_failed = _failed or not ok
