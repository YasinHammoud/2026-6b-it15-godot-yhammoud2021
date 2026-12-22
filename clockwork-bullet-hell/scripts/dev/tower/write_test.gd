extends SceneTree
## Dev test (not part of the game): a crash or a locked file while saving costs nothing.
##   godot --headless --path . -s res://scripts/dev/tower/write_test.gd
## Also prints how long a save takes. `-- --saves 40` makes the stress test longer. Writes its own user://save.cfg: point APPDATA at a
## scratch folder first. Exit code 1 when a check fails.

const SAVE := "user://save.cfg"
const TOWER := "user://tower_save.cfg"
const NOTES := "user://tower_notes"
const HALF := "[unlocks]\n\nbanked_cogs=999\nwatches=PackedStr"
## A save has to fit into one frame of a 60 Hz screen.
const MAX_SAVE_MS := 16.0

var _failed: bool = false
var _unlocks: Node
## Tells the thread that holds files to stop.
var _stop: bool = false


func _process(_delta: float) -> bool:
	if OS.get_environment("APPDATA").to_lower().ends_with("appdata\\roaming"):
		print("FAIL this is the real user folder: set APPDATA to a scratch folder")
		quit(1)
		return true
	_unlocks = root.get_node(^"Unlocks")
	for path: String in [SAVE, TOWER]:
		for ending: String in ["", ".tmp", ".new"]:
			DirAccess.remove_absolute(path + ending)
	_check_crash()
	_check_failed_write()
	_check_notes()
	_check_only_finished()
	_check_only_finished_text()
	_check_held_start_over()
	_check_unread_start()
	_check_stress()
	_check_time()
	print("FAILED" if _failed else "ALL PASSED")
	quit(1 if _failed else 0)
	return true


func _check_crash() -> void:
	_save_cogs(5)
	_write(SAVE + ".tmp", HALF)
	_start()
	_check("half-written copy next to the save: the save is loaded", _unlocks.banked == 5 and not _unlocks.save_unreadable)
	_save_cogs(6)
	_check("the next save cleans up", _cogs_on_disk() == 6 and _leftovers(SAVE).is_empty())
	DirAccess.rename_absolute(SAVE, SAVE + ".new")
	_start()
	_check("stopped between old and new: the new one is loaded", _unlocks.banked == 6 and FileAccess.file_exists(SAVE))
	DirAccess.remove_absolute(SAVE)
	_write(SAVE + ".tmp", "[unlocks]\n\nbanked_cogs=999\n")
	_start()
	_check("first save never finished: a new game", _unlocks.banked == 0 and not _unlocks.save_unreadable)
	_save_cogs(7)
	_check("which can be saved", _cogs_on_disk() == 7)


func _check_failed_write() -> void:
	var before := FileAccess.get_file_as_bytes(SAVE)
	DirAccess.make_dir_absolute(SAVE + ".tmp")
	_save_cogs(8)
	_check("no room for a copy: the old file stays", FileAccess.get_file_as_bytes(SAVE) == before)
	DirAccess.remove_absolute(SAVE + ".tmp")
	var held := FileAccess.open(SAVE, FileAccess.READ)  # Windows can't replace an open file
	_save_cogs(9)
	_check("save.cfg in use elsewhere: the old file stays", held.get_buffer(held.get_length()) == before and _leftovers(SAVE).is_empty())
	held = null
	_save_cogs(10)
	_check("the next save works", _cogs_on_disk() == 10)


## A new tower save must not get the notes of the old one.
func _check_notes() -> void:
	_check("tower save started", _unlocks.start_tower_save())
	_save_cogs(44)
	var tower := FileAccess.get_file_as_bytes(TOWER)
	DirAccess.make_dir_recursive_absolute(NOTES)
	for i in 3:
		_write(NOTES + "/climb_%d.json" % i, "note %d" % i)
	FileAccess.set_read_only_attribute(NOTES + "/climb_1.json", true)
	_check_start_fails("read-only note", tower)
	FileAccess.set_read_only_attribute(NOTES + "/climb_1.json", false)
	var held := FileAccess.open(NOTES + "/climb_2.json", FileAccess.READ)
	_check_start_fails("note in use elsewhere", tower)
	held = null
	FileAccess.set_read_only_attribute(TOWER, true)
	_check_start_fails("save can't be replaced", tower)
	FileAccess.set_read_only_attribute(TOWER, false)
	_check("nothing in the way: a new save", _unlocks.start_tower_save() and _unlocks.banked == 0)
	_check("without any notes", _notes().is_empty() and DirAccess.get_directories_at("user://").find("tower_notes_old") < 0)
	DirAccess.rename_absolute(TOWER, TOWER + ".new")
	var tower_save: GDScript = load("res://scripts/unlocks/tower_save.gd")
	_check("stopped between old and new: the tower save is there", tower_save.exists())
	tower_save.remove()
	_check("a removed save stays gone", not tower_save.exists() and _leftovers(TOWER).is_empty())
	_unlocks.use_normal_save()


