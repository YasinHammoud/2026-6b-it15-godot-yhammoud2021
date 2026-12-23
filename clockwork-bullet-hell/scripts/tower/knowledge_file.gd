class_name KnowledgeFile
extends RefCounted
## What the tower worked out from the notes, in knowledge.json next to them (ClimbStore leaves
## that file alone, and Start over deletes it). It also says from which climbs and by which
## rules, so it is only used while those are the same; otherwise the tower has to think again.

const FILE: String = "knowledge.json"


## Everything that was judged, proven or not. If it can't be written, the old file stays, and
## the tower thinks again after the next start.
static func save(climbs: Array[Dictionary], judged: Array[TowerFinding], list: HabitList, rules: ProofRules) -> void:
	var data := {"climbs": _numbers(climbs), "rules": _rules_version(list, rules), "findings": judged.map(
		func(finding: TowerFinding) -> Dictionary: return finding.to_data())}
	DirAccess.make_dir_recursive_absolute(TowerSave.NOTES_DIR)
	# All digits, or "about 8 of 10" could become 7 after loading.
	var error := SaveFile.write_text(_path(), JSON.stringify(data, "", false, true))
	if error != OK:
		push_warning("%s can't be written (%s)" % [_path(), error_string(error)])


## Empty if there is nothing about these climbs by these rules, or anything is broken.
static func load_for(climbs: Array[Dictionary], list: HabitList, rules: ProofRules) -> Array[TowerFinding]:
	var nothing: Array[TowerFinding] = []
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(SaveFile.source(_path()))) != OK or not json.data is Dictionary:
		return nothing
	var data: Dictionary = json.data
	if not data.get("climbs") is Array or not data.get("findings") is Array:
		return nothing
	if not data.get("rules") is String or data["rules"] != _rules_version(list, rules):
		return nothing
	# JSON only has floats, and [1.0] is not [1].
	if data["climbs"] != _numbers(climbs).map(func(number: int) -> float: return number):
		return nothing
	var judged: Array[TowerFinding] = []
	var habits: Array[StringName] = []
	for saved: Variant in data["findings"]:
		var finding := TowerFinding.from_data(saved)
		if finding == null:
			return nothing
		if finding.kind == &"pattern" and TowerWords.sentence(finding).is_empty():
			return nothing
		judged.append(finding)
		if finding.kind == &"habit":
			habits.append(finding.id)
	return judged if _is_complete(habits, list) else nothing


## Each habit of this version once: another version may have had others.
static func _is_complete(ids: Array[StringName], list: HabitList) -> bool:
	return ids.size() == list.habits.size() and list.habits.all(
		func(habit: HabitData) -> bool: return habit.id in ids)


## Changes with every number and word in the .tres files, and with the VERSION of both searches.
static func _rules_version(list: HabitList, rules: ProofRules) -> String:
	var values: Array = [HabitJudge.VERSION, PatternSearch.VERSION]
	for resource: Resource in [rules] + list.habits:
		for property in resource.get_script().get_script_property_list():
			if property["usage"] & PROPERTY_USAGE_STORAGE:
				values.append([property["name"], resource.get(property["name"])])
	return var_to_str(values).md5_text()


static func _numbers(climbs: Array[Dictionary]) -> Array:
	return climbs.map(func(climb: Dictionary) -> int: return climb["number"])


static func _path() -> String:
	return TowerSave.NOTES_DIR.path_join(FILE)
