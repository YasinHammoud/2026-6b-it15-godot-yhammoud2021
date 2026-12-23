extends "res://scripts/dev/tower/notes_test_base.gd"
## Dev test (not part of the game): what the tower's memory knows, and knowledge.json.
##   godot --headless --path . -s res://scripts/dev/tower/knowledge_test.gd
## It damages files on purpose, so warnings are normal. Exit code 1 when a check fails.

const KNOWLEDGE := NOTES + "/knowledge.json"
const MAX_THINK_MS := 500.0

var _thoughts: int = 0


func _run() -> void:
	if not &"last_judged" in _memory:
		_check("the memory judges habits", false)
		return
	TranslationServer.set_locale("en")
	_memory.thought.connect(func() -> void: _thoughts += 1)
	_check_thinking()
	_check_open_climb()
	_check_reload()
	_check_damage()
	_check_stale()
	_check_other_rules()
	_check_recent_fight()
	_check_full_folder()
	_check_failed_save()
	_check_start_over()
	_check_time()


func _check_thinking() -> void:
	_fresh()
	_check("a new save: knows nothing, no file", _known() == [] and _memory.last_judged.is_empty() and not FileAccess.file_exists(KNOWLEDGE))
	_dash_climb(5)
	_check("5 fights: nothing proven, but all nine judged", _known() == [] and _memory.last_judged.size() == 9)
	_dash_climb(1)
	_check("one more: known", _known() == ["dashes_through"] and _memory.findings[0].fights == 6)
	_check("the file is no climb", _files().size() == 2 and FileAccess.file_exists(KNOWLEDGE))


## What the tower knows never changes because of the climb being played.
func _check_open_climb() -> void:
	_fresh()
	_dash_climb(6)
	var before := _state()
	_memory.begin_climb()
	for i in 20:
		_dash_fight(&"walk")
	_check("fights of an open climb change nothing", _state() == before)
	_reload()
	_check("nor after loading", _state() == before)
	DirAccess.remove_absolute(KNOWLEDGE)
	_reload()
	_check("nor when it has to think again", _state() == before and FileAccess.file_exists(KNOWLEDGE))
	_memory.end_climb()
	_settle()
	_check("they count once it closes", _state() != before and _known() == ["walks_out"])


func _check_reload() -> void:
	_fresh()
	for i in 3:
		_dash_climb(2)
	_memory.begin_climb()
	_dash_fight(&"walk", 1)
	_dash_fight(&"through", 2)
	_memory.end_climb()
	_settle()  # a share with many digits
	var before := _state()
	_thoughts = 0
	_reload()
	_check("known again after loading, without thinking", _state() == before and _thoughts == 0 and _known() == ["dashes_through"])
	var words: GDScript = load("res://scripts/tower/tower_words.gd")
	_check("and it can be said: %s %s" % [words.sentence(_memory.findings[0]), words.proof(_memory.findings[0])],
		words.sentence(_memory.findings[0]).begins_with("With the Crossbow you dash through") and "8 fights" in words.proof(_memory.findings[0]))
	_unlocks.use_normal_save()
	_check("the normal save: nothing known", _known() == [] and _memory.last_judged.is_empty())


func _check_damage() -> void:
	_fresh()
	_dash_climb(6)
	var before := _state()
	var bytes := FileAccess.get_file_as_bytes(KNOWLEDGE)
	var good: Dictionary = JSON.parse_string(bytes.get_string_from_utf8())
	var zeros := PackedByteArray()
	zeros.resize(300)
	var damages := {"cut in half": bytes.slice(0, bytes.size() / 2), "empty": PackedByteArray(), "full of zeros": zeros,
		"a list": "[1]".to_utf8_buffer(), "{}": "{}".to_utf8_buffer(),
		"numbers instead of lists": "{\"climbs\": 1, \"findings\": 2}".to_utf8_buffer()}
	for key: String in good["findings"][0]:
		for value: Variant in [null, [], {}, "x", -5.0, 1e30]:
			if key == "reason" and value is String or key == "data" and value is Dictionary:
				continue
			var data := good.duplicate(true)
			data["findings"][0][key] = value
			damages["%s is %s" % [key, value]] = JSON.stringify(data).to_utf8_buffer()
	var two := good.duplicate(true)
	two["findings"][1] = two["findings"][0]
	damages["a habit twice"] = JSON.stringify(two).to_utf8_buffer()
	var bad: Array[String] = []
	for what: String in damages:
		_write(KNOWLEDGE, damages[what])
		_thoughts = 0
		_reload()
		if _state() != before or _thoughts != 1 or _memory.climbs.size() != 1:
			bad.append(what)
	_check("%d ways to break the file: always thought again %s" % [damages.size(), bad], bad.is_empty())
	_thoughts = 0
	_reload()
	_check("and the file is whole again", _state() == before and _thoughts == 0)


