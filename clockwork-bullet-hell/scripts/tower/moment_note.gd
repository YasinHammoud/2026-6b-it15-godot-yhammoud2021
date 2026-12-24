class_name MomentNote
extends RefCounted
## One choice the player made in The Tower Remembers: the question, the answer, which answers
## were possible at that moment, and the situation in readable pieces (see the design in
## docs/superpowers/specs/2026-12-22-tower-remembers-tracking-design.md).
## Notes from another version are read as far as possible: unknown words are kept.

const KEYS: Array[String] = ["question", "answer", "possible", "situation", "fight", "chances"]

var question: StringName = &""
## `none` (didn't react) can be the answer but is never in `possible`.
var answer: StringName = &""
var possible: Array[StringName] = []
## Possible answer -> how likely somebody without a style would have given it, together 1. Empty
## (also in older files): all the same.
var chances: Dictionary[StringName, float] = {}
## Piece -> value, e.g. health -> low.
var situation: Dictionary[StringName, StringName] = {}
## The fight in its climb, from 0. Set by TowerMemory.add_note().
var fight: int = 0
## Keys this version doesn't know, as text, so that saving doesn't lose them.
var unknown: Dictionary[String, String] = {}


## Plain data for a file. It shares `possible` and `situation` with the note.
func to_data() -> Dictionary:
	var data: Dictionary = {"question": question, "answer": answer, "possible": possible,
		"situation": situation, "fight": fight}
	if not chances.is_empty():
		data["chances"] = chances
	if not unknown.is_empty():
		data.merge(unknown)
	return data


## Null if there is no question or no answer to read.
static func from_data(data: Variant) -> MomentNote:
	if not data is Dictionary:
		return null
	var note := MomentNote.new()
	note.question = _word(data.get("question"))
	note.answer = _word(data.get("answer"))
	if note.question.is_empty() or note.answer.is_empty():
		return null
	if data.get("possible") is Array:
		for value: Variant in data["possible"]:
			var word := _word(value)
			if word and not word in note.possible:
				note.possible.append(word)
	if data.get("situation") is Dictionary:
		for piece: Variant in data["situation"]:
			var value := _word(data["situation"][piece])
			if value and _word(piece):
				note.situation[_word(piece)] = value
	if data.get("chances") is Dictionary:
		note._read_chances(data["chances"])
	if data.get("fight") is float or data.get("fight") is int:
		note.fight = maxi(int(data["fight"]), 0)
	for key: Variant in data:
		var value: Variant = data[key]
		if _word(key) and not str(key) in KEYS and (value is String or value is float or value is bool):
			note.unknown[str(key)] = str(value)
	return note


## The player could have picked one of `answers` and also something else.
func is_choice_for(answers: Array[StringName]) -> bool:
	var inside := false
	var outside := false
	for option in possible:
		if option in answers:
			inside = true
		else:
			outside = true
	return inside and outside


## How likely it was to give one of `answers` without a style.
func chance_of(answers: Array[StringName]) -> float:
	var sum := 0.0
	for option in possible:
		if option in answers:
			sum += chances.get(option, 0.0) if not chances.is_empty() else 1.0 / possible.size()
	return sum


## Only if they fit the possible answers: half of them would be worse than none.
func _read_chances(data: Dictionary) -> void:
	var read: Dictionary[StringName, float] = {}
	var sum := 0.0
	for option in possible:
		var chance: Variant = data.get(option)
		if not (chance is float or chance is int) or not (chance >= 0.0 and chance <= 1.0):
			return
		read[option] = chance
		sum += chance
	if absf(sum - 1.0) < 0.05:
		chances = read


## Empty if it is no text.
static func _word(value: Variant) -> StringName:
	return StringName(value) if value is String or value is StringName else &""
