class_name PatternCandidate
extends RefCounted
## One answer in one situation, and what speaks against calling it a pattern (PatternSearch).

const HABITS: HabitList = preload("res://data/tower/habit_list.tres")

var table: NoteTable
var situation: int
var answer: int
## See PatternLuck.clear.
var clear: float
## Both from measure().
var proof: PatternProof
var difference: float = 0.0
## Empty while nothing speaks against it.
var reason: String = ""
## The one that is named in its place, or null.
var replaced_by: PatternCandidate


func _init(in_table: NoteTable, in_situation: int, with_answer: int, how_clear: float) -> void:
	table = in_table
	situation = in_situation
	answer = with_answer
	clear = how_clear


func measure(rules: ProofRules) -> void:
	proof = PatternProof.measure(table, situation, answer, rules)
	difference = proof.difference()


## Empty if it is a pattern. Whether luck could make it is not looked at here, nor whether it
## repeats another pattern.
func doubt(habits: Array[TowerFinding], rules: ProofRules) -> String:
	var missing := missing_proof(rules)
	if not missing.is_empty():
		return missing
	if difference < rules.pattern_difference:
		return "difference %.2f of %.2f" % [difference, rules.pattern_difference]
	for half in 2:
		var part := proof.difference(-1, half)
		if part < difference / 2.0:
			return "not in both halves: difference %.2f, in one half %.2f" % [difference, part]
	for climb in table.climbs.size() - 1:
		var part := proof.difference(climb)
		if part < difference / 2.0:
			return "only one climb shows it: difference %.2f, without that climb %.2f" % [difference, part]
	var nearby := proof.difference_nearby()
	if nearby < maxf(difference / 2.0, rules.pattern_nearby):
		return "it only changes in the course of the climbs: difference %.2f, at the same time %.2f" % [difference, nearby]
	for finding in habits:
		var habit := HABITS.find(finding.id)
		if finding.proven and habit and habit.question == table.question and table.answers[answer] in habit.answers:
			# A habit of several answers doesn't say how often each of them is given.
			var known := finding.share if habit.answers.size() == 1 else table.usual[answer]
			if proof.shares().y < known + rules.over_habit:
				return "a habit says that already: %s" % finding.id
	return ""


func missing_proof(rules: ProofRules) -> String:
	var missing: PackedStringArray = []
	for side in [PatternProof.INSIDE, PatternProof.OUTSIDE]:
		var where := "" if side == PatternProof.INSIDE else " otherwise"
		if proof.notes[side] < rules.pattern_notes:
			missing.append("only %d of %d notes%s" % [proof.notes[side], rules.pattern_notes, where])
		if proof.fights[side] < rules.pattern_fights:
			missing.append("only %d of %d fights%s" % [proof.fights[side], rules.pattern_fights, where])
		if proof.climbs[side] < rules.pattern_climbs:
			missing.append("only %d of %d climbs%s" % [proof.climbs[side], rules.pattern_climbs, where])
		if proof.effective[side] < rules.min_effective_fights:
			missing.append("too little recent proof%s: worth %.1f of %.1f fights" % [where, proof.effective[side], rules.min_effective_fights])
	return ", ".join(missing)


func pieces() -> Dictionary:
	return table.situations[situation]


## For the debug view and the id, e.g. "against=boss,health=low".
func situation_name() -> String:
	return name_of(pieces())


static func name_of(situation_pieces: Dictionary) -> String:
	var parts: PackedStringArray = []
	for piece: StringName in situation_pieces:
		parts.append("%s=%s" % [piece, situation_pieces[piece]])
	return ",".join(parts)


func to_finding(rules: ProofRules) -> TowerFinding:
	var made := TowerFinding.new()
	var when: Dictionary = {}
	for piece: StringName in pieces():
		when[String(piece)] = String(pieces()[piece])
	made.id = "%s:%s:%s" % [table.question, table.answers[answer], situation_name()]
	made.kind = &"pattern"
	made.share = proof.shares().y
	made.other_share = proof.shares().x
	made.strength = clampf(difference / rules.pattern_full, 0.0, 1.0)
	made.notes = proof.notes[PatternProof.INSIDE]
	made.fights = proof.fights[PatternProof.INSIDE]
	made.climbs = proof.climbs[PatternProof.INSIDE]
	made.reason = reason
	made.proven = reason.is_empty()
	made.data = {"question": String(table.question), "answer": String(table.answers[answer]), "when": when}
	return made
