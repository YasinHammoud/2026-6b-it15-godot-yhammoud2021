extends "res://scripts/dev/tower/notes_test_base.gd"
## Dev test (not part of the game): personal patterns in made-up climbs (made_up_climbs.gd).
## Hidden ones have to be found, and notes without any must hardly ever give one.
##   godot --headless --path . -s res://scripts/dev/tower/pattern_test.gd
## `-- --part n` runs only part 1 to 4, for 4 processes at once. The words are in
## pattern_words_test.gd, the background thread is in thinking_test.gd. Exit code 1 when a
## check fails.

const MADE := preload("res://scripts/dev/tower/made_up_climbs.gd")
const RULES := "res://data/tower/proof_rules.tres"
const LUCK_SETS := 200
## Of that many sets: 5 percent.
const MOST_LUCKY := 10
const LOW := {&"health": &"low"}
const LOW_BOSS := {&"against": &"boss", &"health": &"low"}

var _rng := RandomNumberGenerator.new()


func _run() -> void:
	if not ResourceLoader.exists("res://scripts/tower/pattern_search.gd"):
		_check("the tower looks for patterns", false)
		return
	var args := OS.get_cmdline_user_args()
	var part: int = args[1].to_int() if args.size() > 1 and args[0] == "--part" else 0
	if part in [0, 1]:
		_check_hidden()
		_check_rejected()
	if part in [0, 2]:
		_check_options()
		_check_old_proof()
		_check_no_reaction()
		_check_drift()
		_check_names()
		_check_luck("3 climbs of 12 fights", {})
	if part in [0, 3]:
		_check_luck("all five questions", {questions = MADE.ANSWERS.keys()}, 600)
		_check_luck("strong leanings", {leaning = 3.0})
		_check_luck("fights of 60 to 120 notes", {notes = [60, 120]})
		_check_luck("each fight leans like the last one", {mood = 0.9})
		_check_luck("the same, and the situation hardly changes", {mood = 0.9, leaning = 2.0, change = 0.03})
		_check_luck("both for many fights, 4 climbs", {climbs = 4, mood = 0.97, leaning = 3.0, change = 0.01})
	if part in [0, 4]:
		_check_luck("2 climbs of 6 fights", {climbs = 2, fights = 6})
		_check_luck("2 climbs of 4 fights, strong leanings", {climbs = 2, fights = 4, leaning = 3.0})
		_check_luck("8 climbs, strong leanings", {climbs = 8, leaning = 2.0})
		_check_luck("fights of 1 to 40 notes", {notes = [1, 40]})
		_check_door()
		_check_enemies()


func _check_hidden() -> void:
	_check_found("low health -> watch, 90 instead of 30 percent", 50, 45, {hidden = _hidden(LOW)}, "danger:watch:health=low")
	_check_found("low health in a boss fight -> watch, 8 climbs", 50, 45, {climbs = 8, hidden = _hidden(LOW_BOSS)}, "danger:watch:against=boss,health=low")
	_check_found("among all five questions", 50, 45, {questions = MADE.ANSWERS.keys(), hidden = _hidden(LOW)}, "danger:watch:health=low")
	_check_found("boss fight -> watch, 80 instead of 20 percent", 50, 45, {hidden = {question = &"danger", answer = &"watch",
		when = {&"against": &"boss"}, inside = 0.8, outside = 0.2}}, "danger:watch:against=boss")
	_check_found("fights of 60 to 120 notes", 20, 18, {notes = [60, 120], hidden = _hidden(LOW)}, "danger:watch:health=low")
	_check_found("low health -> far away", 50, 45, {questions = MADE.ANSWERS.keys(),
		hidden = {question = &"distance", answer = &"far", when = LOW, inside = 0.8, outside = 0.2}}, "distance:far:health=low")
	_check_corner()


