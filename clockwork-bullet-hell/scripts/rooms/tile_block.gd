@tool
class_name TileBlock
extends TileMapLayer
## Paints a wall block (pillar, cover wall, inner wall) of `size` from the room tile
## sheet (`RoomTiles.paint_block`), centred on its parent like its collision box.

@export var size: Vector2 = Vector2(32, 32):
	set(value):
		size = value
		_paint()


func _ready() -> void:
	_paint()


func _paint() -> void:
	if tile_set == null:
		return
	position = -(size / 2.0).round()
	RoomTiles.paint_block(self, size, int(size.x) * 31 + int(size.y))
