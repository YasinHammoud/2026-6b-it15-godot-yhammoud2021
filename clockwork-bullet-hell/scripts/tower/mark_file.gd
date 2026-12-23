class_name MarkFile
extends RefCounted
## The player's verdicts on the tower's sentences ("That's me" / "That's not me", debug builds),
## in marks.json next to the notes. They stay when the rules change, because they show afterwards
## whether a rule got better; only Start over deletes them.
## By finding id: {id, kind, is_me, share, climb, sentence, proof, earlier}. `climb` is the last
## one the tower had thought about, the words are English, and `earlier` has the older marks for
## the same id about another climb or sentence, oldest first.

const FILE: String = "marks.json"
## A file that can't be read is kept under this name, so that nothing in it is lost.
const BROKEN: String = ".broken"


## `before` is the mark this finding had until now, or empty.
static func make(finding: TowerFinding, is_me: bool, climb: int, before: Dictionary) -> Dictionary:
	var words := TowerWords.in_english(finding)
	var made := {"id": String(finding.id), "kind": String(finding.kind), "is_me": is_me, "share": finding.share,
		"climb": climb, "sentence": words[0], "proof": words[1], "earlier": []}
	if before.get("earlier") is Array:
		made["earlier"] = before["earlier"]
	var corrected: bool = before.get("sentence") == made["sentence"] and before.get("climb") == climb
	if not before.is_empty() and not corrected:
		var old := before.duplicate()
		old.erase("earlier")
		made["earlier"].append(old)
	return made


## Marks in the file that `marks` doesn't have stay: another program may have held the file when
## it was read.
static func save(marks: Dictionary) -> void:
	var all := load_all().merged(marks, true)
	DirAccess.make_dir_recursive_absolute(TowerSave.NOTES_DIR)
	var error := SaveFile.write_text(_path(), JSON.stringify(all, "\t", false, true))
	if error != OK:
		push_warning("%s can't be written (%s)" % [_path(), error_string(error)])


static func load_all() -> Dictionary:
	if not SaveFile.exists(_path()):
		return {}
	var source := SaveFile.source(_path())
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(source)) != OK or not json.data is Dictionary:
		push_warning("%s can't be read: it is kept as %s" % [source, FILE + BROKEN])
		DirAccess.rename_absolute(source, _path() + BROKEN)
		return {}
	var marks: Dictionary = json.data
	for id: String in marks.keys():
		if not _is_mark(marks[id]):
			marks.erase(id)
	return marks


## Entries somebody edited into something else are left out; the others stay.
static func _is_mark(entry: Variant) -> bool:
	return (entry is Dictionary and entry.get("sentence") is String and entry.get("is_me") is bool
		and (entry.get("climb") is float or entry.get("climb") is int))


static func _path() -> String:
	return TowerSave.NOTES_DIR.path_join(FILE)
