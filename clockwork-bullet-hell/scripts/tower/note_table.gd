class_name NoteTable
extends RefCounted
## All notes about one question as packed arrays, so that PatternSearch can go through them a
## hundred times. Notes stand fight by fight and in their order; the four numbers of a Vector4
## belong to the four answers (no question has more).

## Other answers (`drift`, or of another version) are never a pattern, but count as a moment in
## which these weren't given.
const ANSWERS: Dictionary[StringName, Array] = {
	&"danger": [&"through", &"away", &"walk", &"watch"],
	&"watch": [&"need", &"once", &"saved", &"between"],
	&"distance": [&"close", &"middle", &"far"],
	&"cover": [&"behind", &"open"],
	&"spot": [&"corner", &"wall", &"floor"],
}
## Not `gun` and `worn`: they only change between climbs, too seldom to prove anything.
const PIECES: Dictionary[StringName, Array] = {
	&"against": [&"boss", &"room"],
	&"fight": [&"start", &"running"],
	&"enemies": [&"one", &"few", &"many"],
	&"health": [&"low", &"fine"],
	&"wound": [&"yes", &"no"],
	&"bullets": [&"few", &"many"],
}
## Pieces that say something about the answer by themselves, whatever the player likes.
## watch: it is always wound; "need" means low health or danger, which many bullets are; and
## "saved" takes 8 s, so a fight never just started.
## distance: the nearest of many enemies is closer than a single one and shoots more bullets that
## are near, and bosses keep a distance of their own.
const LEFT_OUT: Dictionary[StringName, Array] = {
	&"danger": [&"wound"],
	&"watch": [&"health", &"wound", &"bullets", &"fight"],
	&"distance": [&"fight", &"against", &"enemies", &"bullets"],
	&"cover": [&"fight"],
	&"spot": [&"fight"],
}
## Pieces that change what an answer costs or how it comes about: notes are only compared with
## others where these are the same. For danger, a wound watch is free, an unwound one costs ticks.
const ALIKE: Dictionary[StringName, Array] = {
	&"danger": [&"wound"],
	&"distance": [&"against", &"enemies"],
}
## A fight starts at the door: in a wall, far from the enemies and with all of them alive. Where
## the player stands then is no choice, so these questions leave the start out.
const NOT_AT_START: Array[StringName] = [&"distance", &"cover", &"spot"]
## Not reacting is no choice. But it does count against this one, which doesn't show itself in
## any key pressed: "you walk out of 9 of 10 shots" must not leave out the ones that hit.
const COUNTS_NONE: StringName = &"walk"
const HITS: Array[Vector4] = [Vector4(1, 0, 0, 0), Vector4(0, 1, 0, 0), Vector4(0, 0, 1, 0), Vector4(0, 0, 0, 1), Vector4.ZERO]

var question: StringName
var answers: Array
## Every situation of one or two pieces, e.g. {health: low, against: boss}.
var situations: Array[Dictionary] = []
## Per note: the index of its answer (4: none of these), its kind of options, its cell.
var given: PackedByteArray = []
var options: PackedInt32Array = []
var cells: PackedInt32Array = []
## Per note and answer: how much more often than usual it was given, times the note's weight.
## "Usual" is the average of all notes with the same options, so only like is compared with like.
var surprise: PackedVector4Array = []
## Per note: 1 for each answer it says something about, because it was possible beside another.
var choices: PackedVector4Array = []
## With the same kind of options the same answers were possible, and the pieces of ALIKE are the
## same.
var option_kinds: int = 0
## Per cell (all pieces of a situation together): the situations it belongs to.
var cell_situations: Array[PackedInt32Array] = []
## The first note of each fight, and one more at the end; the first fight of each climb, too.
var fights: PackedInt32Array = [0]
var climbs: PackedInt32Array = [0]
## How often each answer was given of all times it was possible, whatever the situation.
var usual: Vector4
## Per fight, in which third of its climb it was: 0, 1 or 2.
var thirds: PackedByteArray = []
## Per fight, how much its climb counts, and the weight of each note for each answer.
var fight_ages: PackedFloat64Array = []
var note_weights: PackedVector4Array = []

var _situation_ids: Dictionary[String, int] = {}
var _cell_ids: Dictionary[String, int] = {}
var _option_ids: Dictionary[String, int] = {}


static func build(from: Array[Dictionary], ages: Array[int], about: StringName, rules: ProofRules) -> NoteTable:
	var table := NoteTable.new()
	table.question = about
	table.answers = ANSWERS[about]
	table._list_situations()
	for i in from.size():
		table._add_climb(from[i]["notes"], from[i]["fights"], pow(rules.age_weight, ages[i]))
	table._weigh(rules.full_fight_notes)
	return table


