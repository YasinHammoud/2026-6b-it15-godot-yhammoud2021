extends "res://scripts/dev/tower/notes_test_base.gd"
## Dev test (not part of the game): the sentences of personal patterns in both languages. A
## sentence is a situation and an answer; it checks all of them together, and prints every
## situation once and every answer once, for reading.
##   godot --headless --path . -s res://scripts/dev/tower/pattern_words_test.gd
## Exit code 1 when a check fails.

var _words: GDScript
var _table: GDScript


func _run() -> void:
	if not ResourceLoader.exists("res://scripts/tower/pattern_words.gd"):
		_check("patterns have words", false)
		return
	_words = load("res://scripts/tower/tower_words.gd")
	_table = load("res://scripts/tower/note_table.gd")
	var situations := _situations()
	_check("13 pieces and 70 pairs", situations.size() == 83)
	var bad: Array[String] = []
	var count: int = 0
	for question: StringName in _table.ANSWERS:
		for answer: StringName in _table.ANSWERS[question]:
			for when in situations:
				if when.keys().any(func(piece: String) -> bool: return StringName(piece) in _table.LEFT_OUT[question]):
					continue
				count += 1
				if not _is_fine(_pattern(question, answer, when)) or not _is_fine_always(_pattern(question, answer, when, 1.0, 0.0)):
					bad.append("%s:%s:%s" % [question, answer, when])
	_check("%d sentences are fine in both languages, also with 10 and 0 of 10 %s" % [count, bad.slice(0, 5)], bad.is_empty())
	_check_situations(situations)
	_check_answers()
	_check_rest()


func _situations() -> Array[Dictionary]:
	var singles: Array[Dictionary] = []
	for piece: StringName in _table.PIECES:
		for value: StringName in _table.PIECES[piece]:
			singles.append({String(piece): String(value)})
	var all := singles.duplicate()
	for i in singles.size():
		for j in range(i + 1, singles.size()):
			if singles[i].keys() != singles[j].keys():
				all.append(singles[i].merged(singles[j]))
	return all


## Also of pieces the search leaves out for a question: nothing of them is missing.
func _check_situations(situations: Array[Dictionary]) -> void:
	var seen := {"en": {}, "de": {}}
	for when in situations:
		for language: String in seen:
			var text := _say(language, _pattern(&"danger", &"walk", when))
			seen[language][text] = true
			print("     ", text)
	_check("83 situations: 83 sentences in both", seen.en.size() == 83 and seen.de.size() == 83 and not seen.en.has("") and not seen.de.has(""))


## Being hit is no answer, so all danger sentences but `walk`, which counts it, have to say that
## they are about the shots the player reacts to. So do the habits.
func _check_answers() -> void:
	for question: StringName in _table.ANSWERS:
		for answer: StringName in _table.ANSWERS[question]:
			for share: float in [0.9, 1.0]:
				var pattern := _pattern(question, answer, {"against": "boss"}, share)
				print("     %s\n     %s" % [_say("en", pattern), _say("de", pattern)])
				if question == &"danger":
					_check("  says whether hits count", ("you react to" in _say("en", pattern)) == (answer != &"walk")
						and ("du reagierst" in _say("de", pattern) or "du auf einen Schuss reagierst" in _say("de", pattern)) == (answer != &"walk"))
	for habit: Resource in load("res://data/tower/habit_list.tres").habits:
		if habit.question == &"danger":
			for gear: Dictionary in [{}, {"gun": "crossbow"}]:
				var finding: RefCounted = load("res://scripts/tower/tower_finding.gd").new()
				finding.kind = &"habit"
				finding.id = habit.id
				finding.share = 0.8
				finding.data = {"gear": gear}
				print("     %s\n     %s" % [_say("en", finding), _say("de", finding)])
				_check("  %s says whether hits count" % habit.id, ("you react to" in _say("en", finding)) == (not habit.with_hits)
					and ("reagierst" in _say("de", finding)) == (not habit.with_hits))


func _check_rest() -> void:
	var pattern := _pattern(&"danger", &"watch", {"health": "low"})
	_check("the proof", _say("en", pattern, true) == "From 23 moments in 9 fights." and _say("de", pattern, true) == "Aus 23 Momenten in 9 Kämpfen.")
	for when: Variant in [{}, {"mood": "bad"}, {"health": "purple"}, {"health": "low", "mood": "bad"}, {"against": "x", "fight": "start"},
			{"health": "low", "against": "x"}, {"health": "low", "against": "boss", "bullets": "many"}, 5, null]:
		pattern.data["when"] = when
		_check("nothing to say about %s" % [when], _say("en", pattern) == "")
	pattern.data = {}
	_check("nor without anything", _say("en", pattern) == "")
	pattern = _pattern(&"danger", &"sing", {"health": "low"})
	_check("nor about an unknown answer", _say("en", pattern) == "")


func _is_fine(pattern: RefCounted) -> bool:
	return _is_whole(pattern) and "9 of 10" in _say("en", pattern) and "(otherwise 3 of 10)" in _say("en", pattern) \
		and "9 von 10" in _say("de", pattern) and "(sonst 3 von 10)" in _say("de", pattern)


func _is_fine_always(pattern: RefCounted) -> bool:
	return _is_whole(pattern) and "almost always" in _say("en", pattern) and "(otherwise almost never)" in _say("en", pattern) \
		and "fast immer" in _say("de", pattern) and "(sonst fast nie)" in _say("de", pattern)


func _is_whole(pattern: RefCounted) -> bool:
	var texts := [_say("en", pattern), _say("de", pattern)]
	return texts[0] != texts[1] and not " you " in texts[1] and texts.all(func(text: String) -> bool:
		return text.ends_with(").") and text[0] == text[0].to_upper() and not "{" in text and not "  " in text and not "%" in text)


func _say(language: String, pattern: RefCounted, proof: bool = false) -> String:
	TranslationServer.set_locale(language)
	return _words.proof(pattern) if proof else _words.sentence(pattern)


func _pattern(question: StringName, answer: StringName, when: Dictionary, share: float = 0.9, other_share: float = 0.3) -> RefCounted:
	var pattern: RefCounted = load("res://scripts/tower/tower_finding.gd").new()
	pattern.kind = &"pattern"
	pattern.share = share
	pattern.other_share = other_share
	pattern.notes = 23
	pattern.fights = 9
	pattern.data = {"question": String(question), "answer": String(answer), "when": when}
	return pattern
