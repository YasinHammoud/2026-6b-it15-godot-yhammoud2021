extends "res://scripts/dev/tower/notes_test_base.gd"
## Dev test (not part of the game): the tower thinks in the background (TowerThought).
##   godot --headless --path . -s res://scripts/dev/tower/thinking_test.gd
## It starts Godot again with `-- --quit` to quit in the middle of a thought. Exit code 1 when
## a check fails.

const MADE := preload("res://scripts/dev/tower/made_up_climbs.gd")
const KNOWLEDGE := NOTES + "/knowledge.json"
const MOST_SECONDS := 10.0
const MOST_BLOCKED_MS := 4.0
const MOST_QUIT_MS := 500.0
const MOST_STOP_MS := 200.0

var _thoughts: int = 0


func _run() -> void:
	if not _memory.has_method(&"is_thinking"):
		_check("the tower thinks in the background", false)
		return
	_memory.thought.connect(func() -> void: _thoughts += 1)
	if "--quit" in OS.get_cmdline_user_args():
		_quit_while_thinking()
		return
	TranslationServer.set_locale("en")
	await _check_big()
	await _check_new_climb()
	await _check_two_climbs()
	await _check_switch()
	_check_stops()
	await _check_quit()


## 8 climbs of 1500 notes, with patterns to find.
func _check_big() -> void:
	_fresh()
	_fill(8, 100, [3, 3])
	var usual := await _longest_frame(func(frame: int) -> bool: return frame < 200)
	_check("nothing thought yet", not _memory.is_thinking())
	var start := Time.get_ticks_usec()
	_memory._think()
	var blocked := (Time.get_ticks_usec() - start) / 1000.0
	_check("%d notes: thinking" % _memory.climbs.reduce(func(sum: int, climb: Dictionary) -> int: return sum + climb.notes.size(), 0),
		_memory.is_thinking() and _memory.findings.is_empty())
	var longest := await _longest_frame(func(_frame: int) -> bool: return not WorkerThreadPool.is_task_completed(_memory._thought._task) if _memory._thought else false)
	var seconds := (Time.get_ticks_usec() - start) / 1000000.0
	_check("done after %.2f s" % seconds, seconds < MOST_SECONDS)
	_check("frames as long as before (%.1f ms, now %.1f ms)" % [usual, longest], longest < usual + MOST_BLOCKED_MS)
	if _memory._thought:
		var running: RefCounted = _memory._thought
		start = Time.get_ticks_usec()
		_memory._finish(running)
		blocked = maxf(blocked, (Time.get_ticks_usec() - start) / 1000.0)
	_check("the game waited %.2f ms at most" % blocked, blocked < MOST_BLOCKED_MS)
	_check("it knows something: %s" % [_known()], "danger:watch:health=low" in _known() and not _memory.is_thinking() and _thoughts == 1)
	var before := _state()
	_check("strongest first, the rejected ones last", _is_sorted())
	await _wait_frames(3)
	_check("the late message changes nothing", _state() == before and _thoughts == 1)
	_thoughts = 0
	_unlocks.use_normal_save()
	_unlocks.use_tower_save()
	_check("the same after loading, without thinking", _state() == before and _thoughts == 0 and not _memory.is_thinking())
	_check("a pattern can be said: %s" % _sentence("danger:watch:health=low"), _sentence("danger:watch:health=low").begins_with("With low health, you reach for your watch"))
	DirAccess.remove_absolute(KNOWLEDGE)
	_reload()
	_check("and the same thought again", _state() == before and _thoughts == 1)
	_break_pattern()
	_reload()
	_check("a pattern nobody can say: thinks again", _state() == before and _thoughts == 2)


## A climb that begins while the tower thinks isn't in the result.
func _check_new_climb() -> void:
	_fresh()
	_fill(3, 12, [6, 14])
	_memory._think()
	_memory.begin_climb()
	_fight(5)
	_check("a new climb while it still thinks", _memory.is_thinking() and _memory.climbs.size() == 4)
	_thoughts = 0
	await _until_done()
	_check("only the three from before count", _thoughts == 1 and _memory.last_judged.all(func(f: RefCounted) -> bool: return f.climbs <= 3)
		and "danger:watch:health=low" in _known())
	var before := _state()
	_reload()
	_check("the file is about those three", _state() == before and _thoughts == 1)


## The next climb closes before the last thought is done: only the newer one counts.
func _check_two_climbs() -> void:
	_fresh()
	_fill(7, 100, [3, 3])
	_thoughts = 0
	_memory._think()
	_memory.begin_climb()
	_fight(5)
	var start := Time.get_ticks_usec()
	_memory._think()
	var blocked := (Time.get_ticks_usec() - start) / 1000.0
	_check("thinking again doesn't wait for the old thought (%.2f ms)" % blocked, blocked < MOST_BLOCKED_MS and _memory._running.size() == 2)
	await _until_done()
	while not _memory._running.is_empty():
		await process_frame
	_check("one result", _thoughts == 1 and "danger:watch:health=low" in _known())


