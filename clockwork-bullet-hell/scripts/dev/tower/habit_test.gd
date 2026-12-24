extends "res://scripts/dev/tower/notes_test_base.gd"
## Dev test (not part of the game): from made-up notes to the nine known habits.
##   godot --headless --path . -s res://scripts/dev/tower/habit_test.gd
## How the memory keeps what it knows is in knowledge_test.gd. Exit code 1 when a check fails.

const LIST := "res://data/tower/habit_list.tres"
const IDS := ["dashes_through", "walks_out", "saved_by_watch", "watch_once", "saves_watch",
	"keeps_far", "keeps_close", "behind_cover", "along_walls"]
const OPPOSITES := [["dashes_through", "walks_out"], ["watch_once", "saves_watch"], ["keeps_far", "keeps_close"]]
const ANSWERS := {&"danger": [&"through", &"away", &"walk", &"watch"], &"watch": [&"need", &"once", &"saved", &"between"],
	&"distance": [&"close", &"middle", &"far"], &"cover": [&"behind", &"open"], &"spot": [&"corner", &"wall", &"floor"]}

var _words: GDScript


func _run() -> void:
	if not ResourceLoader.exists(LIST):
		_check("there is a list of habits", false)
		return
	_words = load("res://scripts/tower/tower_words.gd")
	TranslationServer.set_locale("en")
	_check_list()
	_check_dashes()
	_check_long_fight()
	_check_proof()
	_check_none()
	_check_change()
	_check_groups()
	_check_gear()
	_check_german()
	_check_opposites()
	_check_random()


func _check_list() -> void:
	var ids: Array = load(LIST).habits.map(func(h: Resource) -> String: return h.id)
	_check("nine habits", ids == IDS)
	var found := _judge([])
	_check("no notes: all nine judged, none proven, all with a reason", found.size() == 9
		and found.values().all(func(f: RefCounted) -> bool: return not f.proven and f.notes == 0 and f.reason != ""))


func _check_dashes() -> void:
	var fight := _answers(&"through", 8) + _answers(&"walk", 2)
	var habit: RefCounted = _judge([_repeat(fight, 6)])["dashes_through"]
	_check("8 of 10 dashed through: proven, share 0.8, full strength", habit.proven and is_equal_approx(habit.share, 0.8)
		and is_equal_approx(habit.strength, 1.0) and habit.reason == "")
	_check("60 notes, 6 fights, 1 climb", habit.notes == 60 and habit.fights == 6 and habit.climbs == 1)
	_check("the sentence says 8 of 10", _words.sentence(habit) ==
		"When you react to a shot you could have walked away from, you dash through it about 8 of 10 times.")
	_check("and so does the proof", _words.proof(habit) == "About 8 of 10, from 6 fights.")
	habit.share = 0.85
	var before: String = _words.proof(habit)
	habit.share = 0.8499999999999999  # what is left of it after a file
	_check("a lost digit doesn't change the words", before == "About 9 of 10, from 6 fights." and _words.proof(habit) == before)
	var forced := _answers(&"through", 8, &"danger", [&"through", &"away", &"watch"]) + _answers(&"away", 2, &"danger", [&"through", &"away", &"watch"])
	habit = _judge([_repeat(forced, 6)])["dashes_through"]
	_check("walking was impossible: not proven, 0 notes", not habit.proven and habit.notes == 0 and habit.fights == 0)
	var only := _answers(&"through", 10, &"danger", [&"through"])
	_check("nothing else was possible: 0 notes", _judge([_repeat(only, 6)])["dashes_through"].notes == 0)


## Every fight has one vote.
func _check_long_fight() -> void:
	var fights := [_answers(&"through", 200)] + _repeat(_answers(&"walk", 4), 7)
	var habit: RefCounted = _judge([fights])["dashes_through"]
	_check("one long fight doesn't outvote seven others (%.3f)" % habit.share, habit.share < 0.2 and not habit.proven)
	fights = _repeat(_answers(&"through", 4), 4) + _repeat(_answers(&"walk", 1), 4)
	_check("a fight with one note counts a quarter", is_equal_approx(_judge([fights])["dashes_through"].share, 0.8))


