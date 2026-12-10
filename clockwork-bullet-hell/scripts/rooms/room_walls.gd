@tool
class_name RoomWalls
extends StaticBody2D
## The room's outer walls. Set `size` and the door's side and spot in the
## Inspector: the eight placed wall pieces, the Floor and the Door move to fit,
## live in the editor. Each side is two pieces (A, B) so the door can sit in a
## gap on any side. The room's origin is its top-left corner.

enum WallSide { TOP, BOTTOM, LEFT, RIGHT }

const THICKNESS: float = 16.0
const DOOR_WIDTH: float = 32.0

## Room size in pixels, walls included. Keep it at least 640x360 (one screen).
@export var size: Vector2 = Vector2(640, 360):
	set(value):
		size = value
		_layout()
@export var door_side: WallSide = WallSide.TOP:
	set(value):
		door_side = value
		_layout()
## Where the door sits along its wall, 0 = start (left/top) and 1 = end.
@export_range(0.1, 0.9, 0.05) var door_at: float = 0.5:
	set(value):
		door_at = value
		_layout()


func _ready() -> void:
	_layout()


func _layout() -> void:
	if not is_inside_tree():
		return
	var w: float = size.x
	var h: float = size.y
	var t: float = THICKNESS
	_side(&"Top", WallSide.TOP, Vector2(0, t / 2.0), Vector2.RIGHT, w)
	_side(&"Bottom", WallSide.BOTTOM, Vector2(0, h - t / 2.0), Vector2.RIGHT, w)
	_side(&"Left", WallSide.LEFT, Vector2(t / 2.0, 0), Vector2.DOWN, h)
	_side(&"Right", WallSide.RIGHT, Vector2(w - t / 2.0, 0), Vector2.DOWN, h)
	var room := get_parent()
	if room == null:
		return
	var floor_sprite := room.get_node_or_null(^"Floor") as Sprite2D
	if floor_sprite:
		floor_sprite.region_rect = Rect2(Vector2.ZERO, size)
	var door := room.get_node_or_null(^"Door") as Node2D
	if door:
		var length: float = w if door_side in [WallSide.TOP, WallSide.BOTTOM] else h
		var along: float = _door_center(length)
		match door_side:
			WallSide.TOP:
				door.position = Vector2(along, t / 2.0)
				door.rotation = 0.0
			WallSide.BOTTOM:
				door.position = Vector2(along, h - t / 2.0)
				door.rotation = PI
			WallSide.LEFT:
				door.position = Vector2(t / 2.0, along)
				door.rotation = -PI / 2.0
			WallSide.RIGHT:
				door.position = Vector2(w - t / 2.0, along)
				door.rotation = PI / 2.0


## Door centre along a wall of `length`, snapped to whole pixels.
func _door_center(length: float) -> float:
	var half: float = DOOR_WIDTH / 2.0
	return roundf(clampf(length * door_at, THICKNESS + half, length - THICKNESS - half))


## Lays out the A and B pieces of one side. With the door on this side they
## leave a gap for it; otherwise they meet in the middle.
func _side(prefix: StringName, side: WallSide, start: Vector2, dir: Vector2, length: float) -> void:
	var cut_a: float = length / 2.0
	var cut_b: float = length / 2.0
	if side == door_side:
		var center: float = _door_center(length)
		cut_a = center - DOOR_WIDTH / 2.0
		cut_b = center + DOOR_WIDTH / 2.0
	_piece(get_node_or_null(NodePath(prefix + "A")), start, dir, 0.0, cut_a)
	_piece(get_node_or_null(NodePath(prefix + "B")), start, dir, cut_b, length)


func _piece(piece: CollisionShape2D, start: Vector2, dir: Vector2, from: float, to: float) -> void:
	if piece == null:
		return
	var length: float = to - from
	var extent: Vector2 = Vector2(length, THICKNESS) if dir == Vector2.RIGHT else Vector2(THICKNESS, length)
	piece.position = start + dir * (from + length / 2.0)
	var rect := piece.shape as RectangleShape2D
	if rect:
		rect.size = extent
	var sprite := piece.get_node_or_null(^"Sprite2D") as Sprite2D
	if sprite:
		sprite.region_rect = Rect2(Vector2.ZERO, extent)
