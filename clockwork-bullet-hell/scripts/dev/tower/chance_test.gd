extends "res://scripts/dev/tower/habit_test.gd"
## Dev test (not part of the game): a player without a style gets no habits, and one with a
## style does. Made-up players, each 2 climbs of 12 fights. Prints how often a habit is proven.
##   godot --headless --path . -s res://scripts/dev/tower/chance_test.gd
## Exit code 1 when a check fails.

const RANDOM_PLAYERS := 200
const STYLE_PLAYERS := 100
const STYLE_QUESTIONS: Array[StringName] = [&"danger", &"watch"]
## Notes of one fight, from and to.
const NOTES_PER_FIGHT := {&"danger": [3, 10], &"watch": [1, 4]}

var _rng := RandomNumberGenerator.new()


func _run() -> void:
	_rng.seed = 21
	_check_chance()
	_check_sure()
	_check_recent_fight()
	_check_showing()
	_check_rounding()
	for ready: float in [1.0, 0.5]:
		_check_random_players(ready)
		for habit: Resource in load(LIST).habits:
			if habit.question in STYLE_QUESTIONS:
				_check_style(habit, ready)


func _check_chance() -> void:
	var two: Array = [&"watch", &"walk"]
	var fight := _answers(&"watch", 6, &"danger", two) + _answers(&"walk", 4, &"danger", two)
	var habit: RefCounted = _judge([_repeat(fight, 8)])["saved_by_watch"]
	_check("6 of 10 is little when there were only two answers: %s" % habit.reason, not habit.proven and habit.strength == 0.0
		and "chance" in habit.reason)
	habit = _judge([_repeat(_answers(&"watch", 6) + _answers(&"walk", 4), 8)])["saved_by_watch"]
	_check("and enough with four (%.2f)" % habit.strength, habit.proven and is_equal_approx(habit.strength, 2.0 / 3.0))
	habit = _judge([_repeat(_answers(&"watch", 8, &"danger", two) + _answers(&"walk", 2, &"danger", two), 8)])["saved_by_watch"]
	_check("full strength moves up as far as the beginning (%.2f)" % habit.strength, habit.proven and is_equal_approx(habit.strength, 0.5))
	var three: Array = [&"watch", &"walk", &"away"]
	fight = _answers(&"watch", 5, &"danger", three) + _answers(&"walk", 5, &"danger", three)
	habit = _judge([_repeat(fight, 4) + _repeat(_answers(&"watch", 5, &"danger", two) + _answers(&"walk", 5, &"danger", two), 4)])["saved_by_watch"]
	_check("chance is an average: %s" % habit.reason, not habit.proven and "0.57" in habit.reason)
	habit = _judge([_repeat(_answers(&"wall", 6, &"spot") + _answers(&"floor", 4, &"spot"), 8)])["along_walls"]
	_check("spots are not measured against chance", habit.proven)
	for case: Array in [[0.3, true], [0.6, false]]:  # 7 of 10 far
		var notes := _answers(&"far", 7, &"distance") + _answers(&"middle", 3, &"distance")
		for note: RefCounted in notes:
			note.chances.assign({&"close": 0.1, &"middle": 0.9 - case[0], &"far": case[0]})
		habit = _judge([_repeat(notes, 8)])["keeps_far"]
		_check("7 of 10 far where %.0f percent of the room was far: %s (chance %.2f)" % [100 * case[0], "a habit" if case[1] else "none", habit.chance],
			habit.proven == case[1] and is_equal_approx(habit.chance, case[0]))


func _check_sure() -> void:
	var habit: RefCounted = _judge([_repeat(_answers(&"far", 6, &"distance"), 6) + _repeat(_answers(&"middle", 6, &"distance"), 4)])["keeps_far"]
	_check("6 of 10 fights far, the others not at all: %s" % habit.reason, not habit.proven and habit.strength > 0.0
		and "sure" in habit.reason)
	habit = _judge([_repeat(_answers(&"far", 6, &"distance") + _answers(&"middle", 4, &"distance"), 10)])["keeps_far"]
	_check("6 of 10 in every fight: sure", habit.proven)
	habit = _judge([_repeat(_answers(&"far", 6, &"distance"), 60) + _repeat(_answers(&"middle", 6, &"distance"), 40)])["keeps_far"]
	_check("60 of 100 fights: sure too", habit.proven)


## One new fight must not outvote all the old ones, however weak they have become.
func _check_recent_fight() -> void:
	for old: Array in [[5, 1, 3], [8, 1, 4], [8, 2, 6], [5, 4, 7]]:  # fights, notes in each, climbs between
		var climbs := [_repeat(_answers(&"walk", old[1]), old[0])] + _repeat([], old[2]) + [[_answers(&"watch", 8)]]
		var habit: RefCounted = _judge(climbs)["saved_by_watch"]
		_check("%d old fights of %d notes, %d climbs between, 1 new fight of 8: %s" % (old + [habit.reason]),
			not habit.proven and "recent" in habit.reason)
	var climbs := [_repeat(_answers(&"walk", 6), 6)] + _repeat([], 6) + [_repeat(_answers(&"watch", 6), 6)]
	_check("6 new fights are enough", _judge(climbs)["saved_by_watch"].proven)


