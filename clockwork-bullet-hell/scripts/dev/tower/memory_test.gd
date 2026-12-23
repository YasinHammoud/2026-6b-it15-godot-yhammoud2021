extends "res://scripts/dev/tower/notes_test_base.gd"
## Dev test (not part of the game): the tower's notes, climbs and memory.
##   godot --headless --path . -s res://scripts/dev/tower/memory_test.gd
## Broken note files are in notes_file_test.gd. Exit code 1 when a check fails.

const MAIN := "res://scenes/main.tscn"
const MAX_FINISH_MS := 10.0


func _run() -> void:
	_check_note()
	_check_choice()
	_check_not_recording()
	_check_reload()
	_check_unfinished_fight()
	_check_ages()
	_check_tiny_climbs()
	_check_game()
	await _check_scenes()
	_check_time()


func _check_note() -> void:
	var note := _note(&"walk", [&"through", &"walk"], {&"health": &"low", &"gun": &"brass_pistol"})
	note.fight = 7
	var copy: RefCounted = load(NOTE_SCRIPT).from_data(_through_json(note.to_data()))
	_check("a note survives being saved", copy != null and _fields(copy) == _fields(note))
	_check("with the same types", copy.answer is StringName and copy.fight is int
		and copy.situation.is_typed() and copy.possible.is_typed())


func _check_choice() -> void:
	_check("through, walk: a choice for through", _is_choice([&"through", &"walk"], [&"through"]))
	_check("only through: no choice", not _is_choice([&"through"], [&"through"]))
	_check("walk, watch: no choice for through", not _is_choice([&"walk", &"watch"], [&"through"]))
	_check("only wall, corner: no choice between them and others", not _is_choice([&"wall", &"corner"], [&"wall", &"corner"]))
	_check("wall, floor: a choice for wall or corner", _is_choice([&"wall", &"floor"], [&"wall", &"corner"]))


## Nothing is written, and an open climb stays as it is.
func _check_not_recording() -> void:
	_fresh()
	_unlocks.use_normal_save()
	_check("normal save: not recording", not _memory.is_recording())
	_play([1])
	_check("normal save: no climb, no file", _memory.climbs.is_empty() and _files().is_empty())
	_fresh()
	_check("tower save: recording", _memory.is_recording())
	_memory.begin_climb()
	_fight(1)
	var before := _disk()
	_game.practice = load("res://scripts/dev/practice_setup.gd").new()
	_check_ignored("practice game", before)
	_game.practice = null
	_unlocks.dev_unlocked = true
	_check_ignored("unlock all", before)
	_unlocks.dev_unlocked = false
	_unlocks.save_unreadable = true
	_check_ignored("save can't be read", before)
	_unlocks.save_unreadable = false
	_check("recording again", _memory.is_recording())
	_unlocks.use_normal_save()
	_check("back in the normal save: no climbs, files stay", _memory.climbs.is_empty() and _disk() == before)


func _check_ignored(why: String, before: Dictionary) -> void:
	_check("%s: not recording" % why, not _memory.is_recording())
	_memory.add_note(_note())
	_memory.finish_fight()
	_memory.end_climb()
	_memory.begin_climb()
	_check("%s: nothing changes" % why, _disk() == before and _memory.climbs.size() == 1
		and not _memory.climbs[0].closed and _memory.climbs[0].notes.size() == 1)


func _check_reload() -> void:
	_fresh()
	_memory.begin_climb()
	_fight(3)
	_memory.finish_fight()  # a fight without notes is none
	_fight(3)
	_reload()
	var climb: Dictionary = _memory.climbs[0]
	_check("reloaded: 1 open climb, 2 fights, 6 notes", _memory.climbs.size() == 1 and not climb.closed
		and climb.fights == 2 and climb.notes.size() == 6)
	_check("three notes in each fight", climb.notes.map(func(n: RefCounted) -> int: return n.fight) == [0, 0, 0, 1, 1, 1])
	_memory.begin_climb()
	_check("the next climb closes it", _memory.climbs.size() == 2 and _memory.climbs[0].closed
		and not _memory.climbs[1].closed and _memory.climbs[1].number == climb.number + 1)
	_reload()
	_check("closed on disk too, the empty one is not there", _memory.climbs.size() == 1 and _memory.climbs[0].closed)
	_check("no half-written files are left", _files().size() == 1)


func _check_unfinished_fight() -> void:
	_fresh()
	var thought: Array[int] = []
	var count := func() -> void: thought.append(1)
	_memory.thought.connect(count)
	_memory.begin_climb()
	_fight(2)
	_memory.add_note(_note())
	_memory.end_climb()
	_settle()
	_memory.thought.disconnect(count)
	_check("the tower thought once", thought.size() == 1)
	_memory.add_note(_note())
	_memory.finish_fight()
	_memory.end_climb()
	_reload()
	_check("the unfinished fight is kept, nothing after the end", _memory.climbs.size() == 1 and _memory.climbs[0].closed
		and _memory.climbs[0].fights == 2 and _memory.climbs[0].notes.size() == 3)
	_memory.begin_climb()
	_memory.add_note(_note())
	_memory.begin_climb()
	_check("a new climb keeps the fight that was left", _memory.climbs.size() == 3 and _memory.climbs[1].notes.size() == 1)


