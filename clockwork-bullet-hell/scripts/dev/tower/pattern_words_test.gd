extends "res://scripts/dev/tower/notes_test_base.gd"
## Dev test (not part of the game): the sentences of personal patterns in both languages. It
## prints all with one piece and some with two, for reading.
##   godot --headless --path . -s res://scripts/dev/tower/pattern_words_test.gd
## Exit code 1 when a check fails.

const EVERY := 7

var _words: GDScript
var _table: GDScript


func _run() -> void:
	if not ResourceLoader.exists("res://scripts/tower/pattern_words.gd"):
		_check("patterns have words", false)
		return
	_words = load("res://scripts/tower/tower_words.gd")
	_table = load("res://scripts/tower/note_table.gd")
	var singles: Array[Dictionary] = []
	for piece: StringName in _table.PIECES:
		for value: StringName in _table.PIECES[piece]:
			singles.append({String(piece): String(value)})
	var pairs: Array[Dictionary] = []
	for a in singles:
		for b in singles:
			if String(a.keys()[0]) < String(b.keys()[0]):
				pairs.append(a.merged(b))
	_check("13 pieces, 70 pairs", singles.size() == 13 and pairs.size() == 70)
	var bad: Array[String] = []
	var count: int = 0
	for question: StringName in _table.ANSWERS:
		for answer: StringName in _table.ANSWERS[question]:
			for when in singles + pairs:
				if when.keys().any(func(piece: String) -> bool: return StringName(piece) in _table.LEFT_OUT[question]):
					continue
				var pattern := _pattern(question, answer, when)
				var english := _say("en", pattern)
				var german := _say("de", pattern)
				count += 1
				if when.size() == 1 or count % EVERY == 0:
					print("     %s\n     %s" % [english, german])
				if not _is_fine(english, "9 of 10", "3 of 10") or not _is_fine(german, "9 von 10", "3 von 10") or english == german or " you " in german:
					bad.append(pattern.id)
	_check("%d sentences are fine in both languages %s" % [count, bad], bad.is_empty())
	_check_situations(singles + pairs)
	_check_rest()


## Also of pieces the search leaves out for a question: nothing of them is missing.
func _check_situations(situations: Array[Dictionary]) -> void:
	var english := {}
	var german := {}
	for when in situations:
		var pattern := _pattern(&"danger", &"watch", when)
		english[_say("en", pattern)] = true
		german[_say("de", pattern)] = true
	_check("83 situations: 83 sentences in both", english.size() == 83 and german.size() == 83 and not english.has("") and not german.has(""))


func _check_rest() -> void:
	var pattern := _pattern(&"danger", &"watch", {"health": "low"})
	print("     %s\n     %s" % [_say("en", pattern, true), _say("de", pattern, true)])
	_check("the proof", "23" in _say("en", pattern, true) and "9" in _say("en", pattern, true) and "Kämpfen" in _say("de", pattern, true))
	for when: Variant in [{}, {"mood": "bad"}, {"health": "purple"}, {"health": "low", "mood": "bad"}, {"against": "x", "fight": "start"},
			{"health": "low", "against": "boss", "bullets": "many"}, 5, null]:
		pattern.data["when"] = when
		_check("nothing to say about %s" % [when], _say("en", pattern) == "")
	pattern.data = {}
	_check("nor without anything", _say("en", pattern) == "")
	pattern = _pattern(&"danger", &"sing", {"health": "low"})
	_check("nor about an unknown answer", _say("en", pattern) == "")


func _is_fine(text: String, often: String, otherwise: String) -> bool:
	return (often in text and otherwise in text and text.ends_with(").") and not "{" in text and not "  " in text
		and text[0] == text[0].to_upper() and not "%" in text)


func _say(language: String, pattern: RefCounted, proof: bool = false) -> String:
	TranslationServer.set_locale(language)
	return _words.proof(pattern) if proof else _words.sentence(pattern)


func _pattern(question: StringName, answer: StringName, when: Dictionary) -> RefCounted:
	var pattern: RefCounted = load("res://scripts/tower/tower_finding.gd").new()
	pattern.kind = &"pattern"
	pattern.id = "%s:%s:%s" % [question, answer, when]
	pattern.share = 0.9
	pattern.other_share = 0.3
	pattern.notes = 23
	pattern.fights = 9
	pattern.data = {"question": String(question), "answer": String(answer), "when": when}
	return pattern
