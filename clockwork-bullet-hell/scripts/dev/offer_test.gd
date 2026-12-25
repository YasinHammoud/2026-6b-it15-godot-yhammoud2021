extends SceneTree
## Dev test (not part of the game): no offer shows a fitting you wear or one that already lies
## on the floor, and every offer is a real choice.
##   godot --headless --path . -s res://scripts/dev/offer_test.gd -- --floor 1 --tries 12
## Builds real floors with every watch tier, wears random fittings, walks into the treasure
## room, the shop and the surprise rooms in a random order, opens the boss's reward and takes
## one fitting of each. Set APPDATA to a scratch folder first. Exit code 1 when a check fails.

const SCENES: Array[String] = ["res://scenes/main.tscn", "res://scenes/main_2.tscn", "res://scenes/main_3.tscn"]
const WATCHES: Array[String] = ["pocket_bellows", "gearheart", "mainspring_heart"]
const FITTINGS := "res://data/fittings/"

var _started: bool = false
var _wrong: Dictionary[String, int] = {}
var _offers: int = 0
var _on_sale: int = 0


func _process(_delta: float) -> bool:
	if not _started:
		_started = true
		_run()
	return false


func _run() -> void:
	if OS.get_environment("APPDATA").to_lower().ends_with("appdata\\roaming"):
		print("FAIL this is the real user folder: set APPDATA to a scratch folder")
		quit(1)
		return
	var level: int = int(_option("--floor", "1"))
	for i in int(_option("--tries", "12")):
		await _floor(level, WATCHES[i % WATCHES.size()])
	print("floor %d: %d offers, %d shop fittings, wrong: %s" % [level, _offers, _on_sale, _wrong])
	if _offers == 0 or _on_sale == 0:
		_wrong["nothing dealt"] = 1
	print("ALL PASSED" if _wrong.is_empty() else "FAILED")
	quit(0 if _wrong.is_empty() else 1)


func _option(name: String, normal: String) -> String:
	var args := OS.get_cmdline_user_args()
	var at := args.find(name)
	return args[at + 1] if at >= 0 and at + 1 < args.size() else normal


func _floor(level: int, watch: String) -> void:
	var unlocks: Node = root.get_node(^"Unlocks")
	unlocks.dev_unlock_all(true)
	unlocks.select(load("res://data/unlocks/%s.tres" % watch))
	change_scene_to_file(SCENES[level - 1])
	for i in 6:
		await physics_frame
	root.get_node(^"GameState").stage_number = level
	var stage: Node = current_scene.find_child("Stage*", true, false)
	var player: Node = get_first_node_in_group(&"player")
	player.health.god_mode = true
	_wear_some(player.fittings)
	var rooms: Array = stage._floor.keys().filter(func(at: Vector2i) -> bool: return _offer_in(stage._floor[at]) != null or stage._floor[at].has_node(^"Props/Fitting"))
	rooms.shuffle()
	for at: Vector2i in rooms:
		var room: Node = stage._floor[at]
		if room.has_node(^"Props/BossReward"):
			room.get_node(^"Props/BossReward").open()  # without the boss fight
		else:
			stage._enter_room(at, -1)
			for i in 3:
				await physics_frame
			if room.has_node(^"Props/BellReward"):
				room.get_node(^"Props/BellReward").open()
		await physics_frame
		_check_floor(player.fittings, watch)
		_take_one(room, player)
		await physics_frame
		await physics_frame
		_check_floor(player.fittings, watch)


func _offer_in(room: Node) -> Node:
	for path: NodePath in [^"Props/FittingOffer", ^"Props/BossReward", ^"Props/BellReward", ^"Props/TimeLender/Offers"]:
		if room.has_node(path):
			return room.get_node(path)
	return null


func _wear_some(slots: Node) -> void:
	var files := Array(DirAccess.get_files_at(FITTINGS)).filter(func(f: String) -> bool: return f.ends_with(".tres") and not f.ends_with("_table.tres"))
	files.shuffle()
	for file: String in files.slice(0, 14):
		var fitting: Resource = load(FITTINGS + file)
		if slots.can_fit(fitting):
			slots.fit(fitting.tuned if fitting.tuned and randf() < 0.3 else fitting)


## Everything on show on the whole floor: nothing worn, nothing twice.
func _check_floor(slots: Node, watch: String) -> void:
	var seen: Array[StringName] = []
	for thing: Node in get_nodes_in_group(&"interactables"):
		var shown: Resource = thing.fitting if &"fitting" in thing else (thing.fitting_for_sale() if thing.has_method(&"fitting_for_sale") else null)
		if shown == null:
			continue
		if slots.has(shown):
			_note("%s worn and on show" % shown.id)
		if shown.id in seen:
			_note("%s on show twice (%s)" % [shown.id, watch])
		if not slots.can_fit(shown):
			_note("%s doesn't fit" % shown.id)
		seen.append(shown.id)


func _take_one(room: Node, player: Node) -> void:
	if room.has_node(^"Props/Fitting"):
		var pedestal: Node = room.get_node(^"Props/Fitting")
		if pedestal.fitting_for_sale() == null:
			_note("empty pedestal")
			return
		_on_sale += 1
		root.get_node(^"GameState").cogs = 500
		pedestal.interact(player)
		if pedestal.fitting_for_sale() != null:
			_note("not sold")
		return
	var offer: Node = _offer_in(room)
	var choices := offer.get_children().filter(func(c: Node) -> bool: return not c.is_queued_for_deletion() and &"fitting" in c)
	_offers += 1
	var wanted: int = 3 if offer.name == &"BellReward" else 2
	if choices.size() < wanted or choices.any(func(c: Node) -> bool: return c.fitting == null):
		_note("%s with %d choices" % [offer.name, choices.size()])
	if not choices.is_empty():
		choices.pick_random().interact(player)


func _note(what: String) -> void:
	_wrong[what] = _wrong.get(what, 0) + 1
