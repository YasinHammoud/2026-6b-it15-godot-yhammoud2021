@tool
extends VBoxContainer
## "Build in open room" part of the Rooms dock: pick a piece (pillar, cover wall or
## a wall of any size) and click the live map to place it under the open room's
## `Obstacles` as a real scene instance (undoable with Ctrl+Z). Emits `built` so
## the dock re-checks the room.

signal built

const PIECES: Array[Dictionary] = [
	{name = "Pillar", scene = "res://scenes/rooms/pillar.tscn", size = Vector2(32, 32)},
	{name = "LowWallH", scene = "res://scenes/rooms/low_wall_h.tscn", size = Vector2(96, 16)},
	{name = "LowWallV", scene = "res://scenes/rooms/low_wall_v.tscn", size = Vector2(16, 96)},
	{name = "Wall", scene = "res://scenes/rooms/inner_wall.tscn", size = Vector2.ZERO},
]

@onready var _piece: OptionButton = $Form/Piece
@onready var _width: SpinBox = $Form/Width
@onready var _height: SpinBox = $Form/Height
@onready var _layout: Control = $Layout
@onready var _refresh: Timer = $Refresh


func _ready() -> void:
	if EditorInterface.get_edited_scene_root() and EditorInterface.get_edited_scene_root().is_ancestor_of(self):
		return  # room_dock.tscn opened as a scene: stay a plain layout
	_piece.item_selected.connect(func(_i: int) -> void: _update_fields())
	_width.value_changed.connect(func(_v: float) -> void: _update_fields())
	_height.value_changed.connect(func(_v: float) -> void: _update_fields())
	_layout.picked.connect(_add)
	$AddCentre.pressed.connect(func() -> void:
		var walls := _walls()
		if walls:
			_add(walls.size / 2.0))
	_refresh.timeout.connect(_on_refresh)
	_refresh.start()
	_update_fields()


func _walls() -> RoomWalls:
	var root := EditorInterface.get_edited_scene_root()
	return root.get_node_or_null(^"Walls") as RoomWalls if root else null


func _piece_size() -> Vector2:
	var size: Vector2 = PIECES[_piece.selected].size
	return size if size != Vector2.ZERO else Vector2(_width.value, _height.value)


func _update_fields() -> void:
	var custom: bool = PIECES[_piece.selected].size == Vector2.ZERO
	for field in ["Width", "WidthLabel", "Height", "HeightLabel"]:
		get_node("Form/" + field).visible = custom
	_layout.ghost_size = _piece_size()
	_layout.queue_redraw()


## Keeps the map in step with the open scene (moves, resizes, undo) while visible.
func _on_refresh() -> void:
	if not is_visible_in_tree():
		return
	var walls := _walls()
	_layout.show_room(walls.get_parent() if walls else null)


## Centre for a piece of `size` near `at` whose edges sit on the 16 px tile grid.
static func on_grid(at: Vector2, size: Vector2) -> Vector2:
	return (at - size / 2.0).snapped(Vector2(16, 16)) + size / 2.0


## Adds the picked piece under Obstacles at room-local `at`, as one undo step.
func _add(at: Vector2) -> void:
	var root := EditorInterface.get_edited_scene_root()
	var obstacles := root.get_node_or_null(^"Obstacles") as Node2D if root else null
	if obstacles == null:
		return
	var piece: Dictionary = PIECES[_piece.selected]
	var node := (load(piece.scene) as PackedScene).instantiate() as Node2D
	node.name = piece.name
	if node is InnerWall:
		(node as InnerWall).size = _piece_size()
	at = on_grid(at, _piece_size())
	node.position = obstacles.transform.affine_inverse() * at  # Obstacles sits directly under the room
	var undo := EditorInterface.get_editor_undo_redo()
	undo.create_action("Add %s to %s" % [piece.name, root.name])
	undo.add_do_method(obstacles, &"add_child", node, true)
	undo.add_do_method(node, &"set_owner", root)
	undo.add_do_reference(node)
	undo.add_undo_method(obstacles, &"remove_child", node)
	undo.commit_action()
	EditorInterface.get_selection().clear()
	EditorInterface.get_selection().add_node(node)
	_layout.show_room(root)
	built.emit()
