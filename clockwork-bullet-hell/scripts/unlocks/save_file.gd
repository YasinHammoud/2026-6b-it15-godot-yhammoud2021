class_name SaveFile
extends RefCounted
## Reads and replaces a collection save (see Unlocks and TowerSave) without ever taking a
## broken file for an empty one.

## Every save has this section; a file without it was damaged (e.g. full of zeros).
const SECTION: String = "unlocks"
const TEMPORARY: String = ".tmp"


## ERR_FILE_NOT_FOUND: there is nothing to read (no file, or an empty one). Any other error:
## there is something, but it can't be read (locked, damaged).
static func read(path: String, into: ConfigFile) -> Error:
	var error := into.load(path)
	if error == OK and not into.has_section(SECTION):
		return ERR_FILE_NOT_FOUND if FileAccess.get_file_as_bytes(path).is_empty() else ERR_FILE_CORRUPT
	return error


## Writes the new file next to the old one and only then puts it in its place, so the old
## one stays when something goes wrong.
static func replace(path: String, with: ConfigFile) -> Error:
	var temporary := path + TEMPORARY
	var error := with.save(temporary)
	if error == OK and FileAccess.get_file_as_string(temporary) != with.encode_to_text():
		error = ERR_FILE_CANT_WRITE  # e.g. the disk is full
	if error == OK:
		error = DirAccess.rename_absolute(temporary, path)
	if error != OK and FileAccess.file_exists(temporary):
		DirAccess.remove_absolute(temporary)
	return error
