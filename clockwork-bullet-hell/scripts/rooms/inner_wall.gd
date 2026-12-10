@tool
class_name InnerWall
extends StaticBody2D
## A full-height wall inside a room, any size (multiples of 16 px look best).
## Place it under the room's `Obstacles` (the Rooms dock does this) and set
## `size`: the collision box and the tiled wall sprite follow live in the editor.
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
	var sprite := get_node_or_null(^"Sprite2D") as Sprite2D
	if sprite:
		sprite.region_rect = Rect2(Vector2.ZERO, size)
