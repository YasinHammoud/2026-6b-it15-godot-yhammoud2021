extends RefCounted
## For the dev tests of the report: made-up findings, with real sentences.

const FINDING := "res://scripts/tower/tower_finding.gd"


## Strongest first: five habits and two patterns.
func seven() -> Array:
	return [
		habit(&"dashes_through", 0.95, 0.84, {"gun": "crossbow"}),
		pattern("danger", "watch", {"health": "low"}, 0.9),
		habit(&"keeps_far", 0.8, 0.7),
		habit(&"saves_watch", 0.7, 0.8, {"worn": "tempo_regulator"}),
		pattern("spot", "corner", {"against": "boss", "enemies": "one"}, 0.6),
		habit(&"behind_cover", 0.5, 0.6),
		habit(&"along_walls", 0.4, 0.6),
	]


## The five of all possible ones for which `measure` gives the most.
func longest(measure: Callable) -> Array:
	var table: GDScript = load("res://scripts/tower/note_table.gd")
	var all: Array = []
	for each: Resource in load("res://data/tower/habit_list.tres").habits:
		for gear in _all_gear():
			all.append(habit(each.id, 0.9, 1.0, gear))
	for question: StringName in table.ANSWERS:
		var pieces: Array = table.PIECES.keys().filter(func(piece: StringName) -> bool: return not piece in table.LEFT_OUT.get(question, []))
		for when in _pairs(table.PIECES, pieces):
			for answer: StringName in table.ANSWERS[question]:
				all.append(pattern(question, answer, when, 0.9))
	all = all.map(func(finding: RefCounted) -> Array: return [measure.call(finding), finding])
	all.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	return all.slice(0, 5).map(func(pair: Array) -> RefCounted: return pair[1])


func habit(id: StringName, strength: float, share: float, gear: Dictionary = {}) -> RefCounted:
	return _made(id, &"habit", strength, share, {"gear": gear})


func pattern(question: String, answer: String, when: Dictionary, strength: float) -> RefCounted:
	var id := "%s:%s:%s" % [question, answer, ",".join(when.keys().map(func(piece: String) -> String: return "%s=%s" % [piece, when[piece]]))]
	return _made(id, &"pattern", strength, 0.9, {"question": question, "answer": answer, "when": when})


func _made(id: StringName, kind: StringName, strength: float, share: float, data: Dictionary) -> RefCounted:
	var finding: RefCounted = load(FINDING).new()
	finding.id = id
	finding.kind = kind
	finding.strength = strength
	finding.share = share
	finding.other_share = 0.3
	finding.notes = 148
	finding.fights = 36
	finding.climbs = 3
	finding.proven = true
	finding.data = data
	return finding


func _all_gear() -> Array[Dictionary]:
	var all: Array[Dictionary] = [{}]
	for piece: String in ["gun", "worn"]:
		for file in ResourceLoader.list_directory("res://data/guns" if piece == "gun" else "res://data/watches"):
			all.append({piece: file.get_basename()})
	return all


func _pairs(values: Dictionary, pieces: Array) -> Array[Dictionary]:
	var pairs: Array[Dictionary] = []
	for i in pieces.size():
		for j in range(i + 1, pieces.size()):
			for a: StringName in values[pieces[i]]:
				for b: StringName in values[pieces[j]]:
					pairs.append({String(pieces[i]): String(a), String(pieces[j]): String(b)})
	return pairs
