@tool
class_name RoomTiles
extends RefCounted
## The slots of the room tile sheet (`assets/sprites/tiles/tiles_sheet.png`, laid out as
## `tiles_template.png`, see assets/README.md) and how a room, an inner wall or a cover
## piece is painted from it. Variants are picked from the cell and a seed, so a room
## looks the same every time (in the editor and in the game).

const TILE := 16
const SOURCE := 0
const FLOOR_COMMON: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)]
const FLOOR_RARE: Array[Vector2i] = [Vector2i(4, 0), Vector2i(5, 0), Vector2i(6, 0), Vector2i(7, 0)]
## Share of floor cells that get a rare detail (F5-F8).
const RARE_CHANCE := 0.0  # Yasin 12-17: off for now, the details read like pickups
const FACE: Array[Vector2i] = [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)]
const FACE_END_L := Vector2i(3, 1)
const FACE_END_R := Vector2i(4, 1)
const BASE: Array[Vector2i] = [Vector2i(0, 2), Vector2i(1, 2)]
const VALVE := Vector2i(2, 2)
const VALVE_CHANCE := 0.1
const BASE_END_L := Vector2i(3, 2)
const BASE_END_R := Vector2i(4, 2)
const TOP_H: Array[Vector2i] = [Vector2i(0, 3), Vector2i(1, 3)]
const TOP_V: Array[Vector2i] = [Vector2i(2, 3), Vector2i(3, 3)]
## A wall run's left, right, top and bottom end (where it stops at a door gap).
const END_L := Vector2i(4, 3)
const END_R := Vector2i(5, 3)
const END_U := Vector2i(6, 3)
const END_D := Vector2i(7, 3)
const CORNER_TL := Vector2i(0, 4)
const CORNER_TR := Vector2i(1, 4)
const CORNER_BL := Vector2i(2, 4)
const CORNER_BR := Vector2i(3, 4)
const SHADOW_FACE := Vector2i(4, 4)
const SHADOW_L := Vector2i(5, 4)
const SHADOW_R := Vector2i(6, 4)
## Rows of the top wall: cap, face, base.
const TOP_ROWS := 3


## A number in 0..1 from `cell` and `vseed` (the same every time).
static func roll(cell: Vector2i, vseed: int, salt: int = 0) -> float:
	return float(posmod(hash(Vector3i(cell.x * 7 + salt, cell.y, vseed)), 10007)) / 10007.0


static func pick(list: Array[Vector2i], cell: Vector2i, vseed: int, salt: int) -> Vector2i:
	return list[mini(int(roll(cell, vseed, salt) * list.size()), list.size() - 1)]


static func floor_tile(cell: Vector2i, vseed: int) -> Vector2i:
	if roll(cell, vseed, 1) < RARE_CHANCE:
		return pick(FLOOR_RARE, cell, vseed, 2)
	return pick(FLOOR_COMMON, cell, vseed, 3)


static func put(layer: TileMapLayer, cell: Vector2i, atlas: Vector2i) -> void:
	layer.set_cell(cell, SOURCE, atlas)