## What isn't a pattern, or isn't one the tower may name.
func _check_rejected() -> void:
	var all := {hidden = {question = &"danger", answer = &"watch", when = {}, inside = 0.85, outside = 0.85}}
	_check_none("a strong habit in every situation", all)
	_check_none("always the same answer", {pick = func(_note: RefCounted, _climb: int) -> StringName: return &"watch"})
	var healthy := func(note: RefCounted, climb: int) -> void:
		if climb != 2:
			note.situation[&"health"] = &"fine"
	_check_reason("low health only in one climb", {hidden = _hidden(LOW), prepare = healthy}, "1 of 2 climbs")
	for only in 3:
		var hidden := _hidden(LOW)
		hidden.climbs = [only]
		_check_reason("the pattern only in climb %d" % (only + 1), {hidden = hidden}, "")
	var other_gun := func(note: RefCounted, climb: int) -> void:
		note.situation[&"gun"] = [&"crossbow", &"encore", &"brass_pistol"][climb]
	var by_gun := func(note: RefCounted, climb: int) -> StringName:
		return note.possible[climb % note.possible.size()] if _rng.randf() < 0.9 else _any(note.possible)
	_check_none("only the gun differs", {questions = MADE.ANSWERS.keys(), prepare = other_gun, pick = by_gun})
	_check_habits()


## A habit is no news in a single situation, unless it is much stronger there.
func _check_habits() -> void:
	var fields := {hidden = {question = &"danger", answer = &"watch", when = LOW, inside = 0.95, outside = 0.5}}
	var repeated: int = 0
	var news: int = 0
	for i in 20:
		var made: Array = _made(i, fields)
		var habits := _habits(made)
		var habit: RefCounted = habits.filter(func(f: RefCounted) -> bool: return f.id == &"saved_by_watch")[0]
		habit.proven = true
		habit.share = 0.9
		repeated += int(_proven(_search(made, i, habits)).any(func(id: String) -> bool: return id.begins_with("danger:watch")))
		habit.share = 0.6
		news += int("danger:watch:health=low" in _proven(_search(made, i, habits)))
	_check("9 of 10 anyway: a pattern of 9 to 10 repeats it (%d of 20 named)" % repeated, repeated == 0)
	_check("6 of 10 anyway: it is news (%d of 20 named)" % news, news >= 18)


## Another share is no other choice when other answers were possible, or the watch was free.
func _check_options() -> void:
	var no_watch := func(note: RefCounted, _climb: int) -> void:
		if note.situation[&"health"] == &"low" and _rng.randf() < 0.9:
			note.possible.erase(&"watch")
	var loves_watch := func(note: RefCounted, _climb: int) -> StringName:
		return &"watch" if &"watch" in note.possible and _rng.randf() < 0.8 else &"walk"
	_check_options_for("low health: the watch can't be used", {prepare = no_watch, pick = loves_watch}, LOW)
	var no_dash := func(note: RefCounted, _climb: int) -> void:
		if note.situation[&"bullets"] == &"many" and _rng.randf() < 0.9:
			note.possible.erase(&"through")
			note.possible.erase(&"away")
	var loves_dash := func(note: RefCounted, _climb: int) -> StringName:
		return &"through" if &"through" in note.possible and _rng.randf() < 0.8 else &"walk"
	_check_options_for("many bullets: no dash is ready", {prepare = no_dash, pick = loves_dash}, {&"bullets": &"many"})
	var wound_boss := func(note: RefCounted, _climb: int) -> void:
		note.situation[&"wound"] = &"yes" if _rng.randf() < (0.9 if note.situation[&"against"] == &"boss" else 0.1) else &"no"
	var if_free := func(note: RefCounted, _climb: int) -> StringName:
		return &"watch" if _rng.randf() < (0.8 if note.situation[&"wound"] == &"yes" else 0.1) else _any(note.possible, &"watch")
	_check_options_for("boss fights: the watch is wound", {prepare = wound_boss, pick = if_free}, {&"against": &"boss"})


