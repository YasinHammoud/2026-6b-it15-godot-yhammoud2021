class_name TowerWords
extends RefCounted
## Says what the tower found, in the current language. Ask again after a language switch:
## nothing translated is ever kept.

const HABITS: HabitList = preload("res://data/tower/habit_list.tres")
## Where the pieces of a note's situation that name gear come from.
const GEAR_FOLDERS: Dictionary[String, String] = {"gun": "res://data/guns", "worn": "res://data/watches"}

## See in_english().
static var _english: bool = false


## Empty for something this version doesn't know.
static func sentence(finding: TowerFinding) -> String:
	if finding.kind == &"pattern":
		return PatternWords.sentence(finding)
	var habit := HABITS.find(finding.id)
	if habit == null:
		return ""
	var gear := _gear_phrase(finding)
	if gear.is_empty():
		return _fill(habit.sentence, finding)
	return "%s %s." % [gear, _fill(habit.clause, finding)]


static func proof(finding: TowerFinding) -> String:
	if finding.kind == &"pattern":  # its sentence has the shares
		return translate("From {notes} moments in {fights} fights.").format({"notes": finding.notes, "fights": finding.fights})
	return translate("About %d of 10, from %d fights.") % [tenths(finding.share), finding.fights]


## The sentence and its proof in English, whatever the language is: for what is written down.
## Only on the main thread.
static func in_english(finding: TowerFinding) -> PackedStringArray:
	_english = true
	var words: PackedStringArray = [sentence(finding), proof(finding)]
	_english = false
	return words


static func _fill(text: String, finding: TowerFinding) -> String:
	return translate(text).replace("%d", str(tenths(finding.share)))


## "With the Crossbow", if all the proof comes from one gun or watch that is still in the game.
static func _gear_phrase(finding: TowerFinding) -> String:
	var gear: Variant = finding.data.get("gear")
	if not gear is Dictionary:
		return ""
	for piece: String in gear:
		var gear_name := _gear_name(piece, str(gear[piece]))
		if not gear_name.is_empty():
			return translate("With the %s", piece) % translate(gear_name)
	return ""


## In English. Empty if there is no such gun or watch.
static func _gear_name(piece: String, id: String) -> String:
	var path := "%s/%s.tres" % [GEAR_FOLDERS.get(piece, ""), id]
	if not id.is_valid_filename() or not ResourceLoader.exists(path):
		return ""
	var item: Resource = load(path)
	return item.display_name if item is GunData or item is WatchData else ""


## The tiny extra: a share of 0.85 can lose its last digit in a file, and must stay 9 of 10.
static func tenths(share: float) -> int:
	return roundi(share * 10.0 + 1e-9)


## `context` tells apart texts that are the same in English.
static func translate(text: String, context: String = "") -> String:
	return text if _english else String(TranslationServer.translate(text, context))
