class_name TowerDetails
extends RefCounted
## For debug builds, in English: everything behind the tower's sentences as one text, to find
## out why one of them is wrong or missing.

## Rejected patterns to show, strongest first.
const REJECTED: int = 10


static func text() -> String:
	var habits: PackedStringArray = []
	var patterns: PackedStringArray = []
	var rejected: Array[TowerFinding] = []
	for finding in TowerMemory.last_judged:
		if finding.kind == &"habit":
			habits.append(_habit(finding))
		elif finding.proven:
			patterns.append(_pattern(finding))
		else:
			rejected.append(finding)
	rejected.sort_custom(HabitJudge.is_stronger)
	var strongest: PackedStringArray = []
	for finding in rejected.slice(0, REJECTED):
		strongest.append(_pattern(finding))
	var parts: PackedStringArray = []
	if TowerMemory.is_thinking():
		parts.append("STILL THINKING: this is from before the last climb.")
	parts.append(_part("HABITS, strongest first (+ proven, - not)", habits))
	parts.append(_part("PATTERNS, strongest first", patterns))
	parts.append(_part("REJECTED PATTERNS, strongest first (%d of the %d clearest)" % [strongest.size(), rejected.size()], strongest))
	parts.append(_part("ANSWERS in all finished climbs", _answers()))
	parts.append(_part("CLIMBS, with the moments thrown away", _climbs()))
	return "\n\n".join(parts)


static func _part(title: String, lines: PackedStringArray) -> String:
	return "%s\n%s" % [title, "\n".join(lines) if lines else "none"]


static func _habit(finding: TowerFinding) -> String:
	return "%s %s: share %.2f, chance %.2f, error %.2f, strength %.2f\n    %s%s" % ["+" if finding.proven else "-", finding.id,
		finding.share, finding.chance, finding.error, finding.strength, _proof(finding), _reason(finding)]


static func _pattern(finding: TowerFinding) -> String:
	return "%s %s: share %.2f, otherwise %.2f, strength %.2f\n    %s%s" % ["+" if finding.proven else "-", finding.id,
		finding.share, finding.other_share, finding.strength, _proof(finding), _reason(finding)]


static func _proof(finding: TowerFinding) -> String:
	return "%d notes, %d fights, %d climbs" % [finding.notes, finding.fights, finding.climbs]


static func _reason(finding: TowerFinding) -> String:
	return "" if finding.reason.is_empty() else "\n    %s" % finding.reason


## How often each answer was given, e.g. "danger: through 12, walk 30, none 4".
static func _answers() -> PackedStringArray:
	var questions: Dictionary[StringName, Dictionary] = {}
	for climb in TowerMemory.climbs:
		if climb["closed"]:
			for note: MomentNote in climb["notes"]:
				var count: Dictionary = questions.get_or_add(note.question, {})
				count[note.answer] = count.get(note.answer, 0) + 1
	var lines: PackedStringArray = []
	for question in questions:
		lines.append("%s: %s" % [question, _counts(questions[question])])
	return lines


## Newest first. Climbs from before the counting, or with a file somebody edited, have none.
static func _climbs() -> PackedStringArray:
	var lines: PackedStringArray = []
	for climb in TowerMemory.climbs:
		var discarded: Variant = climb.get("discarded")
		var thrown := _counts(discarded) if discarded is Dictionary else ""
		lines.append("Climb %d: %d fights, %d notes%s; thrown away: %s" % [climb["number"], climb["fights"], climb["notes"].size(),
			"" if climb["closed"] else " (not finished, doesn't count yet)", thrown if thrown else "nothing"])
	lines.reverse()
	return lines


static func _counts(counts: Dictionary) -> String:
	var parts: PackedStringArray = []
	for key: Variant in counts:
		if counts[key] is int or counts[key] is float:
			parts.append("%s %d" % [key, counts[key]])
	return ", ".join(parts)