func _check_options_for(what: String, fields: Dictionary, when: Dictionary) -> void:
	var named := {}
	var most: float = 0.0
	for i in 50:
		var made := _made(i, fields)
		most = maxf(most, _plain_difference(made[0], when))
		for id: String in _proven(_search(made, i)):
			named[id] = named.get(id, 0) + 1
	_check("%s (plain shares differ by up to %.2f): %s named in 50 sets" % [what, most, named], most > 0.3
		and named.values().all(func(count: int) -> bool: return count <= 2))


## 5 old fights that say no and 1 fresh one that says yes prove nothing.
func _check_old_proof() -> void:
	var once_low := func(note: RefCounted, climb: int) -> void:
		note.situation[&"health"] = &"low" if climb == 0 or climb == 7 and note.fight == 0 else &"fine"
	var new_way := func(note: RefCounted, climb: int) -> StringName:
		return &"watch" if note.situation[&"health"] == &"low" and climb == 7 else &"walk"
	var made := _made(1, {climbs = 8, fights = 5, prepare = once_low, pick = new_way})
	var found := _search(made, 1)
	var pattern: Array = found.filter(func(f: RefCounted) -> bool: return f.id == &"danger:watch:health=low")
	_check("5 old fights against 1 fresh one: %s" % (pattern[0].reason if pattern else "not even looked at"), _proven(found).is_empty())


## Being hit counts against walking out, and only against that. Drifting out of the way is no
## answer of its own, but a moment without the others.
func _check_no_reaction() -> void:
	var freezes := func(note: RefCounted, _climb: int) -> StringName:
		if note.situation[&"bullets"] == &"many" and _rng.randf() < 0.6:
			return &"none"
		return &"walk" if _rng.randf() < (0.95 if note.situation[&"bullets"] == &"many" else 0.4) else &"through"
	var drifts := func(note: RefCounted, _climb: int) -> StringName:
		if note.situation[&"health"] == &"low" and _rng.randf() < 0.6:
			return &"drift"
		return &"watch" if _rng.randf() < 0.8 else &"through"
	var walks: int = 0
	var dashes: int = 0
	var right: int = 0
	var drifting: int = 0
	for i in 20:
		var made := _made(i, {pick = freezes})
		var ids := _proven(_search(made, i, _no_habits(made)))
		walks += int(ids.any(func(id: String) -> bool: return id.begins_with("danger:walk") and "bullets=many" in id))
		dashes += int("danger:through:bullets=few" in ids)
		made = _made(i, {pick = drifts})
		for finding in _search(made, i, _no_habits(made)):
			drifting += int("drift" in finding.id or "none" in finding.id)
			if finding.id == &"danger:watch:health=fine" and finding.proven:
				right += int(absf(finding.share - 0.8) < 0.1 and absf(finding.other_share - 0.32) < 0.15)
	_check("hit by 6 of 10 when there are many bullets: walks out of the rest (named %d of 20), dashes less (%d of 20)" % [walks, dashes],
		walks <= 1 and dashes >= 18)  # one can be luck, as everywhere
	_check("drifts when health is low: uses the watch when it is fine (%d of 20), drifting is never named" % right, right >= 18 and drifting == 0)


## "Back to the wall" counts corners too, but it doesn't say that they are only used against bosses.
func _check_corner() -> void:
	var walls := func(note: RefCounted, _climb: int) -> StringName:
		if _rng.randf() < (0.65 if note.situation[&"against"] == &"boss" else 0.1):
			return &"corner"
		return &"wall" if _rng.randf() < 0.8 else &"floor"
	var hit: int = 0
	var habits: int = 0
	for i in 50:
		var made := _made(i, {questions = [&"spot"], pick = walls})
		var known := _habits(made)
		habits += int(known.any(func(f: RefCounted) -> bool: return f.id == &"along_walls" and f.proven))
		hit += int("spot:corner:against=boss" in _proven(_search(made, i, known)))
	_check("boss -> corner, 65 instead of 10 percent: found in %d of 50 sets (back to the wall is a habit in %d)" % [hit, habits], hit >= 45 and habits >= 45)


