class_name HabitJudge
extends RefCounted
## Finds the known habits in the notes of closed climbs. Every fight has one vote, so a long
## fight proves no more than a short one, and older climbs count less.
## Safe in a background thread: only plain data, no nodes, no autoloads, nothing translated.


## All habits of `list`, proven or not, strongest first. `ages` belongs to `climbs`
## (TowerMemory.age_of). Never pass the climb being played.
static func judge(climbs: Array[Dictionary], ages: Array[int], list: HabitList, rules: ProofRules) -> Array[TowerFinding]:
	var findings: Array[TowerFinding] = []
	for habit in list.habits:
		findings.append(_judge_habit(climbs, ages, habit, rules))
	_settle_opposites(findings, list)
	findings.sort_custom(_is_stronger)
	return findings


## One entry for every fight with notes that count for this choice: {"climb": number,
## "fight": int, "notes": the ones that count, "matching": how many of them have one of
## `answers`, "weight": float}. `needs` are answers that must have been possible too.
static func fight_shares(climbs: Array[Dictionary], ages: Array[int], question: StringName,
		answers: Array[StringName], needs: Array[StringName], rules: ProofRules) -> Array[Dictionary]:
	var fights: Array[Dictionary] = []
	for i in climbs.size():
		var by_number: Dictionary[int, Dictionary] = {}
		for note: MomentNote in climbs[i]["notes"]:
			if note.question != question or not _counts(note, answers, needs):
				continue
			if not by_number.has(note.fight):
				var notes: Array[MomentNote] = []
				by_number[note.fight] = {"climb": climbs[i]["number"], "fight": note.fight, "notes": notes, "matching": 0}
			by_number[note.fight]["notes"].append(note)
			by_number[note.fight]["matching"] += int(note.answer in answers)
		for fight: Dictionary in by_number.values():
			fight["weight"] = fight_weight(ages[i], fight["notes"].size(), rules)
			fights.append(fight)
	return fights


## The vote of a fight with `counted` notes, in a climb of this age.
static func fight_weight(age: int, counted: int, rules: ProofRules) -> float:
	return pow(rules.age_weight, age) * minf(float(counted) / rules.full_fight_notes, 1.0)


## The average over fights from fight_shares(). 0 without any.
static func share_of(fights: Array[Dictionary]) -> float:
	var sum: float = 0.0
	var weights: float = 0.0
	for fight in fights:
		sum += fight["weight"] * fight["matching"] / fight["notes"].size()
		weights += fight["weight"]
	return sum / weights if weights > 0.0 else 0.0


## Only real choices count, and not reacting is none.
static func _counts(note: MomentNote, answers: Array[StringName], needs: Array[StringName]) -> bool:
	if note.answer == &"none":
		return false
	for need in needs:
		if not need in note.possible:
			return false
	return note.is_choice_for(answers)


static func _judge_habit(climbs: Array[Dictionary], ages: Array[int], habit: HabitData, rules: ProofRules) -> TowerFinding:
	var fights := fight_shares(climbs, ages, habit.question, habit.answers, habit.needs, rules)
	var finding := TowerFinding.new()
	finding.id = habit.id
	finding.share = share_of(fights)
	finding.strength = clampf((finding.share - habit.begin) / (habit.full - habit.begin), 0.0, 1.0)
	finding.fights = fights.size()
	var numbers: Dictionary[int, bool] = {}
	for fight in fights:
		finding.notes += fight["notes"].size()
		numbers[fight["climb"]] = true
	finding.climbs = numbers.size()
	finding.data = {"gear": _common_gear(fights, habit.gear)}
	var missing: PackedStringArray = []
	if finding.notes < rules.min_notes:
		missing.append("only %d of %d notes" % [finding.notes, rules.min_notes])
	if finding.fights < rules.min_fights:
		missing.append("only %d of %d fights" % [finding.fights, rules.min_fights])
	if finding.strength <= 0.0:
		missing.append("share %.2f is not above %.2f" % [finding.share, habit.begin])
	finding.reason = ", ".join(missing)
	finding.proven = missing.is_empty()
	return finding


## The gun and the watch that all the proof comes from, `first` at the front.
static func _common_gear(fights: Array[Dictionary], first: StringName) -> Dictionary:
	var gear: Dictionary = {}
	for piece: StringName in ([&"worn", &"gun"] if first == &"worn" else [&"gun", &"worn"]):
		var found: Dictionary[StringName, bool] = {}
		for fight in fights:
			for note: MomentNote in fight["notes"]:
				found[note.situation.get(piece, &"")] = true
		if found.size() == 1 and not found.has(&""):
			gear[String(piece)] = String(found.keys()[0])
	return gear


## Two opposites can both be proven, e.g. when they weren't possible in the same moments. Then
## the stronger one stays; if they are equal, neither is a habit.
static func _settle_opposites(findings: Array[TowerFinding], list: HabitList) -> void:
	var proven: Dictionary[StringName, float] = {}
	for finding in findings:
		if finding.proven:
			proven[finding.id] = finding.strength
	for finding in findings:
		var opposite := list.find(finding.id).opposite
		if finding.proven and proven.has(opposite) and proven[opposite] >= finding.strength:
			finding.proven = false
			finding.reason = "the opposite is at least as strong: %s" % opposite


## With the same strength, the one with more proof.
static func _is_stronger(a: TowerFinding, b: TowerFinding) -> bool:
	if a.strength != b.strength:
		return a.strength > b.strength
	if a.fights != b.fights:
		return a.fights > b.fights
	return String(a.id) < String(b.id)
