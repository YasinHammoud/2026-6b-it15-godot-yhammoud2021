class_name FloorGenerator
extends RefCounted
## Random floor layouts inside FloorPlan.MAX_SIZE (the minimap grid): a FloorSlot.Role per
## cell. Fight rooms grow from the start by a random walk, the boss hangs off the fight
## room farthest from the start, and the shop and specials hang off fight rooms as dead
## ends. Only the layout is random: FloorBuilder fills the cells with the placed rooms.

const FIGHT := FloorSlot.Role.FIGHT
const GROW_TRIES := 400


## Role per cell, or an empty dictionary when this try got stuck (just try again).
static func generate(recipe: FloorRecipe, rng: RandomNumberGenerator) -> Dictionary[Vector2i, int]:
	var cells: Dictionary[Vector2i, int] = {}
	var start := Vector2i(rng.randi_range(0, FloorPlan.MAX_SIZE.x - 1), rng.randi_range(0, FloorPlan.MAX_SIZE.y - 1))
	cells[start] = FloorSlot.Role.START
	if not _grow_fights(cells, start, rng.randi_range(recipe.min_fights, recipe.max_fights), recipe, rng):
		return {}
	var dist := _distances(cells, start)
	var boss_spots := _dead_ends(cells)
	RngUtil.shuffle(boss_spots, rng)  # random among equally far spots
	boss_spots.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return _far(a, cells, dist) > _far(b, cells, dist))
	boss_spots = boss_spots.filter(func(c: Vector2i) -> bool: return _far(c, cells, dist) + 1 >= recipe.min_boss_distance)
	if not _attach(cells, FloorSlot.Role.BOSS, boss_spots, recipe):
		return {}
	for i in recipe.shops:
		if not _attach_random(cells, FloorSlot.Role.SHOP, recipe, rng):
			return {}
	for i in recipe.specials:
		if not _attach_random(cells, FloorSlot.Role.SPECIAL, recipe, rng):
			return {}
	for i in recipe.surprises:
		if not _attach_random(cells, FloorSlot.Role.SURPRISE, recipe, rng):
			return {}
	return cells


static func _grow_fights(cells: Dictionary[Vector2i, int], start: Vector2i, fights: int,
		recipe: FloorRecipe, rng: RandomNumberGenerator) -> bool:
	var grown: Array[Vector2i] = [start]
	for i in GROW_TRIES:
		if grown.size() > fights:
			return true
		var from: Vector2i = grown.back() if rng.randf() < recipe.straightness else grown[rng.randi() % grown.size()]
		var to: Vector2i = from + RoomWalls.STEP[rng.randi() % 4]
		if not _free(to, cells):
			continue
		if _neighbours(to, cells).size() > 1 and rng.randf() >= recipe.loop_chance:
			continue
		cells[to] = FIGHT
		if _junctions_ok(cells, recipe):
			grown.append(to)
		else:
			cells.erase(to)
	return grown.size() > fights


## Puts `role` on the first spot in `spots` that keeps the junction limits.
static func _attach(cells: Dictionary[Vector2i, int], role: int, spots: Array[Vector2i], recipe: FloorRecipe) -> bool:
	for spot in spots:
		cells[spot] = role
		if _junctions_ok(cells, recipe):
			return true
		cells.erase(spot)
	return false


static func _attach_random(cells: Dictionary[Vector2i, int], role: int, recipe: FloorRecipe, rng: RandomNumberGenerator) -> bool:
	var spots := _dead_ends(cells)
	RngUtil.shuffle(spots, rng)
	return _attach(cells, role, spots, recipe)


## Free cells that touch exactly one room, and that room is a fight room.
static func _dead_ends(cells: Dictionary[Vector2i, int]) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	for c: Vector2i in cells:
		if cells[c] != FIGHT:
			continue
		for step: Vector2i in RoomWalls.STEP:
			var spot := c + step
			if _free(spot, cells) and _neighbours(spot, cells).size() == 1 and not found.has(spot):
				found.append(spot)
	return found


## Distance from the start of the fight room a dead-end spot hangs off.
static func _far(spot: Vector2i, cells: Dictionary[Vector2i, int], dist: Dictionary) -> int:
	return dist.get(_neighbours(spot, cells)[0], 0)


static func _junctions_ok(cells: Dictionary[Vector2i, int], recipe: FloorRecipe) -> bool:
	var junctions := 0
	var crossings := 0
	for c: Vector2i in cells:
		if cells[c] != FIGHT:
			continue
		var n := _neighbours(c, cells).size()
		junctions += int(n >= 3)
		crossings += int(n == 4)
	return junctions <= recipe.max_junctions and crossings <= recipe.max_crossings


static func _distances(cells: Dictionary[Vector2i, int], start: Vector2i) -> Dictionary:
	var dist := {start: 0}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_front()
		for n in _neighbours(c, cells):
			if not dist.has(n):
				dist[n] = dist[c] + 1
				queue.append(n)
	return dist


static func _neighbours(c: Vector2i, cells: Dictionary[Vector2i, int]) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	for step: Vector2i in RoomWalls.STEP:
		if cells.has(c + step):
			found.append(c + step)
	return found


static func _free(c: Vector2i, cells: Dictionary[Vector2i, int]) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < FloorPlan.MAX_SIZE.x and c.y < FloorPlan.MAX_SIZE.y and not cells.has(c)
