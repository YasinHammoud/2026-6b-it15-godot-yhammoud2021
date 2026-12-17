@tool
extends RefCounted
## Checks one stage as a whole: can every placed floor plan be filled with the rooms'
## door spots (same rule as FloorBuilder), can random floors from its recipe be filled,
## and do rooms overlap in it. `unplaced()` lists room scenes no stage uses.
## Returns [{level, text, node}].

const Registry := preload("res://addons/room_tools/stage_registry.gd")
const INFO := 0
const WARN := 1
const ERROR := 2
const MAX_PLAN := Vector2i(5, 5)
const SIDE_NAMES: Array[String] = ["top", "bottom", "left", "right"]
const GENERATOR_RUNS := 300

var issues: Array[Dictionary] = []


## `rooms` from StageRegistry.rooms(stage_path); `info` maps scene path -> {size, doors}.
func check(rooms: Array[Dictionary], info: Dictionary, stage_path: String = Registry.STAGE_PATH) -> Array[Dictionary]:
	var pools: Dictionary = {}
	for room in rooms:
		if not pools.has(room.kind):
			pools[room.kind] = []
		(pools[room.kind] as Array).append(int(info[room.scene].doors))
	for plan in Registry.floor_plans(stage_path):
		_check_plan(plan, pools)
	_check_generator(pools, Registry.recipe(stage_path))
	_check_overlaps(rooms, info)
	return issues


## Room scenes that no stage places (`all_rooms` from StageRegistry.all_rooms()).
func unplaced(all_rooms: Array[Dictionary]) -> Array[Dictionary]:
	var placed := all_rooms.map(func(r: Dictionary) -> String: return r.scene)
	for path in Registry.room_scenes():
		if not placed.has(path):
			_add(WARN, "%s is not placed in any stage: it never shows up in a run" % path.get_file())
	return issues


func _check_plan(plan: Dictionary, pools: Dictionary) -> void:
	var slots: Dictionary = plan.slots
	var span := Vector2i.ZERO
	for cell: Vector2i in slots:
		span = span.max(cell + Vector2i.ONE)
	if span.x > MAX_PLAN.x or span.y > MAX_PLAN.y:
		_add(ERROR, "%s is %dx%d cells; the minimap fits 5x5" % [plan.name, span.x, span.y])
	var thin: Array[String] = []
	for cell: Vector2i in slots:
		var needed := _needed(cell, slots)
		var fits := _fitting(pools.get(slots[cell], []), needed).size()
		if fits == 0:
			_add(ERROR, "%s: no %s room has doors %s (slot %s)" % [plan.name, slots[cell], _sides(needed), cell])
		elif fits == 1 and slots[cell] == "fight":
			thin.append("%s needs %s" % [cell, _sides(needed)])
	var order: Array = slots.keys()
	order.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return (pools.get(slots[a], []) as Array).size() < (pools.get(slots[b], []) as Array).size())
	if not _fill(order, 0, slots, pools, {}):
		_add(ERROR, "%s can't be filled: not enough different rooms with the right doors" % plan.name)
	elif thin.is_empty():
		_add(INFO, "%s fills fine" % plan.name)
	else:
		_add(INFO, "%s fills, but only one fight room fits slot %s" % [plan.name, ", ".join(thin)])


## Makes GENERATOR_RUNS random layouts (fixed seed) and counts how many the rooms can fill.
## Gaps name the door combinations no fight room (or not enough of them) has.
func _check_generator(pools: Dictionary, recipe: FloorRecipe) -> void:
	if recipe == null:
		_add(WARN, "No floor_recipe on the stage: runs only use the placed floor plans")
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	var stuck := 0
	var unfilled := 0
	var gaps: Dictionary = {}
	for i in GENERATOR_RUNS:
		var roles := FloorGenerator.generate(recipe, rng)
		if roles.is_empty():
			stuck += 1
			continue
		var slots: Dictionary = {}
		for cell: Vector2i in roles:
			slots[cell] = Registry.KIND_OF_ROLE[roles[cell]]
		var order: Array = slots.keys()
		order.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
			return _fitting(pools.get(slots[a], []), _needed(a, slots)).size() < _fitting(pools.get(slots[b], []), _needed(b, slots)).size())
		if not _fill(order, 0, slots, pools, {}):
			unfilled += 1
			for cell: Vector2i in slots:
				if _fitting(pools.get(slots[cell], []), _needed(cell, slots)).size() <= 1:
					var key := "%s %s" % [slots[cell], _sides(_needed(cell, slots))]
					gaps[key] = int(gaps.get(key, 0)) + 1
	var level := INFO if unfilled * 10 <= GENERATOR_RUNS else WARN
	_add(level, "Random floors: %d of %d layouts fill (%d got stuck and are retried, %d don't fit the rooms)" % [
			GENERATOR_RUNS - stuck - unfilled, GENERATOR_RUNS, stuck, unfilled])
	for key: String in gaps:
		_add(WARN, "Random floors: only 0-1 rooms for %s (%d layouts); a room with those doors would help" % [key, gaps[key]])


## Same rule as FloorBuilder: each slot gets a different room with a door to every neighbour.
func _fill(order: Array, index: int, slots: Dictionary, pools: Dictionary, used: Dictionary) -> bool:
	if index == order.size():
		return true
	var cell: Vector2i = order[index]
	var kind: String = slots[cell]
	for i in _fitting(pools.get(kind, []), _needed(cell, slots)):
		var key := "%s:%d" % [kind, i]
		if used.has(key):
			continue
		used[key] = true
		if _fill(order, index + 1, slots, pools, used):
			return true
		used.erase(key)
	return false


## Indices of the door masks in `pool` that have every side in `needed`.
func _fitting(pool: Array, needed: int) -> Array[int]:
	var found: Array[int] = []
	for i in pool.size():
		if int(pool[i]) & needed == needed:
			found.append(i)
	return found


func _needed(cell: Vector2i, slots: Dictionary) -> int:
	var sides := 0
	for side in 4:
		if slots.has(cell + RoomWalls.STEP[side]):
			sides |= RoomWalls.bit(side)
	return sides


func _sides(mask: int) -> String:
	var names: Array[String] = []
	for side in 4:
		if mask & RoomWalls.bit(side):
			names.append(SIDE_NAMES[side])
	return "+".join(names)


func _check_overlaps(rooms: Array[Dictionary], info: Dictionary) -> void:
	for i in rooms.size():
		for j in range(i + 1, rooms.size()):
			var a := Rect2(rooms[i].position, info[rooms[i].scene].size)
			var b := Rect2(rooms[j].position, info[rooms[j].scene].size)
			if a.intersects(b):
				_add(WARN, "%s and %s overlap in the stage: move one" % [rooms[i].name, rooms[j].name])


func _add(level: int, text: String) -> void:
	issues.append({level = level, text = text, node = NodePath()})
