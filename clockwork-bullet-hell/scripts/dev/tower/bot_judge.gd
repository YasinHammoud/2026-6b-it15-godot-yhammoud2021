extends SceneTree
## Dev tool (not part of the game): judges the notes that bot_test.gd kept with --out again, with
## the rules as they are now, without playing. Per style: how often every habit is proven, the
## shares behind it, the amount of notes, and with --patterns yes the personal patterns.
##   godot --headless --path . -s res://scripts/dev/tower/bot_judge.gd -- --in FOLDER
## Options: --style NAME (only this one), --first N (only the first N fights of a player, as in
## the very first report), --from and --to (seeds), --patterns yes, --shares yes (percentiles),
## --floors yes (how often every answer was given, on each floor and against bosses),
## --why HABIT (the numbers of this one for every player).

const NOTE := "res://scripts/tower/moment_note.gd"
const LIST := "res://data/tower/habit_list.tres"
const RULES := "res://data/tower/proof_rules.tres"

var _started: bool = false
var _options := {"in": "", "style": "", "first": "0", "from": "0", "to": "999999", "patterns": "no", "shares": "no", "floors": "no", "why": ""}


func _process(_delta: float) -> bool:
	if not _started:
		_started = true
		_run()
		quit()
	return false


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	for i in range(0, args.size() - 1, 2):
		_options[args[i].trim_prefix("--")] = args[i + 1]
	var players: Dictionary = {}
	for file in DirAccess.get_files_at(_options.in):
		var kept: Variant = JSON.parse_string(FileAccess.get_file_as_string(String(_options.in).path_join(file)))
		if not kept is Dictionary or (_options.style != "" and kept.style != _options.style):
			continue
		if int(kept.seed) >= int(_options.from) and int(kept.seed) <= int(_options.to):
			players.get_or_add(kept.style, []).append(kept)
	for style: String in players:
		_report(style, players[style])


func _report(style: String, players: Array) -> void:
	var proven: Dictionary = {}
	var strong: Dictionary = {}
	var shares: Dictionary = {}
	var amounts: Dictionary = {}
	var patterns: Dictionary = {}
	var any_habit: int = 0
	var any_pattern: int = 0
	var fights: int = 0
	var hits: int = 0
	var seconds: float = 0.0
	for player: Dictionary in players:
		for fight: Dictionary in player.fights:
			hits += int(fight.get("hits", 0))
			seconds += fight.seconds
		var climbs := _climbs(player)
		var ages: Array[int] = []
		for c in climbs.size():
			ages.append(climbs.size() - 1 - c)
			fights += climbs[c]["fights"]
			for note: RefCounted in climbs[c]["notes"]:
				amounts[note.question] = amounts.get(note.question, 0) + 1
		var judged: Array = load("res://scripts/tower/habit_judge.gd").judge(climbs, ages, load(LIST), load(RULES))
		var has_habit: bool = false
		for habit: RefCounted in judged:
			if habit.id == StringName(_options.why):
				print("   %s %d: share %.2f, strength %.2f, %d notes, %d fights, %s" % [style, int(player.seed), habit.share, habit.strength, habit.notes,
					habit.fights, "proven" if habit.proven else habit.reason])
			shares.get_or_add(habit.id, []).append(habit.share if habit.notes > 0 else -1.0)
			if habit.proven:
				has_habit = true
				proven[habit.id] = proven.get(habit.id, 0) + 1
				strong[habit.id] = strong.get(habit.id, 0) + int(habit.strength > 0.5)
		any_habit += int(has_habit)
		if _options.patterns == "yes":
			var found: Array = load("res://scripts/tower/pattern_search.gd").search(climbs, ages, judged, load(RULES), climbs[-1]["number"])
			found = found.filter(func(f: RefCounted) -> bool: return f.proven)
			any_pattern += int(not found.is_empty())
			for pattern: RefCounted in found:
				patterns[pattern.id] = patterns.get(pattern.id, 0) + 1
	print("%s: %d players, %d with a habit, proven (strong) %s" % [style, players.size(), any_habit, ", ".join(proven.keys().map(
		func(id: StringName) -> String: return "%s %d (%d)" % [id, proven[id], strong[id]]))])
	print("   hits per fight %.1f, seconds per fight %.0f" % [float(hits) / fights, seconds / fights])
	print("   notes per fight: ", ", ".join(amounts.keys().map(func(q: StringName) -> String: return "%s %.1f" % [q, float(amounts[q]) / fights])))
	if _options.patterns == "yes":
		print("   %d with a pattern: %s" % [any_pattern, patterns])
	if _options.floors == "yes":
		_report_floors(players)
	if _options.shares == "yes":
		for id: StringName in shares:
			var known: Array = shares[id].filter(func(share: float) -> bool: return share >= 0.0)
			known.sort()
			if not known.is_empty():
				print("   %-15s share: least %.2f, 10%% %.2f, middle %.2f, 90%% %.2f, most %.2f" % [id, known[0], known[int(known.size() * 0.1)],
					known[known.size() / 2], known[int(known.size() * 0.9)], known[-1]])


## Every fight one vote, as in HabitJudge, but without any age.
func _report_floors(players: Array) -> void:
	var sums: Dictionary = {}
	for player: Dictionary in players:
		var votes: Dictionary = {}  # climb, fight -> question -> answer -> count
		for c in player.climbs.size():
			for note: Dictionary in player.climbs[c].notes:
				if note.answer != "none":
					var answers: Dictionary = votes.get_or_add(Vector2i(c, int(note.fight)), {}).get_or_add(note.question, {})
					answers[note.answer] = answers.get(note.answer, 0) + 1
		for fight: Dictionary in player.fights:
			var place: String = "bosses" if fight.boss else String(fight.room).get_slice("_", 0)
			var questions: Dictionary = votes.get(Vector2i(int(fight.climb), int(fight.fight)), {})
			for question: String in questions:
				var all: int = 0
				for answer: String in questions[question]:
					all += questions[question][answer]
				var sum: Dictionary = sums.get_or_add(question, {}).get_or_add(place, {"fights": 0})
				sum["fights"] += 1
				for answer: String in questions[question]:
					sum[answer] = sum.get(answer, 0.0) + float(questions[question][answer]) / all
	for question: String in sums:
		for place: String in sums[question]:
			var sum: Dictionary = sums[question][place]
			print("   %-9s %-7s %4d fights: %s" % [question, place, sum["fights"], ", ".join(sum.keys().filter(func(k: String) -> bool:
				return k != "fights").map(func(k: String) -> String: return "%s %.2f" % [k, sum[k] / sum["fights"]]))])


## As TowerMemory passes them on.
func _climbs(player: Dictionary) -> Array[Dictionary]:
	var climbs: Array[Dictionary] = []
	var left: int = int(_options.first)
	for kept: Dictionary in player.climbs:
		var most: int = 1000000 if left == 0 else left
		var notes := Array([], TYPE_OBJECT, &"RefCounted", load(NOTE))
		var last: int = 0
		for data: Dictionary in kept.notes:
			var note: RefCounted = load(NOTE).from_data(data)
			if note.fight < most:
				notes.append(note)
				last = note.fight + 1
		if notes.is_empty():
			break
		climbs.append({"number": climbs.size() + 1, "closed": true, "fights": last, "notes": notes})
		if left > 0:
			left -= last
			if left <= 0:
				break
	return climbs
