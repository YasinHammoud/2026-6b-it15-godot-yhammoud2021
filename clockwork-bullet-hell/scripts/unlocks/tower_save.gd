class_name TowerSave
extends RefCounted
## The second save file, for The Tower Remembers: a copy of everything owned in the normal
## save, with no cogs and all stats at 0. There is one at a time. What the tower knows about
## the player lies next to it in NOTES_DIR. Unlocks switches between the two saves.

const PATH: String = "user://tower_save.cfg"
const NOTES_DIR: String = "user://tower_notes"
## Beating it once in the normal save opens the mode.
const FINAL_BOSS: String = "res://data/bosses/master_mechanism.tres"


static func exists() -> bool:
	return FileAccess.file_exists(PATH)


## Writes a fresh copy of the save at `normal_path` (the file, not what is in memory). It takes
## the place of an older copy, whose notes are deleted; if anything fails, both stay.
static func copy_from(normal_path: String) -> Error:
	if Unlocks.dev_unlocked:
		return ERR_LOCKED
	var normal := ConfigFile.new()
	var error := SaveFile.read(normal_path, normal)
	if error != OK:
		return error
	var copy := ConfigFile.new()
	for section: String in ["unlocks", CodexLog.SECTION, "stats"]:
		if not normal.has_section(section):
			continue
		for key: String in normal.get_section_keys(section):
			var value: Variant = normal.get_value(section, key)
			if section == "stats":
				value = 0.0 if value is float else 0
			copy.set_value(section, key, value)
	copy.set_value("unlocks", "banked_cogs", 0)
	error = SaveFile.replace(PATH, copy)
	if error == OK:
		_remove_notes()
	return error


## Deletes the save and everything the tower knows.
static func remove() -> void:
	_remove_notes()
	if exists():
		DirAccess.remove_absolute(PATH)


static func _remove_notes() -> void:
	if DirAccess.dir_exists_absolute(NOTES_DIR):
		for file: String in DirAccess.get_files_at(NOTES_DIR):
			DirAccess.remove_absolute(NOTES_DIR.path_join(file))


## The final boss was beaten in the normal save, whichever save is in use now. `stats.wins`
## can't tell: older builds counted a win earlier in the tower.
static func is_unlocked() -> bool:
	var normal := ConfigFile.new()
	if SaveFile.read(Unlocks.SAVE_PATH, normal) != OK:
		return false
	var codex := CodexLog.new()
	codex.load_from(normal)
	return codex.kills(load(FINAL_BOSS)) > 0
