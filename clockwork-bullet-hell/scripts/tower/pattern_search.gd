class_name PatternSearch
extends RefCounted
## Looks for personal patterns nobody planned: an answer the player gives much more often in one
## situation (one or two pieces of it) than otherwise. Naming one they don't have is worse than
## missing one, so a pattern has to be clearer than nearly everything luck makes of the same
## notes (PatternLuck), show in different climbs and in both halves of the fights, and say
## something that no habit and no clearer pattern says already.
## Safe in a background thread: only plain data, no nodes, no autoloads, nothing translated.

## Raise this when the same notes and numbers give other patterns (see HabitJudge.VERSION).
const VERSION: int = 2


## The proven patterns, strongest first, then the clearest of the rejected ones, each with its
## reason. `ages` belongs to `climbs`, `habits` is what HabitJudge found in them. The same notes
## and seed always give the same patterns. Stops early, with nothing, once `is_stopped` says so.
static func search(climbs: Array[Dictionary], ages: Array[int], habits: Array[TowerFinding], rules: ProofRules,
		random_seed: int, is_stopped: Callable = func() -> bool: return false) -> Array[TowerFinding]:
	var proven: Array[PatternCandidate] = []
	var rejected: Array[PatternCandidate] = []
	for candidate in _candidates(climbs, ages, rules, random_seed, is_stopped):
		if is_stopped.call():
			return []
		if candidate.reason.is_empty():
			candidate.measure(rules)
			candidate.reason = candidate.doubt(habits, rules)
		if candidate.reason.is_empty():
			proven.append(candidate)
		elif rejected.size() < rules.rejected_kept:
			rejected.append(candidate)
	_drop_repeats(proven, rules)
	proven.sort_custom(func(a: PatternCandidate, b: PatternCandidate) -> bool: return a.difference > b.difference)
	var found: Array[TowerFinding] = []
	for candidate in proven.filter(func(each: PatternCandidate) -> bool: return each.reason.is_empty()):
		found.append(candidate.to_finding(rules))
	for candidate in proven.filter(func(each: PatternCandidate) -> bool: return not each.reason.is_empty()) + rejected:
		candidate.measure(rules)
		if candidate.reason == PatternLuck.TOO_FEW:
			candidate.reason = candidate.missing_proof(rules)
		found.append(candidate.to_finding(rules))
	return found


## Everything there is to try, clearest first, with a reason for what luck could make too.
static func _candidates(climbs: Array[Dictionary], ages: Array[int], rules: ProofRules, random_seed: int, is_stopped: Callable) -> Array[PatternCandidate]:
	var candidates: Array[PatternCandidate] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = random_seed
	var bests: PackedFloat64Array = []
	bests.resize(rules.shuffles)
	for question in NoteTable.ANSWERS:
		if is_stopped.call():
			return []
		var table := NoteTable.build(climbs, ages, question, rules)
		var luck := PatternLuck.test(table, rules, rng, is_stopped)
		if luck == null:
			return []
		candidates.append_array(luck.candidates(table))
		for i in bests.size():
			bests[i] = maxf(bests[i], luck.bests[i])
	for candidate in candidates:
		var beaten: int = 0
		for best in bests:
			beaten += int(candidate.clear > best)
		if candidate.reason.is_empty() and beaten < rules.beats:
			candidate.reason = "luck does that too: clearer than %d of %d shuffled copies" % [beaten, bests.size()]
	# A boss is often the only enemy: with the same notes, the piece that stands first says more.
	candidates.sort_custom(func(a: PatternCandidate, b: PatternCandidate) -> bool:
		return a.clear > b.clear or a.clear == b.clear and a.situation < b.situation)
	return candidates


## Some took the place of others: if one of those doesn't stay itself, everything is looked at
## again without it.
static func _drop_repeats(proven: Array[PatternCandidate], rules: ProofRules) -> void:
	var gone: Array[PatternCandidate] = []
	while true:
		_drop_narrow(proven, rules)
		_drop_explained(proven, rules)
		var before := gone.size()
		for candidate in proven:
			var other := candidate.replaced_by
			if other and not other.reason.is_empty() and not other in gone:
				gone.append(other)
		if gone.size() == before:
			return
		for candidate in proven:
			candidate.replaced_by = null
			if not candidate in gone:
				candidate.reason = ""


## Two pieces only stay if neither does nearly as well alone, and then neither stays alone.
static func _drop_narrow(proven: Array[PatternCandidate], rules: ProofRules) -> void:
	for pair in proven:
		for s in pair.table.situations.size():
			if pair.reason.is_empty() and _is_part(pair.table.situations[s], pair.pieces()):
				var alone := PatternProof.measure(pair.table, s, pair.answer, rules).difference()
				if alone >= rules.piece_alone * pair.difference:
					pair.reason = "%s alone does nearly the same: difference %.2f of %.2f" % [PatternCandidate.name_of(pair.table.situations[s]), alone, pair.difference]
	for single in proven:
		for pair in proven:
			if (single.reason.is_empty() and pair.reason.is_empty() and pair.table == single.table and pair.answer == single.answer
					and _is_part(single.pieces(), pair.pieces())):
				single.reason = "it is really %s" % pair.situation_name()
				single.replaced_by = pair


static func _is_part(single: Dictionary, pair: Dictionary) -> bool:
	return single.size() == 1 and pair.size() == 2 and pair.get(single.keys()[0]) == single.values()[0]


## A pattern also goes if another one explains it: with that one's situation the same on both
## sides, what is left is no pattern any more, or less than half as big. The clearest are looked
## at first; then the last ones that stayed may still explain them.
static func _drop_explained(proven: Array[PatternCandidate], rules: ProofRules) -> void:
	var kept: Array[PatternCandidate] = []
	for candidate in proven:
		for other in kept:
			_drop_if_explained(candidate, other, rules)
		if candidate.reason.is_empty():
			kept.append(candidate)
	for candidate in kept:
		for other in kept:
			if other != candidate and other.reason.is_empty():
				_drop_if_explained(candidate, other, rules)


static func _drop_if_explained(candidate: PatternCandidate, other: PatternCandidate, rules: ProofRules) -> void:
	if not candidate.reason.is_empty() or other.table != candidate.table:
		return
	var left := PatternProof.measure(candidate.table, candidate.situation, candidate.answer, rules, other.situation).difference()
	if left < maxf(candidate.difference / 2.0, rules.pattern_difference):
		candidate.reason = "%s explains it: difference %.2f, %.2f of it left" % [other.situation_name(), candidate.difference, left]
		candidate.replaced_by = other