## In the second half of every climb health is low, and the watch is used more and more, whatever
## the health is: that is no health pattern. A real one is still found then.
func _check_drift() -> void:
	var falls := func(note: RefCounted, _climb: int) -> void:
		note.situation[&"health"] = &"low" if _rng.randf() < (0.95 if note.fight > 5 else 0.05) else &"fine"
	var drifts := func(note: RefCounted, _climb: int) -> StringName:
		return &"watch" if _rng.randf() < 0.05 + 0.9 * note.fight / 11.0 else _any(note.possible, &"watch")
	var really := func(note: RefCounted, _climb: int) -> StringName:
		var share: float = 0.5 if note.situation[&"health"] == &"low" else 0.0
		return &"watch" if _rng.randf() < 0.1 + share + 0.3 * note.fight / 11.0 else _any(note.possible, &"watch")
	var named: int = 0
	var found: int = 0
	for i in 50:
		var made := _made(i, {prepare = falls, pick = drifts})
		named += int(_proven(_search(made, i, _no_habits(made))).any(func(id: String) -> bool: return "health" in id))
		made = _made(i, {prepare = falls, pick = really})
		found += int("danger:watch:health=low" in _proven(_search(made, i, _no_habits(made))))
	_check("the watch more and more in every climb, while health falls: named %d of 50, a real one on top found %d of 50" % [named, found], named <= 5 and found >= 40)


## A pattern may only go because of another one that stays, and none is said in two ways.
func _check_names() -> void:
	var gone: Array[String] = []
	var twice: int = 0
	for i in 150:
		var made := _made(i, {climbs = 8, notes = [3, 20], prepare = _alone_boss, hidden = {question = &"danger", answer = &"through",
			when = {&"against": &"boss"}, inside = 0.75, outside = 0.35}})
		var found := _search(made, i)
		var ids := _proven(found)
		for finding in found:
			for text: String in ["it is really ", " explains it"]:
				if text in finding.reason:
					var other: String = finding.reason.get_slice(text, 1) if text.begins_with("it") else finding.reason.get_slice(text, 0)
					if not ids.any(func(id: String) -> bool: return id.ends_with(":" + other)):
						gone.append("%d %s: %s" % [i, finding.id, finding.reason])
			if "&" in finding.reason:
				gone.append(finding.reason)
		twice += int("danger:through:against=boss" in ids and "danger:through:fight=start,enemies=one" in ids)
	_check("whatever takes the place of a pattern stays %s" % [gone.slice(0, 3)], gone.is_empty())
	_check("a boss is not named a second time as a start with one enemy (%d of 150)" % twice, twice == 0)


## Only a boss is alone from the start.
func _alone_boss(note: RefCounted, _climb: int) -> void:
	if note.situation[&"against"] == &"boss":
		note.situation[&"enemies"] = &"one"
	elif note.situation[&"fight"] == &"start":
		note.situation[&"enemies"] = &"many"


## At the start they stand at the door, whatever they like; afterwards they like nothing.
func _check_door() -> void:
	var at_door := func(note: RefCounted, _climb: int) -> StringName:
		if note.situation[&"fight"] == &"start" and _rng.randf() < 0.8:
			return &"wall" if note.question == &"spot" else (&"far" if note.question == &"distance" else &"open")
		return _any(note.possible)
	_check_luck("standing at the door first", {questions = [&"spot", &"distance", &"cover"], notes = [3, 8], pick = at_door})


## The nearest of many enemies is closer than a single one, and bosses keep another distance.
func _check_enemies() -> void:
	var by_enemies := func(note: RefCounted, _climb: int) -> StringName:
		var far: float = 0.85 if note.situation[&"against"] == &"boss" else (0.7 if note.situation[&"enemies"] == &"one" else 0.25)
		return &"far" if _rng.randf() < far else _any(note.possible, &"far")
	_check_luck("the enemies decide the distance", {questions = [&"distance"], pick = by_enemies})


