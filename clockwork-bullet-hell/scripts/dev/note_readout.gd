class_name NoteReadout
extends Label
## Test arena only (F4): the last few notes of the HabitTracker as plain English, newest at the
## bottom, to see at once whether the tower understood you.

const LINES: int = 5

var _lines: PackedStringArray = []


func add(note: MomentNote) -> void:
	_lines.append(as_text(note))
	if _lines.size() > LINES:
		_lines.remove_at(0)
	text = "\n".join(_lines)


static func as_text(note: MomentNote) -> String:
	var pieces: PackedStringArray = []
	for piece in note.situation:
		pieces.append("%s %s" % [piece, note.situation[piece]])
	return "%s: %s, could: %s, %s" % [note.question, note.answer, " ".join(note.possible), ", ".join(pieces)]
