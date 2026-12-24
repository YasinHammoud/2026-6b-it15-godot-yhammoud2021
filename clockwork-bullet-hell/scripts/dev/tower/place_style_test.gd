extends SceneTree
## Dev test (not part of the game): does the tower learn where the player likes to fight, and not
## which enemies and rooms they met? The scripted players of bot_test.gd in real rooms. Players
## who don't care must get no habit about distance, walls or cover, not even on one floor alone;
## who keeps far or close on purpose must be recognised.
##   godot --headless --fixed-fps 120 --path . -s res://scripts/dev/tower/place_style_test.gd -- --likes any --floors 0
## Options: --likes any (or close, far, cover, wall, middle, still, door: see bot_walk.gd),
## --floors 0,1,2, --climbs 1, --rooms 15 (per floor), --seed 1, --longest 40 (s per fight).
## At the end: the distances per enemy, given and by chance. Exit code 1 when a limit is missed.

const TRACKER := "res://scenes/tower/habit_tracker.tscn"
const EXPECTED: Dictionary[String, String] = {"far": "keeps_far", "close": "keeps_close", "wall": "along_walls", "cover": "behind_cover"}
const HABITS: Array[String] = ["keeps_far", "keeps_close", "along_walls", "behind_cover"]
const DISTANCES: Array[StringName] = [&"close", &"middle", &"far"]

var _started: bool = false
var _options := {"likes": "any", "floors": "0", "climbs": "1", "rooms": "15", "seed": "1", "longest": "40"}
## Enemy -> [notes, given close, middle, far, by chance close, middle, far].
var _by_enemy: Dictionary[String, Array] = {}


func _process(_delta: float) -> bool:
	if not _started:
		_started = true
		_run()
	return false


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	for i in range(0, args.size() - 1, 2):
		_options[args[i].trim_prefix("--")] = args[i + 1]
	if OS.get_environment("APPDATA").to_lower().ends_with("appdata\\roaming"):
		print("FAIL this is the real user folder: set APPDATA to a scratch folder")
		quit(1)
		return
	node_added.connect(_listen)
	seed(hash("place %s %s" % [_options.likes, _options.seed]))
	var unlocks: Node = root.get_node(^"Unlocks")
	var memory: Node = root.get_node(^"TowerMemory")
	unlocks.use_normal_save()
	unlocks.save()
	unlocks.start_tower_save()
	var climb: RefCounted = load("res://scripts/dev/tower/bot_climb.gd").new(self)
	climb.floors.assign(Array(_options.floors.split(",")).map(func(number: String) -> int: return int(number)))
	climb.rooms_per_floor = int(_options.rooms)
	climb.longest_fight = float(_options.longest)
	var bot: RefCounted = load("res://scripts/dev/tower/bot_player.gd").new()
	bot.with_keys = int(_options.seed) % 2 == 0
	bot.walk.likes = _options.likes
	for i in int(_options.climbs):
		await climb.play(bot, false)
	while memory.is_thinking():
		await process_frame
	for enemy in _by_enemy:
		var row := _by_enemy[enemy]
		print("enemy %-20s %3d notes, close %.2f middle %.2f far %.2f, by chance %.2f %.2f %.2f" % ([enemy, row[0]]
			+ row.slice(1).map(func(sum: float) -> float: return sum / row[0])))
	print("%s on floors %s: %d fights, %d hits, %d deaths" % [_options.likes, _options.floors, climb.fights.size(), climb.hits, climb.deaths])
	quit(0 if _judge(memory.last_judged) else 1)


func _judge(findings: Array) -> bool:
	var good: bool = true
	var wanted: String = EXPECTED.get(_options.likes, "")
	for finding: RefCounted in findings:
		var id := String(finding.id)
		if id not in HABITS or (wanted != "" and id != wanted and not id.begins_with("keeps_")):
			continue
		var fine: bool = finding.proven == (id == wanted)
		good = good and fine
		var habit: Resource = load("res://data/tower/habit_list.tres").find(finding.id)
		var needs: float = maxf(habit.begin, finding.chance + habit.over_chance) if habit.over_chance > 0.0 else habit.begin
		print("%s %s %s: share %.2f, needs %.2f, %d notes in %d fights. %s" % ["ok  " if fine else "FAIL", id,
			"proven" if finding.proven else "not proven", finding.share, needs, finding.notes, finding.fights, finding.reason])
	print("ALL PASSED" if good else "FAILED")
	return good


## Every climb has its own tracker.
func _listen(node: Node) -> void:
	if node.scene_file_path == TRACKER:
		node.noted.connect(_count.bind(node))


func _count(note: RefCounted, tracker: Node) -> void:
	if note.question != &"distance" or not is_instance_valid(tracker.place._distance.nearest):
		return
	var enemy: String = tracker.place._distance.nearest.scene_file_path.get_file().get_basename()
	var row: Array = _by_enemy.get_or_add(enemy, [0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
	row[0] += 1
	for i in 3:
		row[1 + i] += float(note.answer == DISTANCES[i])
		row[4 + i] += note.chances.get(DISTANCES[i], 0.0)