func _check_switch() -> void:
	_fresh()
	_fill(7, 100, [3, 3])
	_thoughts = 0
	DirAccess.remove_absolute(KNOWLEDGE)
	_memory._think()
	_unlocks.use_normal_save()
	_check("the normal save: not thinking", not _memory.is_thinking())
	while not _memory._running.is_empty():
		await process_frame
	await _wait_frames(3)
	_check("and nothing comes later", _thoughts == 0 and _known().is_empty() and not FileAccess.file_exists(KNOWLEDGE))


## Closing the game waits for the thread, whatever it is doing at that moment.
func _check_stops() -> void:
	_fresh()
	_fill(8, 100, [3, 3])
	var longest: float = 0.0
	var finished: int = 0
	for i in 40:
		_memory._think()
		OS.delay_msec(i * 20)
		finished += int(WorkerThreadPool.is_task_completed(_memory._thought._task))
		var start := Time.get_ticks_usec()
		_memory._exit_tree()
		longest = maxf(longest, (Time.get_ticks_usec() - start) / 1000.0)
		_memory._running.clear()
	_check("stopped at 40 moments (%d came too late): never more than %.0f ms" % [finished, longest], longest < MOST_STOP_MS and finished < 30)


## In a second Godot, which shares this one's scratch folder.
func _check_quit() -> void:
	_fresh()
	_unlocks.use_normal_save()
	var output := []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"),
		"-s", get_script().resource_path, "--", "--quit"], output, true)
	var text: String = output[0]
	print(text.indent("     | "))
	var stopped := Time.get_unix_time_from_system() * 1000.0
	var began := text.get_slice("QUIT AT ", 1).to_float()
	_check("quit while thinking: gone after %d ms" % (stopped - began), code == 0 and "QUIT AT" in text and stopped - began < MOST_QUIT_MS)
	_check("without an error", not "ERROR" in text and not "still thinking: false" in text)
	_check("nothing was written", not FileAccess.file_exists(KNOWLEDGE))
	_thoughts = 0
	_unlocks.use_tower_save()
	_check("the next load thinks again", _memory.is_thinking() and _memory.climbs.size() == 8)
	await _until_done()
	_check("and knows it", _thoughts == 1 and "danger:watch:health=low" in _known() and FileAccess.file_exists(KNOWLEDGE))


func _quit_while_thinking() -> void:
	_fresh()
	_fill(8, 100, [3, 3])
	_memory._think()
	OS.delay_msec(100)
	print("still thinking: %s" % (not WorkerThreadPool.is_task_completed(_memory._thought._task)))
	print("QUIT AT %.1f" % (Time.get_unix_time_from_system() * 1000.0))


## Closed climbs as if they had been played, all about "low health -> watch".
func _fill(climbs: int, fights: int, notes: Array) -> void:
	var made: RefCounted = MADE.new(3)
	made.climbs = climbs
	made.fights = fights
	made.notes = notes
	made.questions = MADE.ANSWERS.keys()
	made.hidden = {question = &"danger", answer = &"watch", when = {&"health": &"low"}, inside = 0.9, outside = 0.3}
	_memory.climbs.assign(made.make()[0])
	for climb: Dictionary in _memory.climbs:
		_memory._save(climb)


func _break_pattern() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(KNOWLEDGE))
	for finding: Dictionary in data["findings"]:
		if finding["kind"] == "pattern":
			finding["data"]["when"] = {"health": "purple"}
	_write(KNOWLEDGE, JSON.stringify(data).to_utf8_buffer())


func _is_sorted() -> bool:
	var rejected := false
	var last: float = INF
	for finding in _memory.last_judged:
		if finding.kind == &"pattern" and not finding.proven:
			rejected = true
		elif rejected or finding.strength > last:
			return false
		else:
			last = finding.strength
	return rejected


func _until_done() -> void:
	while _memory.is_thinking():
		await process_frame


func _wait_frames(count: int) -> void:
	for i in count:
		await process_frame


## In milliseconds, while `go_on` is true. The two longest don't count: Windows does other
## things now and then.
func _longest_frame(go_on: Callable) -> float:
	var times: Array[int] = [0, 0, 0]
	var frame: int = 0
	while go_on.call(frame):
		var start := Time.get_ticks_usec()
		await process_frame
		times.append(Time.get_ticks_usec() - start)
		frame += 1
	times.sort()
	return times[-3] / 1000.0


func _sentence(id: String) -> String:
	for finding in _memory.findings:
		if finding.id == id:
			return load("res://scripts/tower/tower_words.gd").sentence(finding)
	return ""


func _known() -> Array:
	return _memory.findings.map(func(f: RefCounted) -> String: return f.id)


## Reading a number from JSON can change its last digit.
func _state() -> String:
	return str(_memory.last_judged.map(func(f: RefCounted) -> Array:
		return [f.id, f.proven, f.notes, f.fights, f.climbs, f.reason, f.data, snappedf(f.strength, 1e-9), snappedf(f.share, 1e-9), snappedf(f.other_share, 1e-9)]))
