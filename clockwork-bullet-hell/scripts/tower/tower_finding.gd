class_name TowerFinding
extends RefCounted
## Something the tower looked for in the notes, proven or not (see HabitJudge). TowerWords
## turns it into sentences.

const KINDS: Array[StringName] = [&"habit", &"pattern"]
const MAX_COUNT: float = 1e9

var id: StringName = &""
var kind: StringName = &"habit"
## From 0 (no habit yet) to 1.
var strength: float = 0.0
## How often the player chose this, with one vote per fight and older climbs weaker.
var share: float = 0.0
## Patterns: how often in all other situations.
var other_share: float = 0.0
## Habits, for the debug view: the share of a player who picks at random, and how far `share` may
## be off (HabitJudge.error_of).
var chance: float = 0.0
var error: float = 0.0
## Plain counts of the proof, however old.
var notes: int = 0
var fights: int = 0
var climbs: int = 0
var proven: bool = false
## For the debug view, in English: why it isn't proven.
var reason: String = ""
## What TowerWords needs. Only strings, numbers, lists and dictionaries, and String keys, so
## that it is the same after loading. Habits: "gear", piece -> what all the proof has in
## common, the piece to name first at the front.
var data: Dictionary = {}


func to_data() -> Dictionary:
	return {"id": id, "kind": kind, "strength": strength, "share": share, "other_share": other_share,
		"chance": chance, "error": error,
		"notes": notes, "fights": fights, "climbs": climbs, "proven": proven, "reason": reason, "data": data}


## Null if anything is missing or impossible.
static func from_data(saved: Variant) -> TowerFinding:
	if not saved is Dictionary:
		return null
	for key: String in ["strength", "share", "other_share", "chance", "error"]:
		if not _is_number(saved.get(key), 1.0):
			return null
	for key: String in ["notes", "fights", "climbs"]:
		if not _is_number(saved.get(key), MAX_COUNT):
			return null
	if not (saved.get("id") is String and saved.get("kind") is String and saved.get("reason") is String
			and saved.get("proven") is bool and saved.get("data") is Dictionary):
		return null
	var finding := TowerFinding.new()
	finding.id = StringName(saved["id"])
	finding.kind = StringName(saved["kind"])
	if not finding.kind in KINDS:
		return null
	finding.strength = saved["strength"]
	finding.share = saved["share"]
	finding.other_share = saved["other_share"]
	finding.chance = saved["chance"]
	finding.error = saved["error"]
	finding.notes = int(saved["notes"])
	finding.fights = int(saved["fights"])
	finding.climbs = int(saved["climbs"])
	finding.proven = saved["proven"]
	finding.reason = saved["reason"]
	finding.data = saved["data"]
	return finding


static func _is_number(value: Variant, highest: float) -> bool:
	return (value is float or value is int) and value >= 0.0 and value <= highest
