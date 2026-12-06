class_name StageData
extends Resource
## The rooms of one stage, played in order: start room, combat rooms, boss room.
## To add a room: make a scene inheriting scenes/rooms/room_base.tscn and add it to `rooms`.

@export var display_name: String = "Stage 1"
@export var start_room: PackedScene
@export var rooms: Array[PackedScene] = []
@export var boss_room: PackedScene
## Ticks given back each time a room is cleared (see GDD).
@export var clear_refill_ticks: int = 1


func room_count() -> int:
	return rooms.size() + 2


## Room scene at a position in the run order, or null past the end.
func room_at(index: int) -> PackedScene:
	if index == 0:
		return start_room
	if index <= rooms.size():
		return rooms[index - 1]
	if index == rooms.size() + 1:
		return boss_room
	return null