## Per cell 1 if it belongs to this situation.
func cells_inside(situation: int) -> PackedByteArray:
	var inside: PackedByteArray = []
	for list in cell_situations:
		inside.append(int(situation in list))
	return inside


func _list_situations() -> void:
	var singles: Array[Dictionary] = []
	for piece in PIECES:
		if not piece in LEFT_OUT[question]:
			for value: StringName in PIECES[piece]:
				singles.append({piece: value})
	situations.assign(singles)
	for i in singles.size():
		for j in range(i + 1, singles.size()):
			if singles[i].keys() != singles[j].keys():
				situations.append(singles[i].merged(singles[j]))
	for i in situations.size():
		_situation_ids[str(situations[i])] = i


func _add_climb(notes: Array, fight_count: int, age_weight: float) -> void:
	var by_fight: Dictionary[int, Array] = {}
	for note: MomentNote in notes:
		if question in NOT_AT_START and note.situation.get(&"fight") == &"start":
			continue
		if note.question == question and note.possible.size() > 1 and (note.answer != &"none" or COUNTS_NONE in answers):
			if not by_fight.has(note.fight):
				by_fight[note.fight] = []
			by_fight[note.fight].append(note)
	for number in by_fight:
		for note: MomentNote in by_fight[number]:
			var answer := answers.find(note.answer)
			given.append(answer if answer >= 0 else 4)
			options.append(_options_of(note))
			choices.append(_choices_of(note))
			cells.append(_cell_of(note))
		fights.append(given.size())
		fight_ages.append(age_weight)
		thirds.append(clampi(number * 3 / maxi(fight_count, 1), 0, 2))
	climbs.append(fight_ages.size())


func _choices_of(note: MomentNote) -> Vector4:
	var choice := Vector4.ZERO
	for i in answers.size():
		if answers[i] in note.possible and (note.answer != &"none" or answers[i] == COUNTS_NONE):
			choice[i] = 1.0
	return choice


func _options_of(note: MomentNote) -> int:
	var key: String = ""
	for piece: StringName in ALIKE.get(question, []):
		key += "%s " % note.situation.get(piece, &"")
	var known: int = 0
	for i in answers.size():
		if answers[i] in note.possible:
			key += str(i)
			known += 1
	key += "+%d" % (note.possible.size() - known)
	if not _option_ids.has(key):
		_option_ids[key] = option_kinds
		option_kinds += 1
	return _option_ids[key]


func _cell_of(note: MomentNote) -> int:
	var pieces: Array[Dictionary] = []
	for piece in PIECES:
		if note.situation.get(piece, &"") in PIECES[piece] and not piece in LEFT_OUT[question]:
			pieces.append({piece: note.situation[piece]})
	var key := str(pieces)
	if not _cell_ids.has(key):
		_cell_ids[key] = cell_situations.size()
		var inside: PackedInt32Array = []
		for i in pieces.size():
			inside.append(_situation_ids[str(pieces[i])])
			for j in range(i + 1, pieces.size()):
				inside.append(_situation_ids[str(pieces[i].merged(pieces[j]))])
		cell_situations.append(inside)
	return _cell_ids[key]


## Every fight has one vote, as for habits, shared by its notes.
func _weigh(full_fight_notes: int) -> void:
	var sums: PackedVector4Array = []
	var hits: PackedVector4Array = []
	sums.resize(option_kinds)
	hits.resize(option_kinds)
	for f in fight_ages.size():
		var counted := Vector4.ZERO
		for i in range(fights[f], fights[f + 1]):
			counted += choices[i]
		var weight := Vector4.ZERO
		for a in 4:
			weight[a] = fight_ages[f] / maxf(counted[a], full_fight_notes)
		note_weights.append(weight)
		for i in range(fights[f], fights[f + 1]):
			sums[options[i]] += weight * choices[i]
			hits[options[i]] += weight * choices[i] * HITS[given[i]]
	var all := Vector4.ZERO
	for kind in sums.size():
		usual += hits[kind]
		all += sums[kind]
	for a in 4:
		usual[a] = usual[a] / all[a] if all[a] > 0.0 else 0.0
	for kind in sums.size():
		for a in 4:
			hits[kind][a] = hits[kind][a] / sums[kind][a] if sums[kind][a] > 0.0 else 0.0
	for f in fight_ages.size():
		for i in range(fights[f], fights[f + 1]):
			surprise.append(note_weights[f] * choices[i] * (HITS[given[i]] - hits[options[i]]))