func _check_proof() -> void:
	var habit: RefCounted = _judge([_repeat(_answers(&"far", 10, &"distance"), 5)])["keeps_far"]
	_check("5 fights are not enough: %s" % habit.reason, not habit.proven and "5 of 6 fights" in habit.reason)
	var fights := _repeat(_answers(&"far", 2, &"distance"), 5) + [_answers(&"far", 1, &"distance")]
	habit = _judge([fights])["keeps_far"]
	_check("11 notes are not enough: %s" % habit.reason, not habit.proven and "11 of 12 notes" in habit.reason)
	habit = _judge([_repeat(_answers(&"far", 2, &"distance"), 6)])["keeps_far"]
	_check("6 fights and 12 notes are", habit.proven and habit.notes == 12)
	habit = _judge([_repeat(_answers(&"far", 5, &"distance") + _answers(&"middle", 5, &"distance"), 8)])["keeps_far"]
	_check("a share where the habit begins is none yet: %s" % habit.reason, not habit.proven and "share" in habit.reason)
	habit = _judge([_repeat(_answers(&"far", 1, &"distance"), 6), _repeat(_answers(&"far", 1, &"distance"), 6)])["keeps_far"]
	_check("fights of two climbs count together", habit.proven and habit.fights == 12 and habit.climbs == 2)


func _check_none() -> void:
	var fight := _answers(&"through", 6) + _answers(&"walk", 4)
	var before := _judge([_repeat(fight, 6)])
	var after := _judge([_repeat(fight + _answers(&"none", 30), 6) + _repeat(_answers(&"none", 9), 3)])
	before.erase("walks_out")
	after.erase("walks_out")
	_check("not reacting changes nothing for the other habits", _texts(before) == _texts(after))
	fight = _answers(&"walk", 6) + _answers(&"none", 6)
	var habit: RefCounted = _judge([_repeat(fight, 8)])["walks_out"]
	_check("hit in 6 of 12: walked out of half of them, no habit (%.2f)" % habit.share, is_equal_approx(habit.share, 0.5) and not habit.proven)
	habit = _judge([_repeat(_answers(&"walk", 9) + _answers(&"none", 3), 8)])["walks_out"]
	_check("hit in 3 of 12: a habit, 7.5 of 10", habit.proven and is_equal_approx(habit.share, 0.75))
	var found := _judge([_repeat(_answers(&"through", 5) + _answers(&"drift", 5), 8)])
	_check("moving on by habit counts against dashing through", is_equal_approx(found["dashes_through"].share, 0.5))
	_check("  and is no walking out", found["walks_out"].share == 0.0 and not found["walks_out"].proven)
	found = _judge([_repeat(_answers(&"drift", 12), 8)])
	_check("nothing but moving on: no habit at all", found.values().all(func(f: RefCounted) -> bool: return not f.proven))


func _check_change() -> void:
	var climbs := _repeat(_repeat(_answers(&"far", 6, &"distance"), 6), 4) + _repeat(_repeat(_answers(&"middle", 6, &"distance"), 6), 4)
	var habit: RefCounted = _judge(climbs)["keeps_far"]
	_check("dropped 4 climbs ago (%.3f): not proven" % habit.share, habit.share < 0.25 and not habit.proven)
	climbs.reverse()
	_check("taken up 4 climbs ago: proven", _judge(climbs)["keeps_far"].proven)


func _check_groups() -> void:
	var fight := _answers(&"wall", 4, &"spot") + _answers(&"corner", 4, &"spot") + _answers(&"floor", 2, &"spot")
	var found := _judge([_repeat(fight, 6)])
	_check("wall and corner are one habit", found["along_walls"].proven and is_equal_approx(found["along_walls"].share, 0.8))
	fight = _answers(&"wall", 9, &"spot", [&"wall", &"corner"])
	_check("never away from a wall: no choice", _judge([_repeat(fight, 6)])["along_walls"].notes == 0)
	var keys := _judge([_repeat(_answers(&"far", 9, &"distance"), 6) + _repeat(_answers(&"behind", 6, &"cover") + _answers(&"open", 3, &"cover"), 6)]).keys()
	_check("strongest first", keys[0] == "keeps_far" and keys[1] == "behind_cover")


