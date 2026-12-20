class_name Minimap
extends Control
## The floor map, uncovered as you explore: visited rooms, the rooms next to them
## (with their icon: shop, treasure, boss...), door links and the current room.
## The grid of MinimapCells is placed in minimap.tscn (FloorPlan.MAX_SIZE).

var _rooms: Dictionary = {}  # Vector2i -> Room
var _visited: Dictionary[Vector2i, bool] = {}
var _current: Vector2i
var _offset: Vector2i
var _low: Vector2i
var _span: Vector2i

@onready var _cells: GridContainer = $Cells


## New floor: forgets what was explored and centres the floor in the grid.
func set_floor(rooms: Dictionary) -> void:
	_rooms = rooms
	_visited.clear()
	_measure()


## A secret room was found: it joins the map, everything explored stays.
func add_room(cell: Vector2i, room: Room) -> void:
	_rooms[cell] = room
	_measure()


func _measure() -> void:
	var low := Vector2i(1 << 20, 1 << 20)
	var high := -low
	for c: Vector2i in _rooms:
		low = low.min(c)
		high = high.max(c)
	_low = low
	_span = high - low + Vector2i.ONE
	_place()
	_refresh()


func visit(cell: Vector2i) -> void:
	_visited[cell] = true
	_current = cell
	_place()
	_refresh()


## Centres the floor in the grid. A floor wider or taller than the grid can't fit,
## so on that axis the map scrolls to keep the current room in the middle.
func _place() -> void:
	var grid := Vector2i(_cells.columns, _cells.get_child_count() / _cells.columns)
	_offset = (grid - _span) / 2 - _low
	if _span.x > grid.x:
		_offset.x = grid.x / 2 - _current.x
	if _span.y > grid.y:
		_offset.y = grid.y / 2 - _current.y


func _refresh() -> void:
	var columns: int = _cells.columns
	for i in _cells.get_child_count():
		var c := Vector2i(i % columns, i / columns) - _offset
		var state: MinimapCell.State = _state(c)
		var icon: Texture2D = (_rooms[c] as Room).map_icon if _rooms.has(c) else null
		(_cells.get_child(i) as MinimapCell).show_state(state, icon,
				_linked(c, c + Vector2i.RIGHT), _linked(c, c + Vector2i.DOWN))


func _state(c: Vector2i) -> MinimapCell.State:
	if not _rooms.has(c):
		return MinimapCell.State.HIDDEN
	if c == _current and _visited.has(c):
		return MinimapCell.State.CURRENT
	if _visited.has(c):
		return MinimapCell.State.VISITED
	for step: Vector2i in RoomWalls.STEP:
		if _visited.has(c + step):
			return MinimapCell.State.SEEN
	return MinimapCell.State.HIDDEN


## Rooms next to each other are joined by a door; shown once one of them is visited.
func _linked(a: Vector2i, b: Vector2i) -> bool:
	return _rooms.has(a) and _rooms.has(b) and (_visited.has(a) or _visited.has(b))
