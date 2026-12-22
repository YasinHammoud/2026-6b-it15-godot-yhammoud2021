class_name ClimbStore
extends RefCounted
## The climbs of The Tower Remembers on disk: one JSON file per climb in TowerSave.NOTES_DIR,
## so saving after a fight only writes the running climb, and a broken file costs one climb.
## A climb is {"number": int, "closed": bool, "fights": int, "notes": Array[MomentNote]};
## other keys in it are saved and loaded as they are.

const FILE: String = "climb_%d.json"
## The finished copy may be all there is, if the game was stopped while saving. Nine digits at
## most, so that a file made by hand can't make the next number overflow.
const PATTERN: String = "^climb_([1-9][0-9]{0,8})\\.json(\\.new)?$"

## The notes saved last, how many of them, and their text. A saved note never changes, so only
## the new ones are turned into text; else saving a long climb takes longer than a frame.
var _notes: Array[MomentNote] = []
var _written: int = 0
var _text: String = ""


## Oldest first. Files that can't be read are left out, and left alone.
func load_all() -> Array[Dictionary]:
	var climbs: Array[Dictionary] = []
	for number in _numbers():
		var climb := _load_climb(number)
		if climb.is_empty():
			push_warning("%s can't be read: the tower forgets that climb" % _path(number))
		else:
			climbs.append(climb)
	return climbs


## The old file stays when this fails. Then it has to be called again: TowerMemory does.
func save_climb(climb: Dictionary) -> Error:
	_write_notes(climb["notes"])
	var data := climb.duplicate()
	data.erase("notes")
	var text := "%s,\"notes\":[\n%s\n]}" % [JSON.stringify(data, "", false).trim_suffix("}"), _text]
	DirAccess.make_dir_recursive_absolute(TowerSave.NOTES_DIR)
	var path := _path(climb["number"])
	var error := SaveFile.write_text(path, text)
	if error != OK:
		push_warning("%s can't be written (%s)" % [path, error_string(error)])
	return error


## Brings _text up to date with `notes`, one line each.
func _write_notes(notes: Array[MomentNote]) -> void:
	if not is_same(notes, _notes) or _written > notes.size():
		_notes = notes
		_written = 0
		_text = ""
	var lines: PackedStringArray = []
	if _written > 0:
		lines.append(_text)
	for i in range(_written, notes.size()):
		lines.append(JSON.stringify(notes[i].to_data(), "", false))
	_text = ",\n".join(lines)
	_written = notes.size()


func drop(number: int) -> void:
	SaveFile.remove(_path(number))


## The highest number with a file, readable or not. 0 if there is none.
func last_number() -> int:
	var numbers := _numbers()
	return numbers[-1] if not numbers.is_empty() else 0


## Empty if the file is broken or has no note that can be read.
func _load_climb(number: int) -> Dictionary:
	var json := JSON.new()
	var text := FileAccess.get_file_as_string(SaveFile.source(_path(number)))
	if json.parse(text) != OK or not json.data is Dictionary:
		return {}
	var climb: Dictionary = json.data
	var notes: Array[MomentNote] = []
	var fights: int = 0
	if climb.get("notes") is Array:
		for data: Variant in climb["notes"]:
			var note := MomentNote.from_data(data)
			if note:
				notes.append(note)
				fights = maxi(fights, note.fight + 1)
	if notes.is_empty():
		return {}
	climb["number"] = number
	climb["closed"] = climb.get("closed") is bool and climb["closed"]
	climb["fights"] = fights
	climb["notes"] = notes
	return climb


## Of all climb files, lowest first.
func _numbers() -> Array[int]:
	var numbers: Array[int] = []
	if not DirAccess.dir_exists_absolute(TowerSave.NOTES_DIR):
		return numbers
	var pattern := RegEx.create_from_string(PATTERN)
	for file: String in DirAccess.get_files_at(TowerSave.NOTES_DIR):
		var found := pattern.search(file)
		if found and not found.get_string(1).to_int() in numbers:
			numbers.append(found.get_string(1).to_int())
	numbers.sort()
	return numbers


func _path(number: int) -> String:
	return TowerSave.NOTES_DIR.path_join(FILE % number)