func _check_luck(what: String, fields: Dictionary, sets: int = LUCK_SETS) -> void:
	var lucky: int = 0
	var named := {}
	for i in sets:
		var ids := _proven(_search(_made(1000 + i, fields), i))
		lucky += int(not ids.is_empty())
		for id: String in ids:
			named[id] = true
	_check("nothing hidden, %s: a pattern in %d of %d sets %s" % [what, lucky, sets, named.keys()], lucky * LUCK_SETS <= MOST_LUCKY * sets)


func _check_found(what: String, sets: int, least: int, fields: Dictionary, id: String) -> void:
	var hit: int = 0
	var others: int = 0
	for i in sets:
		var ids := _proven(_search(_made(i, fields), i))
		hit += int(id in ids)
		others += int(ids.any(func(other: String) -> bool: return other != id))
	_check("%s: found in %d of %d sets, something else in %d" % [what, hit, sets, others], hit >= least and others * 10 <= sets)


func _check_none(what: String, fields: Dictionary) -> void:
	var named := {}
	for i in 20:
		for id: String in _proven(_search(_made(i, fields), i)):
			named[id] = true
	_check("%s: no pattern %s" % [what, named.keys()], named.is_empty())


## "danger:watch:health=low" is judged and never proven.
func _check_reason(what: String, fields: Dictionary, text: String) -> void:
	var reasons := {}
	for i in 20:
		for finding in _search(_made(i, fields), i):
			if finding.id == &"danger:watch:health=low":
				reasons["PROVEN" if finding.proven else finding.reason.get_slice(":", 0)] = finding.reason
	_check("%s: %s" % [what, reasons.values().slice(0, 4)], not reasons.is_empty() and not reasons.has("PROVEN")
		and reasons.values().all(func(reason: String) -> bool: return text.is_empty() or text in reason))


func _hidden(when: Dictionary) -> Dictionary:
	return {question = &"danger", answer = &"watch", when = when, inside = 0.9, outside = 0.3}


func _any(possible: Array, but: StringName = &"") -> StringName:
	var left := possible.filter(func(answer: StringName) -> bool: return answer != but)
	return left[_rng.randi() % left.size()]


## The biggest difference of a danger answer without looking at what was possible.
func _plain_difference(climbs: Array, when: Dictionary) -> float:
	var count := [{}, {}]
	var sum := [0.0, 0.0]
	for climb: Dictionary in climbs:
		for note: RefCounted in climb.notes:
			var side := int(when.keys().all(func(piece: StringName) -> bool: return note.situation[piece] == when[piece]))
			count[side][note.answer] = count[side].get(note.answer, 0) + 1
			sum[side] += 1.0
	var most: float = 0.0
	for answer: StringName in MADE.ANSWERS[&"danger"]:
		most = maxf(most, count[1].get(answer, 0) / sum[1] - count[0].get(answer, 0) / sum[0])
	return most


## The same number always gives the same notes.
func _made(number: int, fields: Dictionary) -> Array:
	_rng.seed = number
	var made: RefCounted = MADE.new(number)
	for field: String in fields:
		made.set(field, fields[field])
	return made.make()


func _habits(made: Array) -> Array:
	return load("res://scripts/tower/habit_judge.gd").judge(made[0], made[1], load("res://data/tower/habit_list.tres"), load(RULES))


## As if none of them were one, to look at the shares alone.
func _no_habits(made: Array) -> Array:
	var habits := _habits(made)
	for habit: RefCounted in habits:
		habit.proven = false
	return habits


func _search(made: Array, random_seed: int, habits: Array = _habits(made)) -> Array:
	return load("res://scripts/tower/pattern_search.gd").search(made[0], made[1], habits, load(RULES), random_seed)


func _proven(found: Array) -> Array:
	return found.filter(func(f: RefCounted) -> bool: return f.proven).map(func(f: RefCounted) -> String: return f.id)
