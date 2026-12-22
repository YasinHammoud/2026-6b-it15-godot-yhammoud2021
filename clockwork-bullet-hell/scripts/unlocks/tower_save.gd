class_name TowerSave
extends RefCounted
## The second save file, for The Tower Remembers: a copy of everything owned in the normal
## save, with no cogs and all stats at 0. There is one at a time. What the tower knows about
## the player lies next to it in NOTES_DIR (which may not exist). Unlocks switches between the
## two saves.

const PATH: String = "user://tower_save.cfg"
const NOTES_DIR: String = "user://tower_notes"
## Where the notes wait while a new save takes the old one's place; never read.
const OLD_NOTES_DIR: String = "user://tower_notes_old"
## Beating it once in the normal save opens the mode.
const FINAL_BOSS: String = "res://data/bosses/master_mechanism.tres"


static func exists() -> bool:
	return SaveFile.exists(PATH)


## Writes a fresh copy of the save at `normal_path` (the file, not what is in memory). It takes
## the place of an older copy, whose notes are deleted; if anything fails, both stay.
static func copy_from(normal_path: String) -> Error:
	if Unlocks.dev_unlocked:
		return ERR_LOCKED
	var normal := ConfigFile.new()
	var error := SaveFile.read(normal_path, normal)
	if error != OK:
		return ERR_CANT_OPEN  # not ERR_FILE_CANT_READ, see Unlocks.start_error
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
	error = _put_notes_aside()
	if error != OK:
		return error
	error = SaveFile.write(PATH, copy)
	if error == OK:
		_delete_folder(OLD_NOTES_DIR)
	elif DirAccess.dir_exists_absolute(OLD_NOTES_DIR):
		DirAccess.rename_absolute(OLD_NOTES_DIR, NOTES_DIR)
	return error


## Deletes the save and everything the tower knows.
static func remove() -> void:
	_delete_folder(NOTES_DIR)
	_delete_folder(OLD_NOTES_DIR)
	SaveFile.remove(PATH)


## The final boss was beaten in the normal save, whichever save is in use now. `stats.wins`
## can't tell: older builds counted a win earlier in the tower.
static func is_unlocked() -> bool:
	var normal := ConfigFile.new()
	if SaveFile.read(Unlocks.SAVE_PATH, normal) != OK:
		return false
	var codex := CodexLog.new()
	codex.load_from(normal)
	return codex.kills(load(FINAL_BOSS)) > 0


## Moves all notes away in one step, so a new save can't get any of them. Fails, and moves
## nothing, if one of them couldn't be deleted afterwards (read-only, or open elsewhere).
static func _put_notes_aside() -> Error:
	if not _delete_folder(OLD_NOTES_DIR):
		return ERR_FILE_NO_PERMISSION
	if not DirAccess.dir_exists_absolute(NOTES_DIR):
		return OK
	for file: String in DirAccess.get_files_at(NOTES_DIR):
		if FileAccess.get_read_only_attribute(NOTES_DIR.path_join(file)):
			return ERR_FILE_NO_PERMISSION
	return DirAccess.rename_absolute(NOTES_DIR, OLD_NOTES_DIR)


## True if the folder is gone (or never was).
static func _delete_folder(folder: String) -> bool:
	if DirAccess.dir_exists_absolute(folder):
		for file: String in DirAccess.get_files_at(folder):
			DirAccess.remove_absolute(folder.path_join(file))
		DirAccess.remove_absolute(folder)
	return not DirAccess.dir_exists_absolute(folder)
