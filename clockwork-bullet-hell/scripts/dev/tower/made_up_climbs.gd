extends RefCounted
## For the dev tests of personal patterns: climbs with made-up notes. Every fight leans to some
## answers of its own, and what happens sticks for a while: health stays low, also in the next
## fights, the enemies become fewer, and every fourth fight is a boss. Change the fields first.

const NOTE_SCRIPT := "res://scripts/tower/moment_note.gd"
const ANSWERS := {&"danger": [&"through", &"away", &"walk", &"watch"], &"watch": [&"need", &"once", &"saved", &"between"],
	&"distance": [&"close", &"middle", &"far"], &"cover": [&"behind", &"open"], &"spot": [&"corner", &"wall", &"floor"]}

var climbs: int = 3
var fights: int = 12
## Notes per fight and question, from and to.
var notes := [6, 14]
var questions: Array = [&"danger"]
## 0: every fight is the same. 1: each has its favourites. Higher: nearly always the same answer.
var leaning: float = 1.0
## How much of its leaning a fight takes over from the one before, 0 to 1.
var mood: float = 0.0
## How often a piece of the situation changes from one note to the next.
var change: float = 0.15
## The hidden pattern: {question, answer, when: {piece: value}, inside: share, outside: share,
## climbs: only in these (optional)}.
var hidden := {}
## func(note, climb: int) before the answer is picked: changes `possible` or the situation.
var prepare: Callable
## func(note, climb: int) -> StringName: picks the answer instead.
var pick: Callable

var _rng := RandomNumberGenerator.new()
var _situation := {}


func _init(random_seed: int) -> void:
	_rng.seed = random_seed


## As TowerMemory passes them on: [climbs, ages].
func make() -> Array:
	var made: Array[Dictionary] = []
	var ages: Array[int] = []
	for c in climbs:
		var list := Array([], TYPE_OBJECT, &"RefCounted", load(NOTE_SCRIPT))
		var taste := {}
		_situation = {&"health": &"fine", &"wound": &"yes", &"gun": &"crossbow", &"worn": &"orrery"}
		for f in fights:
			_begin_fight(f, taste)
			var count := {}
			for question: StringName in questions:
				count[question] = _rng.randi_range(notes[0], notes[1])
			var most: int = count.values().max()
			for i in most:
				_go_on(i, most)
				for question: StringName in questions:
					if i < count[question]:
						list.append(_note(question, c, f, taste[question]))
		made.append({"number": c + 1, "closed": true, "fights": fights, "notes": list})
		ages.append(climbs - 1 - c)
	return [made, ages]


func _begin_fight(f: int, taste: Dictionary) -> void:
	for question: StringName in questions:
		var fresh := PackedFloat32Array(ANSWERS[question].map(func(_a: StringName) -> float: return _rng.randfn() * 1.5 * leaning))
		if taste.has(question):
			for a in fresh.size():
				fresh[a] = mood * taste[question][a] + sqrt(1.0 - mood * mood) * fresh[a]
		taste[question] = fresh
	_situation[&"against"] = &"boss" if f % 4 == 3 else &"room"
	_situation[&"bullets"] = &"many" if _rng.randf() < 0.4 else &"few"
	if _rng.randf() < 0.3:
		_situation[&"health"] = &"low" if _rng.randf() < 0.4 else &"fine"


func _go_on(i: int, count: int) -> void:
	_situation[&"fight"] = &"start" if i < 2 else &"running"
	_situation[&"enemies"] = &"many" if i < count * 0.35 else (&"few" if i < count * 0.75 else &"one")
	if _rng.randf() < change:
		_situation[&"health"] = &"low" if _rng.randf() < 0.4 else &"fine"
	if _rng.randf() < change:
		_situation[&"bullets"] = &"many" if _rng.randf() < 0.4 else &"few"
	if _rng.randf() < change:
		_situation[&"wound"] = &"yes" if _rng.randf() < 0.5 else &"no"


func _note(question: StringName, climb: int, fight: int, taste: PackedFloat32Array) -> RefCounted:
	var note: RefCounted = load(NOTE_SCRIPT).new()
	note.question = question
	note.possible.assign(ANSWERS[question])
	note.situation.assign(_situation)
	note.fight = fight
	if prepare:
		prepare.call(note, climb)
	if pick:
		note.answer = pick.call(note, climb)
		return note
	var weights := PackedFloat32Array()
	for a in ANSWERS[question].size():
		weights.append(exp(taste[a]) if ANSWERS[question][a] in note.possible else 0.0)
	if hidden and hidden.question == question and climb in hidden.get("climbs", range(climbs)):
		var target: int = ANSWERS[question].find(hidden.answer)
		var inside: bool = hidden.when.keys().all(func(piece: StringName) -> bool: return note.situation[piece] == hidden.when[piece])
		var share: float = clampf((hidden.inside if inside else hidden.outside) + taste[target] * 0.07, 0.02, 0.98)
		if _rng.randf() < share:
			note.answer = hidden.answer
			return note
		weights[target] = 0.0
	note.answer = ANSWERS[question][_rng.rand_weighted(weights)]
	return note


func chance() -> float:
	return _rng.randf()
