@tool
class_name RoomWalls
extends StaticBody2D
## The room's outer walls. Set `size`, which walls have a door spot (`doors`, 1 to 4)
## and where on each wall it sits in the Inspector: the eight placed wall pieces, the
## painted tiles (`Floor`, `Floor/Shade`, `Walls/Tiles`) and the placed doors under
## `Doors` follow live in the editor. Each side is two collision pieces (A, B) so a door
## can sit in a gap on any side. At runtime the stage closes the door spots that lead
## nowhere (`open_sides`) and the tiles are painted again. The room's origin is its
## top-left corner. The top wall is three tiles high (cap, face, base), the others one.
## Paint extra floor details by hand on `Floor/Decor`; the other layers are repainted.

enum WallSide { TOP, BOTTOM, LEFT, RIGHT }

const THICKNESS: float = 16.0
## The top wall: cap, wall face and its base, so the face is seen from the front.
const TOP_THICKNESS: float = 48.0
const DOOR_WIDTH: float = 32.0
## Grid step to the neighbouring room through each side (used by the floor plans).
const STEP: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
const OPPOSITE: Array[WallSide] = [WallSide.BOTTOM, WallSide.TOP, WallSide.RIGHT, WallSide.LEFT]
const DOOR_NAMES: Array[StringName] = [&"Top", &"Bottom", &"Left", &"Right"]
const NO_GAP := Vector2i(-1, -1)

## Room size in pixels, walls included, in whole tiles (16 px). At least 640x368.
@export var size: Vector2 = Vector2(640, 368):
	set(value):
		size = value
		_layout()
## Walls that have a door spot. A floor plan only puts the room where every
## neighbour has a spot; spots without a neighbour stay closed wall in the game.
@export_flags("Top", "Bottom", "Left", "Right") var doors: int = 15:
	set(value):
		doors = value
		_layout()
## Change to get other floor and wall variants (0 = from the room's scene file).
@export var tile_seed: int = 0:
	set(value):
		tile_seed = value
		_layout()
## The tile set this room is painted from (also used by its pillars and walls under
## `Obstacles`). Empty = the base room's (stage 1). Stage 2 rooms use `room_tileset_siege.tres`.
@export var tileset: TileSet:
	set(value):
		tileset = value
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


## How thick the wall on `side` is.
static func thickness(side: int) -> float:
	return TOP_THICKNESS if side == WallSide.TOP else THICKNESS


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
	_side(WallSide.TOP, Vector2(0, TOP_THICKNESS / 2.0), Vector2.RIGHT, w, TOP_THICKNESS)
	_side(WallSide.BOTTOM, Vector2(0, h - t / 2.0), Vector2.RIGHT, w, t)
	_side(WallSide.LEFT, Vector2(t / 2.0, 0), Vector2.DOWN, h, t)
	_side(WallSide.RIGHT, Vector2(w - t / 2.0, 0), Vector2.DOWN, h, t)
	var room := get_parent()
	if room == null:
		return
	_paint(room)
	for side in 4:
		var door := room.get_node_or_null(NodePath("Doors/" + DOOR_NAMES[side])) as Node2D
		if door:
			_place_door(door, side)


func _paint(room: Node) -> void:
	var floor_layer := room.get_node_or_null(^"Floor") as TileMapLayer
	var shade := room.get_node_or_null(^"Floor/Shade") as TileMapLayer
	var tiles := get_node_or_null(^"Tiles") as TileMapLayer
	var gaps: Array[Vector2i] = []
	for side in 4:
		gaps.append(door_cells(side))
	if tileset:
		_use_tileset(room)
	var vseed := tile_seed if tile_seed != 0 else hash(room.scene_file_path)
	RoomTiles.paint_room(floor_layer, shade, tiles, size, gaps, vseed)


