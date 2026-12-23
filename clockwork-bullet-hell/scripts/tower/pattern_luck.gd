class_name PatternLuck
extends RefCounted
## How clearly each answer belongs to each situation, and how clear the clearest one looks by
## luck alone. For that the notes are shuffled many times: every fight gets the situations of
## another fight of the same climb, moved on by a random number of notes. So notes of one fight
## stay alike in their answers and in their situations, and what differs between climbs (gun,
## watch, a changed style) stays too; only the connection between the two is gone.

const TOO_FEW: String = "too few notes"

## Per situation and answer: how clear, as the surprise of its notes compared with the copies:
## how many standard deviations it lies above their average.
var clear: PackedVector4Array = []
## Per situation and answer: 1 if there is enough proof on both sides to try it.
var enough: PackedVector4Array = []
## The highest number of each copy where there is enough.
var bests: PackedFloat64Array = []


## Null if stopped.
static func test(table: NoteTable, rules: ProofRules, rng: RandomNumberGenerator, is_stopped: Callable) -> PatternLuck:
	var copies := rules.shuffles
	var shuffled: Array[PackedVector4Array] = []
	for i in copies:
		if is_stopped.call():
			return null
		shuffled.append(_shuffled(table, rng))
	var luck := PatternLuck.new()
	luck.enough = _enough_notes(table, rules)
	luck.clear = _real(table)
	luck.bests.resize(copies)
	for s in luck.clear.size():
		var average := Vector4.ZERO
		for copy in shuffled:
			average += copy[s] / copies
		var squares := Vector4.ZERO
		for copy in shuffled:
			squares += (copy[s] - average) * (copy[s] - average)
		var scale := Vector4.ZERO
		for a in 4:
			if squares[a] > 1e-9:
				scale[a] = 1.0 / sqrt(squares[a] / maxi(copies - 1, 1))
		luck.clear[s] = (luck.clear[s] - average) * scale
		scale *= luck.enough[s]
		for i in copies:
			var row := (shuffled[i][s] - average) * scale
			luck.bests[i] = maxf(luck.bests[i], row[row.max_axis_index()])
	return luck


## What the player does more often there than otherwise.
func candidates(table: NoteTable) -> Array[PatternCandidate]:
	var found: Array[PatternCandidate] = []
	for s in clear.size():
		for a in table.answers.size():
			if clear[s][a] > 0.0:
				found.append(PatternCandidate.new(table, s, a, clear[s][a]))
				if enough[s][a] == 0.0:
					found[-1].reason = TOO_FEW
	return found


## Plain counts, as in PatternCandidate.missing_proof(), which looks closer.
static func _enough_notes(table: NoteTable, rules: ProofRules) -> PackedVector4Array:
	var enough: PackedVector4Array = []
	for s in table.situations.size():
		var notes: Array[Vector4] = [Vector4.ZERO, Vector4.ZERO]
		var fights: Array[Vector4] = [Vector4.ZERO, Vector4.ZERO]
		var climbs: Array[Vector4] = [Vector4.ZERO, Vector4.ZERO]
		var inside := table.cells_inside(s)
		for c in table.climbs.size() - 1:
			var in_climb: Array[Vector4] = [Vector4.ZERO, Vector4.ZERO]
			for f in range(table.climbs[c], table.climbs[c + 1]):
				var in_fight: Array[Vector4] = [Vector4.ZERO, Vector4.ZERO]
				for i in range(table.fights[f], table.fights[f + 1]):
					in_fight[inside[table.cells[i]]] += table.choices[i]
				for side in 2:
					notes[side] += in_fight[side]
					fights[side] += in_fight[side].min(Vector4.ONE)
					in_climb[side] += in_fight[side]
			for side in 2:
				climbs[side] += in_climb[side].min(Vector4.ONE)
		var fine := Vector4.ZERO
		for a in table.answers.size():
			var ok := true
			for side in 2:
				ok = ok and notes[side][a] >= rules.pattern_notes and fights[side][a] >= rules.pattern_fights and climbs[side][a] >= rules.pattern_climbs
			fine[a] = float(ok)
		enough.append(fine)
	return enough


## Per situation and answer: the surprises of its notes added up. Fight f gets the situations
## of fight donors[f], beginning with its note number turns[f].
static func _surprises(table: NoteTable, donors: PackedInt32Array, turns: PackedInt32Array) -> PackedVector4Array:
	var in_cell: PackedVector4Array = []
	in_cell.resize(table.cell_situations.size())
	# Local names: a member costs more time, and this runs for every note of every copy.
	var surprise := table.surprise
	var cells := table.cells
	var fights := table.fights
	for f in donors.size():
		var donor := fights[donors[f]]
		var donor_size := fights[donors[f] + 1] - donor
		var turn := turns[f]
		for i in range(fights[f], fights[f + 1]):
			in_cell[cells[donor + turn % donor_size]] += surprise[i]
			turn += 1
	var sums: PackedVector4Array = []
	sums.resize(table.situations.size())
	for cell in in_cell.size():
		for situation in table.cell_situations[cell]:
			sums[situation] += in_cell[cell]
	return sums


static func _real(table: NoteTable) -> PackedVector4Array:
	var turns: PackedInt32Array = []
	turns.resize(table.fight_ages.size())
	return _surprises(table, PackedInt32Array(range(turns.size())), turns)


static func _shuffled(table: NoteTable, rng: RandomNumberGenerator) -> PackedVector4Array:
	var donors: PackedInt32Array = []
	var turns: PackedInt32Array = []
	for c in table.climbs.size() - 1:
		var order: Array = range(table.climbs[c], table.climbs[c + 1])
		while not order.is_empty():
			donors.append(order.pop_at(rng.randi() % order.size()))
			turns.append(rng.randi() % 1024)
	return _surprises(table, donors, turns)
