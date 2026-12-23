class_name HabitJudge
extends RefCounted
## Finds the known habits in the notes of closed climbs. Every fight has one vote, so a long
## fight proves no more than a short one, and older climbs count less.
## A habit has to be more than chance, and sure enough: naming one the player doesn't have is
## worse than missing one.
## Safe in a background thread: only plain data, no nodes, no autoloads, nothing translated.

## Raise this when the same notes and numbers are judged in another way: then the tower thinks
## again about what it knew (KnowledgeFile). Changed numbers in a .tres are noticed anyway.
const VERSION: int = 5
## Sums of weights are off by about this much at most: that is no difference.
const ROUNDING: float = 1e-9


## All habits of `list`, proven or not, strongest first. `ages` belongs to `climbs`
## (TowerMemory.age_of). Never pass the climb being played. Stops early, with nothing, once
## `is_stopped` says so.
static func judge(climbs: Array[Dictionary], ages: Array[int], list: HabitList, rules: ProofRules,
		is_stopped: Callable = func() -> bool: return false) -> Array[TowerFinding]:
	var findings: Array[TowerFinding] = []
	for habit in list.habits:
		if is_stopped.call():
			return []
		findings.append(_judge_habit(climbs, ages, habit, rules))
	_settle_opposites(findings, list)
	findings.sort_custom(is_stronger)
	return findings


## One entry for every fight with notes that count for this choice: {"climb": number,
## "fight": int, "notes": the ones that count, "matching": how many of them have one of
## `answers`, "lucky": how many would have by chance, "weight": float}. `needs` are answers
## that must have been possible too. `with_hits`: not reacting counts as another choice.
static func fight_shares(climbs: Array[Dictionary], ages: Array[int], question: StringName,
		answers: Array[StringName], needs: Array[StringName], rules: ProofRules, with_hits: bool = false) -> Array[Dictionary]:
	var fights: Array[Dictionary] = []
	for i in climbs.size():
		var by_number: Dictionary[int, Dictionary] = {}
		for note: MomentNote in climbs[i]["notes"]:
			if note.question != question or not _counts(note, answers, needs, with_hits):
				continue
			if not by_number.has(note.fight):
				var notes: Array[MomentNote] = []
				by_number[note.fight] = {"climb": climbs[i]["number"], "fight": note.fight, "notes": notes, "matching": 0, "lucky": 0.0}
			by_number[note.fight]["notes"].append(note)
			by_number[note.fight]["matching"] += int(note.answer in answers)
			by_number[note.fight]["lucky"] += _chance(note, answers)
		for fight: Dictionary in by_number.values():
			fight["weight"] = fight_weight(ages[i], fight["notes"].size(), rules)
			fights.append(fight)
	return fights


## The vote of a fight with `counted` notes, in a climb of this age.
static func fight_weight(age: int, counted: int, rules: ProofRules) -> float:
	return pow(rules.age_weight, age) * minf(float(counted) / rules.full_fight_notes, 1.0)


## The average over fights from fight_shares(), of what they `count`: "matching" for the real
## share, "lucky" for the one by chance. 0 without any.
static func share_of(fights: Array[Dictionary], count: String = "matching") -> float:
	var sum: float = 0.0
	var weights: float = 0.0
	for fight in fights:
		sum += fight["weight"] * fight[count] / fight["notes"].size()
		weights += fight["weight"]
	return minf(sum / weights, 1.0) if weights > 0.0 else 0.0


## How many fights with the same weight would prove as much as these: one strong fight among
## very weak ones is hardly more than one.
static func effective_fights(fights: Array[Dictionary]) -> float:
	var weights: float = 0.0
	var squares: float = 0.0
	for fight in fights:
		weights += fight["weight"]
		squares += pow(fight["weight"], 2.0)
	return weights * weights / squares if squares > 0.0 else 0.0


## The standard error of `share`: how far it may be off, judging by how different the fights
## are. 1 with hardly more than one fight, which says nothing about that.
static func error_of(fights: Array[Dictionary], share: float) -> float:
	var effective := effective_fights(fights)
	if effective <= 1.0 + ROUNDING:
		return 1.0
	var sum: float = 0.0
	var weights: float = 0.0
	for fight in fights:
		var off: float = float(fight["matching"]) / fight["notes"].size() - share
		sum += pow(fight["weight"] * off, 2.0)
		weights += fight["weight"]
	return minf(sqrt(sum * effective / (effective - 1.0)) / weights, 1.0)


## Only real choices count. Not reacting is none, but `with_hits` it says that they didn't do it.
static func _counts(note: MomentNote, answers: Array[StringName], needs: Array[StringName], with_hits: bool) -> bool:
	if note.answer == &"none" and not with_hits:
		return false
	for need in needs:
		if not need in note.possible:
			return false
	return note.is_choice_for(answers)


## How likely a random pick from the possible answers is one of `answers`.
static func _chance(note: MomentNote, answers: Array[StringName]) -> float:
	var matching: int = 0
	for option in note.possible:
		matching += int(option in answers)
	return float(matching) / note.possible.size()


static func _judge_habit(climbs: Array[Dictionary], ages: Array[int], habit: HabitData, rules: ProofRules) -> TowerFinding:
	var fights := fight_shares(climbs, ages, habit.question, habit.answers, habit.needs, rules, habit.with_hits)
	var finding := TowerFinding.new()
	finding.id = habit.id
	finding.share = share_of(fights)
	var chance := share_of(fights, "lucky")
	finding.chance = chance
	finding.error = error_of(fights, finding.share)
	var begin := habit.begin
	if habit.over_chance > 0.0:
		begin = maxf(begin, chance + habit.over_chance)
	var full := minf(habit.full + begin - habit.begin, 1.0)
	if finding.share > begin + ROUNDING and full > begin:
		finding.strength = clampf((finding.share - begin) / (full - begin), 0.0, 1.0)
	finding.fights = fights.size()
	var numbers: Dictionary[int, bool] = {}
	var showing: int = 0
	for fight in fights:
		finding.notes += fight["notes"].size()
		showing += int(float(fight["matching"]) / fight["notes"].size() > begin + ROUNDING)
		numbers[fight["climb"]] = true
	finding.climbs = numbers.size()
	finding.data = {"gear": _common_gear(fights, habit.gear)}
	var missing: PackedStringArray = []
	if finding.notes < rules.min_notes:
		missing.append("only %d of %d notes" % [finding.notes, rules.min_notes])
	if finding.fights < rules.min_fights:
		missing.append("only %d of %d fights" % [finding.fights, rules.min_fights])
	if showing < rules.min_showing_fights:
		missing.append("only %d of %d fights show it" % [showing, rules.min_showing_fights])
	var effective := effective_fights(fights)
	if effective < rules.min_effective_fights:
		missing.append("too little recent proof: worth %.1f of %.1f fights" % [effective, rules.min_effective_fights])
	var error := rules.sure_errors * finding.error
	if finding.strength <= 0.0:
		missing.append("share %.2f is not above %.2f (chance %.2f)" % [finding.share, begin, chance])
	elif finding.share - error < begin:
		missing.append("not sure enough: share %.2f, give or take %.2f, has to stay above %.2f" % [finding.share, error, begin])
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
static func is_stronger(a: TowerFinding, b: TowerFinding) -> bool:
	if a.strength != b.strength:
		return a.strength > b.strength
	if a.fights != b.fights:
		return a.fights > b.fights
	return String(a.id) < String(b.id)
