@tool
extends Control
## Editor-only live map of the room scene open in the editor: walls and door spots,
## the space to keep free inside each door (filled red when cover blocks it), spawn
## areas, cover (inner walls lighter), props, enemies and PlayerSpawn. A ghost of
## the piece to add follows the mouse; a click emits `picked` with the room-local
## spot. Only draws the tool's own preview; game visuals stay PNGs.

signal picked(at: Vector2)

const Geo := preload("res://addons/room_tools/room_geometry.gd")
const FLOOR := Color(0.16, 0.15, 0.14)
const WALL := Color(0.55, 0.47, 0.36)
const DOOR := Color(0.95, 0.7, 0.2)
const COVER := Color(0.62, 0.55, 0.45)
const INNER := Color(0.8, 0.72, 0.58)
const KEEP_FREE := Color(0.9, 0.3, 0.25, 0.6)
const SPAWN_AREA := Color(0.3, 0.8, 0.4, 0.25)
const PROP := Color(0.95, 0.85, 0.3)
const ENEMY := Color(0.9, 0.25, 0.25)
const PLAYER := Color(0.35, 0.65, 1.0)
const GHOST := Color(1, 1, 1, 0.35)
const SNAP := 8.0

## Size of the piece the dock would add (for the ghost under the mouse).
var ghost_size := Vector2(32, 32)
var _room: Node
var _mouse := Vector2(-1, -1)
var _scale := 1.0
var _origin := Vector2.ZERO


func show_room(room: Node) -> void:
	_room = room
	queue_redraw()


## Room-local spot under a point of this control, snapped to the grid.
func to_room(p: Vector2) -> Vector2:
	return ((p - _origin) / _scale).snapped(Vector2(SNAP, SNAP))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_mouse = event.position
		queue_redraw()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and _room:
		picked.emit(to_room(event.position))
		accept_event()


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT:
		_mouse = Vector2(-1, -1)
		queue_redraw()


func _draw() -> void:
	var walls := _room.get_node_or_null(^"Walls") as RoomWalls if is_instance_valid(_room) else null
	if walls == null:
		draw_string(get_theme_default_font(), Vector2(4, 16), "Open a room scene to build in it.",
			HORIZONTAL_ALIGNMENT_LEFT, size.x - 8, 12, Color(1, 1, 1, 0.6))
		return
	var room_size: Vector2 = walls.size
	_scale = minf((size.x - 8.0) / room_size.x, (size.y - 8.0) / room_size.y)
	_origin = Vector2((size.x - room_size.x * _scale) / 2.0, 4.0)
	var geo := Geo.new(_room)
	var t := RoomWalls.THICKNESS
	draw_rect(_px(Rect2(Vector2.ZERO, room_size)), WALL)
	draw_rect(_px(walls.inner_rect()), FLOOR)
	for a: Dictionary in geo.spawn_areas:
		draw_rect(_px(a.rect), SPAWN_AREA)
	for side in geo.door_sides():
		var across := Vector2(t, RoomWalls.DOOR_WIDTH) if side >= 2 else Vector2(RoomWalls.DOOR_WIDTH, t)
		draw_rect(_px(Rect2(walls.door_point(side) - across / 2.0, across)), DOOR)  # the door sits at the floor end of the gap
		var clear := geo.door_clearance(side)
		var blocked := geo.obstacles.any(func(o: Dictionary) -> bool: return (o.rect as Rect2).intersects(clear))
		draw_rect(_px(clear), KEEP_FREE, blocked, 1.0)
	for o: Dictionary in geo.obstacles:
		draw_rect(_px(o.rect), INNER if o.node is InnerWall else COVER)
	for group in [^"Props", ^"Enemies"]:
		var parent := _room.get_node_or_null(group)
		if parent:
			for node in parent.get_children():
				if node is Node2D:
					draw_circle(_pt(geo.local_xform(node).origin), 3.0, PROP if group == ^"Props" else ENEMY)
	var spawn := _room.get_node_or_null(^"PlayerSpawn") as Node2D
	if spawn:
		draw_circle(_pt(geo.local_xform(spawn).origin), 3.0, PLAYER)
	if _mouse.x >= 0.0:
		var at: Vector2 = (to_room(_mouse) - ghost_size / 2.0).snapped(Vector2(16, 16))  # like RoomBuilder.on_grid
		draw_rect(_px(Rect2(at, ghost_size)), GHOST, false, 1.0)


func _px(r: Rect2) -> Rect2:
	return Rect2(_origin + r.position * _scale, r.size * _scale)


func _pt(p: Vector2) -> Vector2:
	return _origin + p * _scale
