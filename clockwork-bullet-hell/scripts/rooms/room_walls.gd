@tool
class_name RoomWalls
extends StaticBody2D
## The room's outer walls. Set `size`, which walls have a door spot (`doors`, 1 to 4)
## and where on each wall it sits in the Inspector: the eight placed wall pieces,
## the Floor and the placed doors under `Doors` move to fit, live in the editor.
## Each side is two pieces (A, B) so a door can sit in a gap on any side. At runtime
## the stage closes the door spots that lead nowhere (`open_sides`). The room's
## origin is its top-left corner.

enum WallSide { TOP, BOTTOM, LEFT, RIGHT }

const THICKNESS: float = 16.0
const DOOR_WIDTH: float = 32.0
## Grid step to the neighbouring room through each side (used by the floor plans).
const STEP: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
const OPPOSITE: Array[WallSide] = [WallSide.BOTTOM, WallSide.TOP, WallSide.RIGHT, WallSide.LEFT]
const DOOR_NAMES: Array[StringName] = [&"Top", &"Bottom", &"Left", &"Right"]

## Room size in pixels, walls included. Keep it at least 640x360 (one screen).
@export var size: Vector2 = Vector2(640, 360):
	set(value):
		size = value
		_layout()
## Walls that have a door spot. A floor plan only puts the room where every
## neighbour has a spot; spots without a neighbour stay closed wall in the game.
@export_flags("Top", "Bottom", "Left", "Right") var doors: int = 15:
	set(value):
		doors = value
		_layout()
@export_group("Door spot along each wall (0 = left/top, 1 = right/bottom)")
@export_range(0.1, 0.9, 0.05) var door_at_top: float = 0.5:
	set(value):
		door_at_top = value
		_layout()
@export_range(0.1, 0.9, 0.05) var door_at_bottom: float = 0.5:
	set(value):
		door_at_bottom = value
		_layout()
@export_range(0.1, 0.9, 0.05) var door_at_left: float = 0.5:
	set(value):
		door_at_left = value
		_layout()
@export_range(0.1, 0.9, 0.05) var door_at_right: float = 0.5:
	set(value):
		door_at_right = value
		_layout()

## Sides whose door leads somewhere this run (a bit per WallSide); -1 = every spot.
var open_sides: int = -1:
	set(value):
		open_sides = value
		_layout()


func _ready() -> void:
	_layout()


static func bit(side: int) -> int:
	return 1 << side


## True if this side has a door this run (or a door spot, in the editor).
func has_door(side: int) -> bool:
	var mask: int = doors if open_sides < 0 else doors & open_sides
	return mask & bit(side) != 0


func _layout() -> void:
	if not is_inside_tree():
		return
	var w: float = size.x
	var h: float = size.y
	var t: float = THICKNESS
	_side(WallSide.TOP, Vector2(0, t / 2.0), Vector2.RIGHT, w)
	_side(WallSide.BOTTOM, Vector2(0, h - t / 2.0), Vector2.RIGHT, w)
	_side(WallSide.LEFT, Vector2(t / 2.0, 0), Vector2.DOWN, h)
	_side(WallSide.RIGHT, Vector2(w - t / 2.0, 0), Vector2.DOWN, h)
	var room := get_parent()
	if room == null:
		return
	var floor_sprite := room.get_node_or_null(^"Floor") as Sprite2D
	if floor_sprite:
		floor_sprite.region_rect = Rect2(Vector2.ZERO, size)
	for side in 4:
		var door := room.get_node_or_null(NodePath("Doors/" + DOOR_NAMES[side])) as Node2D
		if door:
			_place_door(door, side)


## Centre of the door spot on `side`, in the middle of the wall (room-local).
func door_point(side: int) -> Vector2:
	var t: float = THICKNESS
	match side:
		WallSide.TOP:
			return Vector2(_door_center(side, size.x), t / 2.0)
		WallSide.BOTTOM:
			return Vector2(_door_center(side, size.x), size.y - t / 2.0)
		WallSide.LEFT:
			return Vector2(t / 2.0, _door_center(side, size.y))
	return Vector2(size.x - t / 2.0, _door_center(side, size.y))


## The room's floor inside the walls (room-local).
func inner_rect() -> Rect2:
	return Rect2(Vector2(THICKNESS, THICKNESS), size - Vector2(THICKNESS, THICKNESS) * 2.0)


func _place_door(door: Node2D, side: int) -> void:
	door.visible = has_door(side)
	door.position = door_point(side)
	door.rotation = [0.0, PI, -PI / 2.0, PI / 2.0][side]


## Door centre along a wall of `length`, snapped to whole pixels.
func _door_center(side: int, length: float) -> float:
	var at: float = [door_at_top, door_at_bottom, door_at_left, door_at_right][side]
	var half: float = DOOR_WIDTH / 2.0
	return roundf(clampf(length * at, THICKNESS + half, length - THICKNESS - half))


## Lays out the A and B pieces of one side. With a door on this side they
## leave a gap for it; otherwise they meet in the middle.
func _side(side: int, start: Vector2, dir: Vector2, length: float) -> void:
	var cut_a: float = length / 2.0
	var cut_b: float = length / 2.0
	if has_door(side):
		var center: float = _door_center(side, length)
		cut_a = center - DOOR_WIDTH / 2.0
		cut_b = center + DOOR_WIDTH / 2.0
	var prefix: String = DOOR_NAMES[side]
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
