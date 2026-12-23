extends SceneTree
## Shared by the dev tests of the tower's memory (memory_test.gd, notes_file_test.gd): starts
## _run() and has the helpers for playing made-up climbs. They write their own saves and
## notes: point the APPDATA environment variable at a scratch folder first.

const NOTES := "user://tower_notes"
const NOTE_SCRIPT := "res://scripts/tower/moment_note.gd"

var _failed: bool = false
var _started: bool = false
var _unlocks: Node
var _game: Node
var _memory: Node


func _process(_delta: float) -> bool:
	if not _started:
		_started = true
		_start()
	return false


func _start() -> void:
	if OS.get_environment("APPDATA").to_lower().ends_with("appdata\\roaming"):
		print("FAIL this is the real user folder: set APPDATA to a scratch folder")
		quit(1)
		return
	_unlocks = root.get_node(^"Unlocks")
	_game = root.get_node(^"GameState")
	_memory = root.get_node(^"TowerMemory")
	_unlocks.save()
	await _run()
	print("FAILED" if _failed else "ALL PASSED")
	quit(1 if _failed else 0)


## The checks of a test.
func _run() -> void:
	pass


## A new tower save without any notes.
func _fresh() -> void:
	if not _unlocks.start_tower_save():
		_check("a new tower save", false)


## As when the game is started again and the mode is opened.
func _reload() -> void:
	_unlocks.use_normal_save()
	_unlocks.use_tower_save()
	_settle()


## The tower thinks in the background. This waits until it is done and knows the result.
func _settle() -> void:
	if _memory.is_thinking():
		var running: RefCounted = _memory._thought
		running.wait()
		_memory._finish(running)


## A whole climb: one entry per fight, with its number of notes.
func _play(fights: Array) -> void:
	_memory.begin_climb()
	for notes: int in fights:
		_fight(notes)
	_memory.end_climb()
	_settle()


func _fight(notes: int) -> void:
	for i in notes:
		_memory.add_note(_note())
	_memory.finish_fight()


func _note(answer: StringName = &"walk", possible: Array = [&"through", &"walk"], situation: Dictionary = {&"health": &"fine"}) -> RefCounted:
	var note: RefCounted = load(NOTE_SCRIPT).new()
	note.question = &"danger"
	note.answer = answer
	note.possible.assign(possible)
	note.situation.assign(situation)
	return note


func _full_note(i: int) -> RefCounted:
	return _note([&"through", &"away", &"walk", &"watch"][i % 4], [&"through", &"away", &"walk", &"watch"], {
		&"health": &"fine", &"enemies": &"many", &"fight": &"running", &"against": &"room", &"bullets": &"many",
		&"wound": &"yes", &"gun": &"brass_pistol", &"worn": &"tempo_regulator"})


func _is_choice(possible: Array, answers: Array[StringName]) -> bool:
	return _note(&"walk", possible).is_choice_for(answers)


func _fields(note: RefCounted) -> String:
	return var_to_str([note.question, note.answer, note.possible, note.situation, note.fight])


func _through_json(data: Dictionary) -> Variant:
	return JSON.parse_string(JSON.stringify(data))


func _numbers() -> Array:
	return _memory.climbs.map(func(c: Dictionary) -> int: return c.number)


func _ages() -> Array:
	return _memory.climbs.map(func(c: Dictionary) -> int: return _memory.age_of(c))


## The climb files, with leftovers of saving. What the tower knows is not one of them.
func _files() -> PackedStringArray:
	return PackedStringArray(Array(_all_files()).filter(func(file: String) -> bool: return file != "knowledge.json"))


func _all_files() -> PackedStringArray:
	return DirAccess.get_files_at(NOTES) if DirAccess.dir_exists_absolute(NOTES) else PackedStringArray()


func _disk() -> Dictionary:
	var found := {}
	for file: String in _all_files():
		found[file] = FileAccess.get_file_as_string(NOTES.path_join(file))
	return found


func _write(path: String, bytes: PackedByteArray) -> void:
	FileAccess.open(path, FileAccess.WRITE).store_buffer(bytes)


func _check(what: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", what])
	_failed = _failed or not ok
