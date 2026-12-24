extends SceneTree
## Dev test (not part of the game): the proof that the tower knows who is playing. A scripted
## player with one style climbs through real rooms of all floors; the tower takes its notes,
## thinks, and has to name that style and never its opposite. Players without a style get no
## strong habit.
##   godot --headless --fixed-fps 120 --path . -s res://scripts/dev/tower/bot_test.gd -- --style dashes_through
## Options: --tries 10, --seed 1, --climbs 2, --rooms 2 and --bosses 0 (each per floor),
## --longest 75 (s), --out FOLDER (keeps every try's notes there, for bot_judge.gd). Start several
## styles at once, each with its own APPDATA. Without a style it prints their names.
## Watch and distance give only about one note per fight, so watch_once, saves_watch, keeps_far
## and keeps_close need climbs of real length to be known: --rooms 5 --bosses 1.
## Exit code 1 when a limit is missed.

## Style: what the bot does (see bot_player.gd; `place` is `likes` in bot_walk.gd), the habit
## the tower must find, and its opposite.
const STYLES: Dictionary = {
	"dashes_through": [{"danger": "through"}, "dashes_through", "walks_out"],
	"walks_out": [{"danger": "walk"}, "walks_out", "dashes_through"],
	"saved_by_watch": [{"danger": "watch"}, "saved_by_watch", ""],
	"saved_if_wound": [{"danger": "watch", "pays": false}, "saved_by_watch", ""],
	"watch_once": [{"watch": "once"}, "watch_once", "saves_watch"],
	"saves_watch": [{"watch": "saved"}, "saves_watch", "watch_once"],
	"keeps_far": [{"place": "far"}, "keeps_far", "keeps_close"],
	"keeps_close": [{"place": "close"}, "keeps_close", "keeps_far"],
	"behind_cover": [{"place": "cover"}, "behind_cover", ""],
	"along_walls": [{"place": "wall"}, "along_walls", ""],
	"random": [{}, "", ""],
	"middle": [{"place": "middle"}, "", ""],
	"still": [{"place": "still"}, "", ""],
	"door": [{"place": "door"}, "", ""],
	"careless": [{"danger": "nothing"}, "", ""],
	"low_watch": [{"danger": "through", "danger_low": "watch"}, "", ""],
}
## Of all tries, as in the design.
const LEAST_FOUND: float = 0.9
const STRONG: float = 0.5

var _started: bool = false
var _options := {"style": "", "tries": "10", "seed": "1", "climbs": "2", "rooms": "2", "bosses": "0", "longest": "75", "out": ""}


func _process(_delta: float) -> bool:
	if not _started:
		_started = true
		_run()
	return false


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	for i in range(0, args.size() - 1, 2):
		_options[args[i].trim_prefix("--")] = args[i + 1]
	var style: String = _options.style
	if OS.get_environment("APPDATA").to_lower().ends_with("appdata\\roaming"):
		print("FAIL this is the real user folder: set APPDATA to a scratch folder")
		quit(1)
		return
	if not STYLES.has(style):
		print("styles: ", ", ".join(STYLES.keys()))
		quit(1)
		return
	var tries: int = int(_options.tries)
	var found: int = 0
	var opposite: int = 0
	var calm: int = 0
	for i in tries:
		var judged: Array = await _try(style, int(_options.seed) + i)
		var habits: Array = judged.filter(func(f: RefCounted) -> bool: return f.proven and f.kind == &"habit")
		var names: Array = habits.map(func(f: RefCounted) -> String: return String(f.id))
		found += int(STYLES[style][1] in names)
		opposite += int(STYLES[style][2] in names)
		calm += int(not habits.any(func(f: RefCounted) -> bool: return f.strength > STRONG))
	var failed: bool = false
	if STYLES[style][1] != "":
		failed = found < ceili(tries * LEAST_FOUND) or opposite > 0
		print("%s %s: found in %d of %d, its opposite in %d" % ["FAIL" if failed else "ok  ", style, found, tries, opposite])
	elif style != "low_watch":
		failed = calm < ceili(tries * LEAST_FOUND)
		print("%s %s: no strong habit in %d of %d" % ["FAIL" if failed else "ok  ", style, calm, tries])
	print("FAILED" if failed else "ALL PASSED")
	quit(1 if failed else 0)


## What the tower makes of one new player.
func _try(style: String, number: int) -> Array:
	seed(hash("%s %d" % [style, number]))
	var unlocks: Node = root.get_node(^"Unlocks")
	var memory: Node = root.get_node(^"TowerMemory")
	unlocks.use_normal_save()
	unlocks.save()
	unlocks.start_tower_save()
	var climb: RefCounted = load("res://scripts/dev/tower/bot_climb.gd").new(self)
	climb.rooms_per_floor = int(_options.rooms)
	climb.bosses_per_floor = int(_options.bosses)
	climb.longest_fight = float(_options.longest)
	var bot: RefCounted = load("res://scripts/dev/tower/bot_player.gd").new()
	bot.with_keys = randf() < 0.5
	var wishes: Dictionary = STYLES[style][0]
	for wish: String in wishes:
		if wish == "place":
			bot.walk.likes = wishes[wish]
		else:
			bot.set(wish, wishes[wish])
	for i in int(_options.climbs):
		await climb.play(bot, wishes.get("danger") == "watch" or wishes.has("danger_low"))
	while memory.is_thinking():
		await process_frame
	var said: PackedStringArray = []
	for finding: RefCounted in memory.last_judged:
		if finding.proven:
			said.append("%s %.2f/%.2f" % [finding.id, finding.share, finding.strength])
	var notes: int = 0
	for played: Dictionary in memory.climbs:
		notes += played.notes.size()
	print("%s %d: %d notes, %d hits, %d deaths, did %s, %s -> %s" % [style, number, notes, climb.hits, climb.deaths, bot.did, climb.gear, ", ".join(said)])
	if _options.out != "":
		_keep(style, number, climb, bot, memory)
	return memory.last_judged.duplicate()


## Everything needed to judge this try again without playing it again.
func _keep(style: String, number: int, climb: RefCounted, bot: RefCounted, memory: Node) -> void:
	var climbs: Array = []
	for played: Dictionary in memory.climbs:
		var data := played.duplicate()
		data.notes = played.notes.map(func(note: RefCounted) -> Dictionary: return note.to_data())
		climbs.append(data)
	var kept := {"style": style, "seed": number, "keys": bot.with_keys, "gear": climb.gear, "fights": climb.fights,
		"discarded": climb.discarded, "climbs": climbs}
	DirAccess.make_dir_recursive_absolute(_options.out)
	var file := FileAccess.open(String(_options.out).path_join("%s_%d.json" % [style, number]), FileAccess.WRITE)
	file.store_string(JSON.stringify(kept))
