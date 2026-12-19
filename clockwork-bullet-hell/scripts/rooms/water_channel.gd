@tool
class_name WaterChannel
extends StaticBody2D
## A water basin or channel in the floor (stage 3), any size in whole tiles, at least
## 32x32. It sits on the "water" layer (6): the player and walking enemies can't cross it,
## but bullets, sight lines and flyers pass over. Place it under the room's `Obstacles`,
## so the nav floor, spawn spots and drops keep off it, and leave gaps of 48 px or more
## between channels as crossings. The collision box and the painted water follow `size`.

const TILE := 16

@export var size: Vector2 = Vector2(96, 48):
	set(value):
		size = value.snapped(Vector2(TILE, TILE)).max(Vector2(TILE, TILE) * 2.0)
		_apply()

var _own_shape: bool = false


func _ready() -> void:
	_apply()


## Works in and out of the tree, so the room checker sees the real size too.
func _apply() -> void:
	var shape_node := get_node_or_null(^"CollisionShape2D") as CollisionShape2D
	if shape_node and shape_node.shape is RectangleShape2D:
		if not _own_shape:
			shape_node.shape = shape_node.shape.duplicate()  # each channel its own box
			_own_shape = true
		(shape_node.shape as RectangleShape2D).size = size
	var water := get_node_or_null(^"Water") as TileMapLayer
	if water:
		_paint(water)


## Nine-slice: the sheet's 3x3 block has the stone rim on its outer tiles.
func _paint(water: TileMapLayer) -> void:
	water.clear()
	water.position = -size / 2.0
	var cells := Vector2i(size) / TILE
	for y in cells.y:
		for x in cells.x:
			var column := 0 if x == 0 else (2 if x == cells.x - 1 else 1)
			var row := 0 if y == 0 else (2 if y == cells.y - 1 else 1)
			water.set_cell(Vector2i(x, y), 0, Vector2i(column, row))