func _check_ages() -> void:
	_fresh()
	for i in 10:
		_play([1, 1, 1, 1])
	_check("10 climbs: 8 are left", _memory.climbs.size() == 8 and _files().size() == 8)
	_check("the newest 8", _numbers() == range(3, 11))
	_check("aged 7 to 0", _ages() == [7, 6, 5, 4, 3, 2, 1, 0])
	_memory.begin_climb()
	for i in 4:
		_fight(1)
	_check("the climb being played ages nothing", _ages().slice(0, 8) == [7, 6, 5, 4, 3, 2, 1, 0])
	_reload()
	_check("reloaded: oldest first, same ages", _numbers() == range(3, 12) and _ages().slice(0, 8) == [7, 6, 5, 4, 3, 2, 1, 0])


## Starting and quitting many climbs must not make the tower forget.
func _check_tiny_climbs() -> void:
	_fresh()
	_play([1, 1, 1, 1])
	for i in 20:
		_play([])
	_check("climbs without notes are not kept", _memory.climbs.size() == 1 and _files().size() == 1)
	for i in 10:
		_play([1])
	_check("10 short climbs: the first is there, age 0", _numbers() == range(1, 12) and _memory.age_of(_memory.climbs[0]) == 0)
	for i in 30:
		_play([1])
	_check("40 short climbs: 24 files, the first still there", _files().size() == 24 and _numbers()[0] == 1
		and _memory.age_of(_memory.climbs[0]) == 0)
	_check("and the newest short ones", _numbers().slice(1) == range(19, 42))
	_reload()
	_check("the same after loading", _numbers() == [1] + range(19, 42))


## GameState opens and closes climbs.
func _check_game() -> void:
	_fresh()
	_game.start_game()
	_fight(1)
	_game.continue_run()
	_fight(1)
	_check("a later floor is the same climb", _memory.climbs.size() == 1 and _memory.climbs[0].fights == 2)
	_game.set_health(0)
	_check("death closes it", _memory.climbs.size() == 1 and _memory.climbs[0].closed)
	_game.start_game()
	_fight(1)
	_game.win()
	_check("winning closes it", _memory.climbs.size() == 2 and _memory.climbs[1].closed)
	_game.start_game()
	_fight(1)
	_game.go_to_ending()
	_check("so does the last stair", _memory.climbs.size() == 3 and _memory.climbs[2].closed)
	_game.practice = load("res://scripts/dev/practice_setup.gd").new()
	_game.start_game()
	_check("a practice game starts none", _memory.climbs.size() == 3)
	_game.practice = null
	_game.enter_menu()


## The same through the real scenes: restart, and a normal game in between.
func _check_scenes() -> void:
	_fresh()
	_game.practice = null
	await _open(MAIN)
	_fight(2)
	_game.restart()
	await _wait(5)
	_check("restart closes the climb and begins the next", _ages().size() == 2 and _memory.climbs[0].closed
		and _memory.climbs[0].notes.size() == 2 and not _memory.climbs[1].closed)
	_fight(1)
	var before := _disk()
	_game.go_to_menu()
	await _wait(5)
	_check("the menu: the normal save, no climbs", not _unlocks.is_tower_save() and _memory.climbs.is_empty())
	await _open(MAIN)
	_fight(3)
	_game.set_health(0)
	_check("a normal game leaves the notes alone", _memory.climbs.is_empty() and _disk() == before)
	_game.go_to_menu()
	await _wait(5)
	_unlocks.use_tower_save()
	_check("back in the tower: the quit climb is still open", _numbers() == [1, 2] and not _memory.climbs[1].closed)
	await _open(MAIN)
	_check("the next climb closes it", _numbers() == [1, 2, 3] and _memory.climbs[1].closed
		and _memory.climbs[1].notes.size() == 1 and _disk() != before)
	_game.go_to_menu()
	await _wait(5)


func _open(scene: String) -> void:
	change_scene_to_file(scene)
	await _wait(5)


func _wait(frames: int) -> void:
	for i in frames:
		await process_frame


func _check_time() -> void:
	_fresh()
	_memory.begin_climb()
	for i in 1500:
		_memory.add_note(_full_note(i))
		if i % 15 == 14 and i < 1499:
			_memory.finish_fight()
	var times: Array[float] = []
	for i in 20:
		var start := Time.get_ticks_usec()
		_memory.finish_fight()
		times.append((Time.get_ticks_usec() - start) / 1000.0)
		_memory.add_note(_full_note(i))
	times.sort()
	print("     finish_fight() with 1500 notes: %.2f ms in the middle, %.2f ms at worst (%d bytes)" % [
		times[10], times[-1], FileAccess.get_file_as_bytes(NOTES + "/climb_1.json").size()])
	_check("finish_fight() takes less than %d ms" % MAX_FINISH_MS, times[10] < MAX_FINISH_MS)
	var start := Time.get_ticks_usec()
	_reload()
	print("     loading it: %.2f ms" % ((Time.get_ticks_usec() - start) / 1000.0))
	var notes: Array = _memory.climbs[0].notes
	_check("and all of it is there, in order", notes.size() == 1519 and range(1500).all(
		func(i: int) -> bool: return notes[i].answer == _full_note(i).answer and notes[i].fight == i / 15))