## Paints a whole room: floor everywhere, shadows under the walls and the walls with a gap
## per door. `gaps` holds per RoomWalls.WallSide the first and last+1 cell of the door gap
## along that wall, or Vector2i(-1, -1) for a closed wall.
static func paint_room(ground: TileMapLayer, shade: TileMapLayer, walls: TileMapLayer,
		size: Vector2, gaps: Array[Vector2i], vseed: int) -> void:
	var w := int(size.x) / TILE
	var h := int(size.y) / TILE
	for layer in [ground, shade, walls]:
		if layer:
			layer.clear()
	if ground:
		for y in h:
			for x in w:
				put(ground, Vector2i(x, y), floor_tile(Vector2i(x, y), vseed))
	if walls == null:
		return
	var top: Vector2i = gaps[0]
	var bottom: Vector2i = gaps[1]
	var left: Vector2i = gaps[2]
	var right: Vector2i = gaps[3]
	for x in w:
		var cell := Vector2i(x, 0)
		if not _in(x, top):
			if x == 0 or x == w - 1:
				put(walls, cell, CORNER_TL if x == 0 else CORNER_TR)
				for row in range(1, TOP_ROWS):
					put(walls, Vector2i(x, row), pick(TOP_V, Vector2i(x, row), vseed, 4))
			else:
				put(walls, cell, _run_h(x, top, TOP_H, END_L, END_R, cell, vseed))
				put(walls, Vector2i(x, 1), _run_h(x, top, FACE, FACE_END_L, FACE_END_R, Vector2i(x, 1), vseed))
				var base := BASE.duplicate()
				if roll(Vector2i(x, 2), vseed, 5) < VALVE_CHANCE:
					base = [VALVE] as Array[Vector2i]
				put(walls, Vector2i(x, 2), _run_h(x, top, base, BASE_END_L, BASE_END_R, Vector2i(x, 2), vseed))
			if shade and x > 0 and x < w - 1:
				put(shade, Vector2i(x, TOP_ROWS), SHADOW_FACE)
		if not _in(x, bottom):
			var b := Vector2i(x, h - 1)
			var tile := CORNER_BL if x == 0 else (CORNER_BR if x == w - 1 else _run_h(x, bottom, TOP_H, END_L, END_R, b, vseed))
			put(walls, b, tile)
	for y in range(TOP_ROWS, h - 1):
		if not _in(y, left):
			put(walls, Vector2i(0, y), _run_v(y, left, Vector2i(0, y), vseed))
			if shade and y > TOP_ROWS:
				put(shade, Vector2i(1, y), SHADOW_L)
		if not _in(y, right):
			put(walls, Vector2i(w - 1, y), _run_v(y, right, Vector2i(w - 1, y), vseed))
			if shade and y > TOP_ROWS:
				put(shade, Vector2i(w - 2, y), SHADOW_R)


## Paints a wall block of `size` (inner wall, pillar, cover wall) from its top-left cell:
## a cap seen from above, and for blocks 2+ tiles high a face (FACE UP, BASE) at the bottom.
static func paint_block(layer: TileMapLayer, size: Vector2, vseed: int) -> void:
	layer.clear()
	var w := maxi(1, roundi(size.x / TILE))
	var h := maxi(1, roundi(size.y / TILE))
	var face_rows := 0 if h == 1 else (1 if h == 2 else 2)
	var no_gap := Vector2i(-1, -1)
	for y in h:
		for x in w:
			var cell := Vector2i(x, y)
			var tile: Vector2i
			var row_from_bottom := h - 1 - y
			if row_from_bottom < face_rows:
				var is_base := row_from_bottom == 0
				var list: Array[Vector2i] = BASE if is_base else FACE
				tile = pick(list, cell, vseed, 6)
				if w > 1 and x == 0:
					tile = BASE_END_L if is_base else FACE_END_L
				elif w > 1 and x == w - 1:
					tile = BASE_END_R if is_base else FACE_END_R
			elif w == 1 and h > 1:
				tile = END_U if y == 0 else (END_D if y == h - 1 and face_rows == 0 else pick(TOP_V, cell, vseed, 7))
			elif w == 1:
				tile = pick(TOP_H, cell, vseed, 8)
			else:
				tile = END_L if x == 0 else (END_R if x == w - 1 else pick(TOP_H, cell, vseed, 8))
			put(layer, cell, tile)


static func _in(i: int, gap: Vector2i) -> bool:
	return i >= gap.x and i < gap.y


## A horizontal run tile: its end piece next to a door gap, else a variant.
static func _run_h(x: int, gap: Vector2i, list: Array[Vector2i], end_l: Vector2i, end_r: Vector2i,
		cell: Vector2i, vseed: int) -> Vector2i:
	if x + 1 == gap.x:
		return end_r
	if gap.y >= 0 and x == gap.y:
		return end_l
	return pick(list, cell, vseed, 9)


static func _run_v(y: int, gap: Vector2i, cell: Vector2i, vseed: int) -> Vector2i:
	if y + 1 == gap.x:
		return END_D
	if gap.y >= 0 and y == gap.y:
		return END_U
	return pick(TOP_V, cell, vseed, 10)