func _check_start_fails(why: String, tower: PackedByteArray) -> void:
	_check("%s: no new save" % why, not _unlocks.start_tower_save())
	_check("%s: the old one and all its notes stay" % why, FileAccess.get_file_as_bytes(TOWER) == tower
		and _notes() == PackedStringArray(["note 0", "note 1", "note 2"]))


## A save stopped halfway left only the finished copy: the next save must not lose it.
func _check_only_finished() -> void:
	for ending: String in [".tmp", ".new"]:
		_save_cogs(50)
		_write(SAVE + ".tmp", HALF)
		DirAccess.rename_absolute(SAVE, SAVE + ".new")
		var held := FileAccess.open(SAVE + ending, FileAccess.READ)
		_save_cogs(51)
		_check("only .new there, %s in use: a good copy is left" % ending, _cogs_left() == 50)
		_start()
		_check("only .new there, %s in use: it is loaded" % ending, _unlocks.banked == 50 and not _unlocks.save_unreadable)
		held = null
		_save_cogs(52)
		_check("only .new there, %s free again: saved" % ending, _cogs_on_disk() == 52 and _leftovers(SAVE).is_empty())


## The same for the climb files, which are written as plain text.
func _check_only_finished_text() -> void:
	var save_file: GDScript = load("res://scripts/unlocks/save_file.gd")
	var path := "user://climb_test.json"
	for ending: String in [".tmp", ".new"]:
		_write(path + ".tmp", "half")
		_write(path + ".new", "good")
		var held := FileAccess.open(path + ending, FileAccess.READ)
		var error: Error = save_file.write_text(path, "next")
		var left := FileAccess.get_file_as_string(path if FileAccess.file_exists(path) else path + ".new")
		_check("text, only .new there, %s in use: a good copy is left" % ending, error != OK and left == "good" and save_file.exists(path))
		held = null
		_check("text, %s free again: written" % ending, save_file.write_text(path, "next") == OK
			and FileAccess.get_file_as_string(path) == "next" and _leftovers(path).is_empty())
		save_file.remove(path)


## Something opens the new tower save before it is in place: it counts all the same.
func _check_held_start_over() -> void:
	_check("tower save started again", _unlocks.start_tower_save())
	var caught: bool = false
	for i in 50:  # the file is only there for a moment
		_save_cogs(44)
		DirAccess.make_dir_recursive_absolute(NOTES)
		_write(NOTES + "/climb_0.json", "old note")
		_unlocks.use_normal_save()
		_stop = false
		var thread := Thread.new()
		thread.start(_hold_once.bind(TOWER + ".new", 200))
		OS.delay_msec(5)
		var started: bool = _unlocks.start_tower_save()
		var fine: bool = started and _unlocks.is_tower_save() and _unlocks.banked == 0 and _notes().is_empty()
		_stop = true
		caught = thread.wait_to_finish()
		if caught or not fine:
			_check("new save held: started, without the old notes", fine)
			break
	_check("new save held: that was tried", caught)
	_unlocks.use_normal_save()
	_unlocks.use_tower_save()
	_check("new save free again: still the new one", _unlocks.banked == 0 and FileAccess.file_exists(TOWER))
	_unlocks.use_normal_save()


## The old save is gone but the new one can't be read: the panel must not say "as before".
func _check_unread_start() -> void:
	DirAccess.make_dir_recursive_absolute(NOTES)
	for i in 400:  # deleting them gives the thread time
		_write(NOTES + "/climb_%d.json" % i, "note")
	_write(TOWER, "[unlocks]\n\nbanked_cogs=44\n")
	var panel: Control = (load("res://ui/menu/tower_panel.tscn") as PackedScene).instantiate()
	root.add_child(panel)
	panel.open(true)
	_stop = false
	var thread := Thread.new()
	thread.start(_break_new_save)
	panel.get_node(^"Buttons/Start").pressed.emit()
	_stop = true
	thread.wait_to_finish()
	var line: Label = panel.get_node(^"Failed")
	_check("new save unreadable: the normal one is in use", not _unlocks.is_tower_save() and not _unlocks.save_unreadable)
	_check("new save unreadable: the panel tells the truth", panel.visible and line.visible and not "before" in line.text)
	panel.free()


