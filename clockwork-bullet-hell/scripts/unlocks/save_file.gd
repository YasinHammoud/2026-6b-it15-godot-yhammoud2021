class_name SaveFile
extends RefCounted
## Reads and writes a collection save (see Unlocks and TowerSave) so that neither a crash nor
## a locked or damaged file can cost the player anything. A save is written next to the old
## one (TEMPORARY), checked, renamed to FINISHED and only then put in the old one's place.

## Every save has this section; a file without it was damaged (e.g. full of zeros).
const SECTION: String = "unlocks"
## Perhaps half-written: never read.
const TEMPORARY: String = ".tmp"
## Complete: read when the game was stopped after the old save was gone.
const FINISHED: String = ".new"
## Virus scanners hold a fresh file for a moment, so moving it is tried a few times.
const TRIES: int = 4
const RETRY_MSEC: int = 10


static func exists(path: String) -> bool:
	return FileAccess.file_exists(source(path))


## The file to read for `path`: the finished copy while that can't be put in its place yet.
static func source(path: String) -> String:
	_recover(path)
	return path + FINISHED if _is_only_finished(path) else path


## ERR_FILE_NOT_FOUND: there is nothing to read (no file, or an empty one). Any other error:
## there is something, but it can't be read (locked, damaged).
static func read(path: String, into: ConfigFile) -> Error:
	var file := source(path)
	var error := into.load(file)
	if error == OK and not into.has_section(SECTION):
		return ERR_FILE_NOT_FOUND if FileAccess.get_file_as_bytes(file).is_empty() else ERR_FILE_CORRUPT
	return error


## The old file stays when this fails. OK means that every later read gets the new one.
static func write(path: String, from: ConfigFile) -> Error:
	return write_text(path, from.encode_to_text())


## The same for any other text file (the tower's notes).
static func write_text(path: String, text: String) -> Error:
	_recover(path)
	if _is_only_finished(path):
		return ERR_FILE_CANT_WRITE  # that copy is all there is, and the next one would replace it
	var bytes := text.to_utf8_buffer()
	var error := _store(path + TEMPORARY, bytes)
	if error == OK and FileAccess.get_file_as_bytes(path + TEMPORARY) != bytes:
		error = ERR_FILE_CANT_WRITE  # e.g. the disk is full
	if error == OK:
		error = _move(path + TEMPORARY, path + FINISHED)
	if error != OK:
		_delete(path + TEMPORARY)
		return error
	error = _move(path + FINISHED, path)
	if _is_only_finished(path):
		return OK  # the old file is gone already, and source() knows where the new one is
	if error != OK:
		_delete(path + FINISHED)
	return error


static func remove(path: String) -> void:
	for file: String in [path + TEMPORARY, path + FINISHED, path]:
		_delete(file)


## Windows can't swap two files in one step: Godot deletes the old one, then renames.
static func _recover(path: String) -> void:
	if _is_only_finished(path):
		_move(path + FINISHED, path)


static func _is_only_finished(path: String) -> bool:
	return not FileAccess.file_exists(path) and FileAccess.file_exists(path + FINISHED)


static func _store(path: String, bytes: PackedByteArray) -> Error:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	return OK if file.store_buffer(bytes) else ERR_FILE_CANT_WRITE


static func _move(from: String, to: String) -> Error:
	var error := DirAccess.rename_absolute(from, to)
	for i in TRIES - 1:
		if error == OK:
			break
		OS.delay_msec(RETRY_MSEC)
		error = DirAccess.rename_absolute(from, to)
	return error


static func _delete(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
