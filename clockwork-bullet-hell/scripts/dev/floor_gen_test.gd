extends SceneTree
## Dev test (not part of the game): builds many floors the way a run does and checks them.
##   godot --headless --path . -s res://scripts/dev/floor_gen_test.gd -- --runs 200
## Per floor: one start and one boss room, no room used twice, every room has a door spot
## towards each neighbour, and every room can be walked to from the start. Prints how often
## each room shows up and the floor sizes; exit code 1 when a floor is broken.

var _runs: int = 200


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var i := args.find("--runs")
	if i >= 0 and i + 1 < args.size():
		_runs = int(args[i + 1])


func _process(_delta: float) -> bool:
	var stage: Node = (load("res://scenes/stages/stage.tscn") as PackedScene).instantiate()
	root.add_child(stage)
	var counts: Dictionary = {}
	var sizes: Dictionary = {}
	var broken: int = 0
	var start: Node = stage.get_node(^"Rooms/StartRoom")
	for run in _runs:
		var rng := RandomNumberGenerator.new()
		rng.seed = 1000 + run
		var floor: Dictionary = stage.build_floor(rng)
		var problems: Array[String] = _check(floor, stage, start)
		if not problems.is_empty():
			broken += 1
			print("seed %d: %s" % [1000 + run, ", ".join(problems)])
		for r: Node in floor.values():
			counts[r.name] = counts.get(r.name, 0) + 1
		var box := Rect2i(floor.keys()[0], Vector2i.ONE)
		for c: Vector2i in floor.keys():
			box = box.expand(c).expand(c + Vector2i.ONE)
		var key := "%dx%d" % [box.size.x, box.size.y]
		sizes[key] = sizes.get(key, 0) + 1
	print("%d floors, %d broken" % [_runs, broken])
	var names: Array = counts.keys().map(func(n: StringName) -> String: return String(n))
	names.sort()
	for n in names:
		print("  %-18s in %3d floors" % [n, counts[n]])
	print("  floor sizes (cells): ", sizes)
	quit(1 if broken > 0 else 0)
	return true


func _check(floor: Dictionary, stage: Node, start: Node) -> Array[String]:
	var problems: Array[String] = []
	var bosses := floor.values().filter(func(r: Node) -> bool: return r.get_parent().name == "BossRooms")
	if floor.find_key(start) == null:
		problems.append("no start room")
	if bosses.size() != 1:
		problems.append("%d boss rooms" % bosses.size())
	var seen: Dictionary = {}
	for r: Node in floor.values():
		if seen.has(r):
			problems.append("%s used twice" % r.name)
		seen[r] = true
	var steps: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
	for c: Vector2i in floor:
		for side in 4:  # RoomWalls.WallSide order: top, bottom, left, right
			if floor.has(c + steps[side]) and not floor[c].has_door_spot(side):
				problems.append("%s has no %s door towards its neighbour" % [floor[c].name, ["top", "bottom", "left", "right"][side]])
	var reached: Dictionary = {floor.find_key(start): true}
	var todo: Array = reached.keys()
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		for s in steps:
			if floor.has(c + s) and not reached.has(c + s):
				reached[c + s] = true
				todo.append(c + s)
	if reached.size() != floor.size():
		problems.append("%d rooms can't be reached" % (floor.size() - reached.size()))
	return problems