## However strong two fights are: a habit shows again and again.
func _check_showing() -> void:
	var old := [_repeat(_answers(&"walk", 2), 5)] + _repeat([], 4)
	var habit: RefCounted = _judge(old + [_repeat(_answers(&"watch", 8), 2)])["saved_by_watch"]
	_check("5 old fights without the watch, 4 climbs, 2 new ones with it: %s" % habit.reason,
		not habit.proven and "only 2 of 4 fights show it" in habit.reason)
	_check("4 new ones with it are enough", _judge(old + [_repeat(_answers(&"watch", 8), 4)])["saved_by_watch"].proven)
	var hardly := _answers(&"watch", 3) + _answers(&"walk", 7)
	habit = _judge([_repeat(_answers(&"watch", 10), 3) + _repeat(hardly, 5)])["saved_by_watch"]
	_check("a fight with 3 of 10 doesn't show it: %s" % habit.reason, not habit.proven and "only 3 of 4 fights show it" in habit.reason)

## Sums of weights are never quite exact.
func _check_rounding() -> void:
	var over: int = 0
	var begun: int = 0
	for new in range(1, 13):
		for old in range(0, 13):
			var edge := _answers(&"once", 9, &"watch") + _answers(&"between", 11, &"watch")
			var climbs := [_repeat(edge, old), _repeat(edge, 6), _repeat(edge, new)]
			for climb: Array in climbs:
				for f in climb.size():
					climb[f] = climb[f] + _answers(&"far", _rng.randi_range(1, 12), &"distance")
			var found := _judge(climbs)
			over += int(found["keeps_far"].share > 1.0)
			begun += int(found["watch_once"].proven or found["watch_once"].strength > 0.0)
	_check("a share is never above 1 (%d of 156 were)" % over, over == 0)
	_check("a share where the habit begins never proves it (%d of 156 did)" % begun, begun == 0)


func _check_random_players(ready: float) -> void:
	var proven := {}
	var strongest := {}
	for i in RANDOM_PLAYERS:
		var found := _judge(_climbs(ready, null))
		for habit: Resource in load(LIST).habits:
			if habit.question in STYLE_QUESTIONS:
				var id := String(habit.id)
				proven[id] = proven.get(id, 0) + int(found[id].proven)
				strongest[id] = maxf(strongest.get(id, 0.0), found[id].strength)
	for id: String in proven:
		_check("no style, dash and watch ready %.1f: %s proven for %d of %d, strength at most %.2f" % [
			ready, id, proven[id], RANDOM_PLAYERS, strongest[id]], proven[id] <= 6 and strongest[id] <= 0.3)


func _check_style(habit: Resource, ready: float) -> void:
	var id := String(habit.id)
	var proven: int = 0
	var others := {}
	for i in STYLE_PLAYERS:
		var found := _judge(_climbs(ready, habit))
		for other: String in found:
			if other == id:
				proven += int(found[id].proven)
			elif found[other].proven:
				others[other] = others.get(other, 0) + 1
	_check("style %s, ready %.1f: proven for %d of %d, others %s" % [id, ready, proven, STYLE_PLAYERS, others], proven >= 95)
	_check("never its opposite", others.get(String(habit.opposite), 0) == 0)


## `style` is the habit that decides 80 percent of the answers it can; the rest is random.
func _climbs(ready: float, style: Resource) -> Array:
	var climbs := []
	for c in 2:
		var fights := []
		for f in 12:
			var fight := []
			for question: StringName in STYLE_QUESTIONS:
				for n in _rng.randi_range(NOTES_PER_FIGHT[question][0], NOTES_PER_FIGHT[question][1]):
					fight += _choice(question, ready, style)
			fights.append(fight)
		climbs.append(fights)
	return climbs


## Empty if there was only one answer left.
func _choice(question: StringName, ready: float, style: Resource) -> Array:
	var possible: Array = ANSWERS[question].duplicate()
	if question == &"danger" and _rng.randf() >= ready:
		possible.erase(&"through")
		possible.erase(&"away")
	if question == &"danger" and _rng.randf() >= ready:
		possible.erase(&"watch")
	if possible.size() < 2:
		return []
	var answer: StringName = possible[_rng.randi() % possible.size()]
	if style and style.question == question and style.answers[0] in possible and _rng.randf() < 0.8:
		answer = style.answers[0]
	return _answers(answer, 1, question, possible)