func _check_gear() -> void:
	var far := _answers(&"far", 3, &"distance", [], {&"gun": &"crossbow", &"worn": &"orrery"})
	var pistol := _answers(&"far", 3, &"distance", [], {&"gun": &"brass_pistol", &"worn": &"orrery"})
	var gyro := _answers(&"far", 3, &"distance", [], {&"gun": &"brass_pistol", &"worn": &"vitruvian_gyro"})
	var bare := _answers(&"far", 3, &"distance", [], {&"worn": &"none"})
	var gone := _answers(&"far", 3, &"distance", [], {&"gun": &"../guns/crossbow", &"worn": &"old_watch"})
	_check("always the crossbow", _say([_repeat(far, 6)], "keeps_far") == "With the Crossbow you fight from far away.")
	_check("two guns, one watch", _say([_repeat(far, 3) + _repeat(pistol, 3)], "keeps_far") == "With the Orrery you fight from far away.")
	_check("two of both", _say([_repeat(far, 3) + _repeat(gyro, 3)], "keeps_far") == "You fight from far away.")
	_check("gun not known everywhere", _say([_repeat(far, 5) + [bare]], "keeps_far") == "You fight from far away.")
	_check("gear that isn't in the game", _say([_repeat(gone, 6)], "keeps_far") == "You fight from far away.")
	var other := _answers(&"far", 1, &"distance", [&"far"], {&"gun": &"encore"})
	_check("notes that don't count don't matter", _say([_repeat(far + other, 6)], "keeps_far").begins_with("With the Crossbow"))
	var once := _answers(&"once", 3, &"watch", [], {&"gun": &"crossbow", &"worn": &"orrery"})
	_check("for a watch habit the watch comes first", _say([_repeat(once, 6)], "watch_once") == "With the Orrery you use your watch as soon as it is wound.")
	var dash := _answers(&"through", 3, &"danger", [], {&"gun": &"crossbow"})
	_check("with a number in it", _say([_repeat(dash, 6)], "dashes_through") ==
		"With the Crossbow you dash through about 10 of 10 shots you react to and could have walked away from.")


func _check_german() -> void:
	var gun := _proven_all({&"gun": &"crossbow"})
	var watch := _proven_all({&"worn": &"orrery"})
	var plain := _proven_all({})
	for id: String in IDS:
		for found: RefCounted in [plain[id], gun[id], watch[id]]:
			var english: String = _words.sentence(found)
			TranslationServer.set_locale("de")
			var german: String = _words.sentence(found)
			TranslationServer.set_locale("en")
			print("     %s\n     %s" % [english, german])
			_check("%s: German after a switch, English again after the next" % id, german != english and _words.sentence(found) == english
				and not "%" in german + english and not "you " in german and german.ends_with(".") and not ".." in german + english)
			_check("%s: the present after \"Trägst du\"" % id, not (german.begins_with("Trägst du") and " bist du " in german))
			_check("%s: the same number in both" % id, ("10 of 10" in english) == ("10 von 10" in german))
			_check("%s: German gear" % id, ("Crossbow" in english) == ("Armbrust" in german) and ("Orrery" in english) == ("Planetarium" in german))
	TranslationServer.set_locale("de")
	print("     " + _words.proof(plain["keeps_far"]))
	_check("the proof is German too", "10 von 10" in _words.proof(plain["keeps_far"]) and "6 K" in _words.proof(plain["keeps_far"]))
	TranslationServer.set_locale("en")


