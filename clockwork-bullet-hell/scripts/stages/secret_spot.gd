class_name SecretSpot
extends RefCounted
## Where a floor can hide its secret room: a free cell that touches only one room, a fight
## room with an unused door spot on that side. The floor must still fit the minimap grid.

## The cell the secret room gets.
var cell: Vector2i
## The fight room with the crack, and the RoomWalls.WallSide it is on.
var from: Room
var side: int


## A random spot on `floor_rooms` (room per cell), or null when there is none.
static func find(floor_rooms: Dictionary[Vector2i, Room], fights: Array[Room], rng: RandomNumberGenerator) -> SecretSpot:
	var spots: Array[SecretSpot] = []
	for at in floor_rooms:
		var room: Room = floor_rooms[at]
		if not room in fights:
			continue
		for wall in 4:
			var target: Vector2i = at + RoomWalls.STEP[wall]
			if floor_rooms.has(target) or not room.has_door_spot(wall) or not _fits(target, floor_rooms):
				continue
			if FloorBuilder.needed_sides(target, floor_rooms) != RoomWalls.bit(RoomWalls.OPPOSITE[wall]):
				continue  # it would touch another room
			var spot := SecretSpot.new()
			spot.cell = target
			spot.from = room
			spot.side = wall
			spots.append(spot)
	return spots[rng.randi() % spots.size()] if not spots.is_empty() else null


static func _fits(target: Vector2i, floor_rooms: Dictionary[Vector2i, Room]) -> bool:
	var low := target
	var high := target
	for at in floor_rooms:
		low = low.min(at)
		high = high.max(at)
	var span := high - low + Vector2i.ONE
	return span.x <= FloorPlan.MAX_SIZE.x and span.y <= FloorPlan.MAX_SIZE.y
