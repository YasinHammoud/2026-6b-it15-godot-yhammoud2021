@tool
extends Control
## Editor-only sketch of the room the dock is about to create, scaled to fit: walls
## with their door gaps, the space to keep free in front of each door, the spawn
## area (fight), props or boss, PlayerSpawn, and one screen (640x360) for scale.
## Only draws the tool's own preview; game visuals stay PNGs.

const Writer := preload("res://addons/room_tools/room_writer.gd")
const Geo := preload("res://addons/room_tools/room_geometry.gd")
const SCREEN := Vector2(640, 360)
const FLOOR := Color(0.16, 0.15, 0.14)
const WALL := Color(0.55, 0.47, 0.36)
const DOOR := Color(0.95, 0.7, 0.2)
const KEEP_FREE := Color(0.9, 0.3, 0.25, 0.45)
const SPAWN_AREA := Color(0.3, 0.8, 0.4, 0.25)
const PROP := Color(0.95, 0.85, 0.3)
const BOSS := Color(0.9, 0.25, 0.25)
const PLAYER := Color(0.35, 0.65, 1.0)

var room_size := Vector2(832, 480)
var doors: int = 15
var kind: String = "fight"


func show_room(size: Vector2, door_flags: int, room_kind: String) -> void:
	room_size = size
	doors = door_flags
	kind = room_kind
	queue_redraw()


func _draw() -> void:
	var s: float = minf((size.x - 8.0) / room_size.x, (size.y - 22.0) / room_size.y)
	var origin := Vector2((size.x - room_size.x * s) / 2.0, 4.0)
	var to_px := func(p: Vector2) -> Vector2: return origin + p * s
	var rect_px := func(r: Rect2) -> Rect2: return Rect2(origin + r.position * s, r.size * s)
	var t := RoomWalls.THICKNESS
	draw_rect(rect_px.call(Rect2(Vector2.ZERO, room_size)), FLOOR)
	if kind == "fight":
		draw_rect(rect_px.call(Writer.spawn_area_rect(room_size)), SPAWN_AREA)
	var screen := Rect2((room_size - SCREEN) / 2.0, SCREEN)
	draw_rect(rect_px.call(screen), Color(1, 1, 1, 0.25), false, 1.0)
	for side in 4:
		var door := _door_center(side)
		var has := doors & RoomWalls.bit(side) != 0
		for piece in _wall_pieces(side, door, has):
			draw_rect(rect_px.call(piece), WALL)
		if has:
			var across := Vector2(t, RoomWalls.DOOR_WIDTH) if side >= 2 else Vector2(RoomWalls.DOOR_WIDTH, t)
			if side == RoomWalls.WallSide.TOP:
				across.y = RoomWalls.TOP_THICKNESS
			draw_rect(rect_px.call(Rect2(door - across / 2.0, across)), DOOR)
			draw_rect(rect_px.call(_keep_free(side, door)), KEEP_FREE, false, 1.0)
	for prop: Array in Writer.prop_points(kind, room_size):
		var at: Vector2 = to_px.call(prop[1])
		if kind == "boss":
			draw_circle(at, maxf(24.0 * s, 4.0), BOSS)
		else:
			draw_rect(Rect2(at - Vector2(3, 3), Vector2(6, 6)), PROP)
	draw_circle(to_px.call(Writer.spawn_point(room_size, doors)), 3.0, PLAYER)
	var font := get_theme_default_font()
	var label := "%d x %d px   (white box = one screen)" % [room_size.x, room_size.y]
	draw_string(font, Vector2(4, size.y - 4), label, HORIZONTAL_ALIGNMENT_LEFT, size.x - 8, 11, Color(1, 1, 1, 0.7))


## Door centre on `side` with the default door_at 0.5 (the middle of the whole gap for
## the top door, so the marker covers all three wall rows).
func _door_center(side: int) -> Vector2:
	var t := RoomWalls.THICKNESS
	var top := RoomWalls.TOP_THICKNESS
	var x := roundf(room_size.x / 2.0 / 16.0) * 16.0
	var y := roundf((top + (room_size.y - top - t) / 2.0) / 16.0) * 16.0
	return [Vector2(x, top / 2.0), Vector2(x, room_size.y - t / 2.0),
		Vector2(t / 2.0, y), Vector2(room_size.x - t / 2.0, y)][side]


func _wall_pieces(side: int, door: Vector2, has_door: bool) -> Array[Rect2]:
	var t := RoomWalls.thickness(side)
	var wall: Rect2 = [Rect2(0, 0, room_size.x, t), Rect2(0, room_size.y - t, room_size.x, t),
		Rect2(0, 0, t, room_size.y), Rect2(room_size.x - t, 0, t, room_size.y)][side]
	if not has_door:
		return [wall]
	var half := RoomWalls.DOOR_WIDTH / 2.0
	if side < 2:
		return [Rect2(wall.position, Vector2(door.x - half, t)),
			Rect2(Vector2(door.x + half, wall.position.y), Vector2(room_size.x - door.x - half, t))]
	return [Rect2(wall.position, Vector2(t, door.y - half)),
		Rect2(Vector2(wall.position.x, door.y + half), Vector2(t, room_size.y - door.y - half))]


## The 64x64 space inside a door that has to stay free (same as the checker).
func _keep_free(side: int, door: Vector2) -> Rect2:
	var inward := -Vector2(RoomWalls.STEP[side])
	var across := Vector2(inward.y, inward.x) * Geo.CLEAR_WIDTH / 2.0
	var face := door + inward * RoomWalls.thickness(side) / 2.0
	return Rect2(face - across, Vector2.ZERO).expand(face + across + inward * Geo.CLEAR_DEPTH)