## Both can be above their beginning when not every note counts for both.
func _check_opposites() -> void:
	var far := _answers(&"far", 5, &"distance", [&"far", &"middle"])
	var close := _answers(&"close", 5, &"distance", [&"close", &"middle"])
	var found := _judge([_repeat(far, 6) + _repeat(close, 6)])
	_check("far and close just as strong: neither", not found["keeps_far"].proven and not found["keeps_close"].proven)
	var once: Array = [&"once", &"between"]
	var saved: Array = [&"saved", &"between"]
	var both := _answers(&"once", 6, &"watch", once) + _answers(&"between", 4, &"watch", once) \
			+ _answers(&"saved", 7, &"watch", saved) + _answers(&"between", 3, &"watch", saved)
	found = _judge([_repeat(both, 6)])
	_check("at once and saved: only the stronger one", found["saves_watch"].proven and not found["watch_once"].proven
		and "saves_watch" in found["watch_once"].reason)
	found = _judge([_repeat(far, 6) + _repeat(close, 2)])
	_check("an opposite without enough proof changes nothing", found["keeps_far"].proven)


func _check_random() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var clashes: int = 0
	var proven: Dictionary[String, int] = {}
	for i in 200:
		var found := _judge(_random_climbs(rng))
		for id: String in found:
			proven[id] = proven.get(id, 0) + int(found[id].proven)
		for pair: Array in OPPOSITES:
			clashes += int(found[pair[0]].proven and found[pair[1]].proven)
	print("     proven in 200 random sets: ", proven)
	_check("200 random sets: never two opposites", clashes == 0)
	_check("and both far and close were found", proven["keeps_far"] > 5 and proven["keeps_close"] > 5)


## Every fight leans to some answers, and not everything is always possible.
func _random_climbs(rng: RandomNumberGenerator) -> Array:
	var leaning := {}
	for question: StringName in ANSWERS:
		leaning[question] = ANSWERS[question].map(func(_a: StringName) -> float: return rng.randf() ** 3)
	var climbs := []
	for c in rng.randi_range(1, 4):
		var fights := []
		for f in rng.randi_range(2, 8):
			var fight := []
			for n in rng.randi_range(1, 20):
				var question: StringName = ANSWERS.keys()[rng.randi() % ANSWERS.size()]
				var possible: Array = ANSWERS[question].filter(func(_a: StringName) -> bool: return rng.randf() < 0.7)
				if possible.size() > 1:
					var weights := PackedFloat32Array(possible.map(func(a: StringName) -> float: return leaning[question][ANSWERS[question].find(a)]))
					fight += _answers(possible[rng.rand_weighted(weights)], 1, question, possible)
			fights.append(fight)
		climbs.append(fights)
	return climbs


## All habits at full strength, one judging each.
func _proven_all(gear: Dictionary) -> Dictionary:
	var found := {}
	for habit: Resource in load(LIST).habits:
		found[String(habit.id)] = _judge([_repeat(_answers(habit.answers[0], 3, habit.question, [], gear), 6)])[String(habit.id)]
	return found


func _say(climbs: Array, id: String) -> String:
	var habit: RefCounted = _judge(climbs)[id]
	return _words.sentence(habit) if habit.proven else "not proven"


func _texts(found: Dictionary) -> String:
	return str(found.values().map(func(f: RefCounted) -> Dictionary: return f.to_data()))


## Climbs, oldest first, as lists of fights, as lists of notes. The findings by id, in order.
func _judge(climbs: Array) -> Dictionary:
	var data: Array[Dictionary] = []
	var ages: Array[int] = []
	for i in climbs.size():
		var notes := []
		for f: int in climbs[i].size():
			for note: RefCounted in climbs[i][f]:
				var copy: RefCounted = load(NOTE_SCRIPT).from_data(note.to_data())
				copy.fight = f
				notes.append(copy)
		data.append({"number": i + 1, "closed": true, "fights": climbs[i].size(), "notes": notes})
		ages.append(climbs.size() - 1 - i)
	var found := {}
	for finding: RefCounted in load("res://scripts/tower/habit_judge.gd").judge(data, ages, load(LIST), load("res://data/tower/proof_rules.tres")):
		found[String(finding.id)] = finding
	return found


func _answers(answer: StringName, count: int, question: StringName = &"danger", possible: Array = [], situation: Dictionary = {}) -> Array:
	var notes := []
	for i in count:
		var note := _note(answer, possible if possible else ANSWERS[question], situation)
		note.question = question
		notes.append(note)
	return notes


func _repeat(what: Array, count: int) -> Array:
	var all := []
	for i in count:
		all.append(what)
	return all
