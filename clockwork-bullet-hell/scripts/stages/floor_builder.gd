class_name FloorBuilder
extends RefCounted
## Fills a FloorPlan's slots with placed rooms: each slot gets a random unused room
## of its role that has a door spot towards every neighbouring slot. Tries again
## (backtracking) when the rooms left don't fit. Randomness only picks rooms.


## Room per grid cell, or an empty dictionary if the plan can't be filled.
## `pools` maps each FloorSlot.Role to the rooms that may fill it.
static func build(plan: FloorPlan, pools: Dictionary, rng: RandomNumberGenerator) -> Dictionary[Vector2i, Room]:
	var slots := plan.slots()
	var order: Array[Vector2i] = slots.keys()
	# Fill the slots with the fewest choices first (start, shop, boss, then fights).
	order.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return (pools[slots[a].role] as Array).size() < (pools[slots[b].role] as Array).size())
	var result: Dictionary[Vector2i, Room] = {}
	if _fill(order, 0, slots, pools, rng, result):
		return result
	return {}


## Sides (a bit per RoomWalls.WallSide) of `cell` that lead to another slot.
static func needed_sides(cell: Vector2i, cells: Dictionary) -> int:
	var sides: int = 0
	for side in 4:
		if cells.has(cell + RoomWalls.STEP[side]):
			sides |= RoomWalls.bit(side)
	return sides


static func _fill(order: Array[Vector2i], index: int, slots: Dictionary, pools: Dictionary,
		rng: RandomNumberGenerator, result: Dictionary[Vector2i, Room]) -> bool:
	if index == order.size():
		return true
	var cell: Vector2i = order[index]
	var needed: int = needed_sides(cell, slots)
	var choices: Array[Room] = []
	for room: Room in pools[slots[cell].role]:
		if not result.values().has(room) and _fits(room, needed):
			choices.append(room)
	RngUtil.shuffle(choices, rng)
	for room in choices:
		result[cell] = room
		if _fill(order, index + 1, slots, pools, rng, result):
			return true
		result.erase(cell)
	return false


static func _fits(room: Room, needed: int) -> bool:
	for side in 4:
		if needed & RoomWalls.bit(side) and not room.has_door_spot(side):
			return false
	return true