## Puts `tileset` on the room's tile layers and on every cover piece's `Tiles`.
func _use_tileset(room: Node) -> void:
	for path: NodePath in [^"Floor", ^"Floor/Shade", ^"Floor/Decor"]:
		var layer := room.get_node_or_null(path) as TileMapLayer
		if layer:
			layer.tile_set = tileset
	var own := get_node_or_null(^"Tiles") as TileMapLayer
	if own:
		own.tile_set = tileset
	var obstacles := room.get_node_or_null(^"Obstacles")
	if obstacles == null:
		return
	for piece in obstacles.get_children():
		var block := piece.get_node_or_null(^"Tiles") as TileMapLayer
		if block:
			block.tile_set = tileset


## First and last+1 tile of the door gap on `side`, or NO_GAP for a closed wall.
func door_cells(side: int) -> Vector2i:
	if not has_door(side):
		return NO_GAP
	var length: float = size.x if side <= WallSide.BOTTOM else size.y
	var first := int(_door_center(side, length) - DOOR_WIDTH / 2.0) / RoomTiles.TILE
	return Vector2i(first, first + int(DOOR_WIDTH) / RoomTiles.TILE)


## Centre of the door spot on `side`, at the floor end of the wall gap (room-local).
func door_point(side: int) -> Vector2:
	var t: float = THICKNESS
	match side:
		WallSide.TOP:
			return Vector2(_door_center(side, size.x), TOP_THICKNESS - t / 2.0)
		WallSide.BOTTOM:
			return Vector2(_door_center(side, size.x), size.y - t / 2.0)
		WallSide.LEFT:
			return Vector2(t / 2.0, _door_center(side, size.y))
	return Vector2(size.x - t / 2.0, _door_center(side, size.y))


## The room's floor inside the walls (room-local).
func inner_rect() -> Rect2:
	return Rect2(Vector2(THICKNESS, TOP_THICKNESS),
		size - Vector2(THICKNESS * 2.0, TOP_THICKNESS + THICKNESS))


func _place_door(door: Node2D, side: int) -> void:
	door.visible = has_door(side)
	door.position = door_point(side)
	door.rotation = [0.0, PI, -PI / 2.0, PI / 2.0][side]


## Door centre along a wall of `length`, on the 16 px tile grid. Side doors are placed
## along the free part of the wall (below the top wall).
func _door_center(side: int, length: float) -> float:
	var at: float = [door_at_top, door_at_bottom, door_at_left, door_at_right][side]
	var start: float = THICKNESS if side <= WallSide.BOTTOM else TOP_THICKNESS
	var half: float = DOOR_WIDTH / 2.0
	var center: float = start + (length - start - THICKNESS) * at
	center = roundf(center / RoomTiles.TILE) * RoomTiles.TILE
	return clampf(center, start + half, length - THICKNESS - half)


## Lays out the A and B pieces of one side. With a door on this side they
## leave a gap for it; otherwise they meet in the middle.
func _side(side: int, start: Vector2, dir: Vector2, length: float, thick: float) -> void:
	var cut_a: float = length / 2.0
	var cut_b: float = length / 2.0
	if has_door(side):
		var center: float = _door_center(side, length)
		cut_a = center - DOOR_WIDTH / 2.0
		cut_b = center + DOOR_WIDTH / 2.0
	var prefix: String = DOOR_NAMES[side]
	_piece(get_node_or_null(NodePath(prefix + "A")), start, dir, 0.0, cut_a, thick)
	_piece(get_node_or_null(NodePath(prefix + "B")), start, dir, cut_b, length, thick)


func _piece(piece: CollisionShape2D, start: Vector2, dir: Vector2, from: float, to: float, thick: float) -> void:
	if piece == null:
		return
	var length: float = to - from
	var extent: Vector2 = Vector2(length, thick) if dir == Vector2.RIGHT else Vector2(thick, length)
	piece.position = start + dir * (from + length / 2.0)
	var rect := piece.shape as RectangleShape2D
	if rect:
		rect.size = extent
