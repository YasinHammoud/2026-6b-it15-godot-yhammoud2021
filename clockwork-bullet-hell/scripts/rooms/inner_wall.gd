@tool
class_name InnerWall
extends StaticBody2D
## A full-height wall inside a room, any size (multiples of 16 px look best).
## Place it under the room's `Obstacles` (the Rooms dock does this) and set
## `size`: the collision box and the painted wall tiles (`Tiles`) follow live in the
## editor. Blocks two or more tiles high show a wall face at the bottom.
## Like every cover piece it blocks bullets and is cut out of the nav floor.

@export var size: Vector2 = Vector2(128, 16):
	set(value):
		size = value.max(Vector2(8, 8))
		_apply()

var _own_shape: bool = false


func _ready() -> void:
	_apply()


## Works in and out of the tree, so the room checker sees the real size too.
func _apply() -> void:
	var shape_node := get_node_or_null(^"CollisionShape2D") as CollisionShape2D
	if shape_node and shape_node.shape is RectangleShape2D:
		if not _own_shape:
			shape_node.shape = shape_node.shape.duplicate()  # each wall its own box
			_own_shape = true
		(shape_node.shape as RectangleShape2D).size = size
	var tiles := get_node_or_null(^"Tiles") as TileBlock
	if tiles:
		tiles.size = size