## The file belongs to other climbs than the ones that are there.
func _check_stale() -> void:
	_fresh()
	_dash_climb(6)
	var old := FileAccess.get_file_as_bytes(KNOWLEDGE)
	_dash_climb(7, &"walk")
	var before := _state()
	_write(KNOWLEDGE, old)
	_reload()
	_check("stopped before thinking about the last climb: thinks again", _state() == before)
	DirAccess.remove_absolute(NOTES + "/climb_1.json")
	_reload()
	_check("a climb is gone: thinks again", _memory.last_judged.all(func(f: RefCounted) -> bool: return f.climbs <= 1))
	DirAccess.remove_absolute(NOTES + "/climb_2.json")
	_reload()
	_check("no climbs: knows nothing", _known() == [] and _memory.last_judged.is_empty())


## Numbers changed in a .tres since the file was written.
func _check_other_rules() -> void:
	_fresh()
	_dash_climb(6)
	var before := _state()
	_memory.RULES.min_fights = 7
	_thoughts = 0
	_reload()
	_check("another proof rule: thinks again", _thoughts == 1 and _known() == [])
	_memory.RULES.min_fights = 6
	_reload()
	_check("and once more when it is back", _thoughts == 2 and _state() == before)
	var habit: Resource = _memory.HABITS.habits[0]
	var full: float = habit.full
	habit.full = 1.0
	_reload()
	_check("another habit: thinks again", _thoughts == 3 and _state() != before)
	habit.full = full
	_reload()
	_reload()
	_check("the same rules: doesn't", _thoughts == 4 and _state() == before)


## The watch was never used, then no attack watch could help, and then it was: one good fight.
func _check_recent_fight() -> void:
	_fresh()
	_answer_climb(5, 2, &"walk", [&"through", &"walk", &"watch"])
	for i in 6:
		_answer_climb(3, 4, &"walk", [&"through", &"walk"])
	_answer_climb(1, 8, &"watch", [&"through", &"walk", &"watch"])
	_check("one recent fight with the watch is no habit", _memory.climbs.size() == 8 and not "saved_by_watch" in _known())


## As many climbs as may be kept, and one being played.
func _check_full_folder() -> void:
	_fresh()
	for i in 24:
		_dash_climb(1)
	var before := _state()
	_memory.begin_climb()
	_dash_fight(&"through")
	_thoughts = 0
	_reload()
	_check("24 climbs and an open one: all stay, no new thoughts", _files().size() == 25 and _thoughts == 0 and _state() == before)
	_memory.begin_climb()
	_check("24 are left once it closes", _files().size() == 24)


func _check_failed_save() -> void:
	_fresh()
	_dash_climb(6)
	DirAccess.make_dir_absolute(KNOWLEDGE + ".tmp")
	_dash_climb(9, &"walk")
	var before := _state()
	DirAccess.remove_absolute(KNOWLEDGE + ".tmp")
	_reload()
	_check("the file couldn't be written: known anyway, also after loading", _state() == before and _memory.last_judged[0].climbs == 2)


func _check_start_over() -> void:
	_fresh()
	_dash_climb(6)
	_check("start over works", _known() != [] and _unlocks.start_tower_save())
	_check("and the tower knows nothing", _known() == [] and _memory.last_judged.is_empty()
		and not DirAccess.dir_exists_absolute(NOTES))


func _check_time() -> void:
	_fresh()
	for c in 8:
		_memory.begin_climb()
		for i in 1500:
			_memory.climbs[-1].notes.append(_full_note(i))
			_memory.climbs[-1].notes[-1].fight = i / 15
		_memory.climbs[-1].fights = 100
		if c < 7:
			_memory.climbs[-1].closed = true
	var start := Time.get_ticks_usec()
	_memory.end_climb()
	var ms := (Time.get_ticks_usec() - start) / 1000.0
	_settle()
	print("     closing the 8th climb of 1500 notes: %.1f ms" % ms)
	_check("under %d ms" % MAX_THINK_MS, ms < MAX_THINK_MS and _memory.last_judged[0].climbs == 8)


func _dash_climb(fights: int, answer: StringName = &"through") -> void:
	_memory.begin_climb()
	for i in fights:
		_dash_fight(answer)
	_memory.end_climb()
	_settle()


## `count` notes with `answer`, then one with another.
func _dash_fight(answer: StringName, count: int = 9) -> void:
	for i in count + 1:
		_memory.add_note(_note(answer if i < count else &"away", [&"through", &"away", &"walk"], {&"gun": &"crossbow"}))
	_memory.finish_fight()


func _answer_climb(fights: int, count: int, answer: StringName, possible: Array) -> void:
	_memory.begin_climb()
	for f in fights:
		for i in count:
			_memory.add_note(_note(answer, possible))
		_memory.finish_fight()
	_memory.end_climb()
	_settle()


func _known() -> Array:
	return _memory.findings.map(func(f: RefCounted) -> String: return f.id)


## Reading a number from JSON can change its last digit.
func _state() -> String:
	return var_to_str([_known(), _memory.last_judged.map(func(f: RefCounted) -> Dictionary:
		var data: Dictionary = f.to_data()
		for key: String in data:
			if data[key] is float:
				data[key] = snappedf(data[key], 1e-12)
		return data)])