## As a virus scanner would: every fresh file is opened again and again.
func _check_stress() -> void:
	var args := OS.get_cmdline_user_args()
	var saves: int = int(args[args.find("--saves") + 1]) if "--saves" in args else 8
	for msec: int in [5, 20, 50]:
		_save_cogs(1000)
		var good: int = 1000
		var lost: int = 0
		var failed: int = 0
		_stop = false
		var thread := Thread.new()
		thread.start(_hold_all.bind([SAVE + ".tmp", SAVE + ".new", SAVE], msec))
		for i in saves:
			_unlocks.banked = 1001 + i
			if _unlocks.save() == OK:
				good = 1001 + i
			else:
				failed += 1
			lost += int(_cogs_left() != good)
		_stop = true
		thread.wait_to_finish()
		print("     files held for %d ms: %d of %d saves failed" % [msec, failed, saves])
		_check("files held for %d ms: the last good save is always there" % msec, lost == 0)
		_save_cogs(2000)
		_check("files held for %d ms: saving works afterwards" % msec, _cogs_on_disk() == 2000)


## True if there was something to hold.
func _hold_once(path: String, msec: int) -> bool:
	while not _stop:
		var file := FileAccess.open(path, FileAccess.READ)
		if file:
			OS.delay_msec(msec)
			return true
	return false


func _hold_all(paths: Array, msec: int) -> void:
	while not _stop:
		for path: String in paths:
			var file := FileAccess.open(path, FileAccess.READ)
			if file:
				OS.delay_msec(msec)
			file = null


## Damages the new tower save as soon as it has taken the old one's place.
func _break_new_save() -> void:
	while not _stop:
		var now := FileAccess.get_file_as_string(TOWER) if FileAccess.file_exists(TOWER) else ""
		if now != "" and not "banked_cogs=44" in now:
			_write(TOWER, HALF)
			return
		OS.delay_msec(1)


## With a full codex and everything owned.
func _check_time() -> void:
	for i in 150:
		_unlocks.codex._seen["enemies/some_enemy_%d" % i] = i
	for i in 60:
		_unlocks._seen.append(StringName("story_part_%d" % i))
	var total: float = 0.0
	var worst: float = 0.0
	for i in 200:
		var start := Time.get_ticks_usec()
		_unlocks.save()
		var ms := (Time.get_ticks_usec() - start) / 1000.0
		total += ms
		worst = maxf(worst, ms)
	print("     a save takes %.2f ms on average, %.2f ms at worst (200 saves, %d bytes)" % [
		total / 200.0, worst, FileAccess.get_file_as_bytes(SAVE).size()])
	_check("a save takes less than %d ms on average" % MAX_SAVE_MS, total / 200.0 < MAX_SAVE_MS)


func _notes() -> PackedStringArray:
	var texts: PackedStringArray = []
	if DirAccess.dir_exists_absolute(NOTES):
		for file: String in DirAccess.get_files_at(NOTES):
			texts.append(FileAccess.get_file_as_string(NOTES.path_join(file)))
	return texts


func _leftovers(path: String) -> Array:
	return [".tmp", ".new"].filter(func(ending: String) -> bool: return FileAccess.file_exists(path + ending))


## As when the game starts.
func _start() -> void:
	_unlocks._had_normal_save = false
	_unlocks._forget()
	_unlocks._load()


func _save_cogs(cogs: int) -> void:
	_unlocks.banked = cogs
	_unlocks.save()


func _cogs_on_disk() -> int:
	var cfg := ConfigFile.new()
	cfg.load(SAVE)
	return cfg.get_value("unlocks", "banked_cogs", -1)


## The cogs in the save or, if that is gone, in the finished copy. -1 if neither can be read.
func _cogs_left() -> int:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE if FileAccess.file_exists(SAVE) else SAVE + ".new") != OK:
		return -1
	return cfg.get_value("unlocks", "banked_cogs", -1)


func _write(path: String, text: String) -> void:
	FileAccess.open(path, FileAccess.WRITE).store_string(text)


func _check(what: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", what])
	_failed = _failed or not ok
