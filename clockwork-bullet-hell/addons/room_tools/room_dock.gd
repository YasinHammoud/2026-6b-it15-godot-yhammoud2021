@tool
extends VBoxContainer
## The Rooms dock: makes a room scene (RoomWriter), places it in its stage pool
## (StageRegistry), opens it and checks it. "Open room" checks the edited scene,
## "All + floors" every room and floor plan. Double-click a result to go to it.

const Writer := preload("res://addons/room_tools/room_writer.gd")
const Registry := preload("res://addons/room_tools/stage_registry.gd")
const Report := preload("res://addons/room_tools/room_report.gd")
const ICONS: Array[StringName] = [&"StatusSuccess", &"StatusWarning", &"StatusError"]

@onready var _name: LineEdit = $Form/Name
@onready var _kind: OptionButton = $Form/Kind
@onready var _width: SpinBox = $Form/Width
@onready var _height: SpinBox = $Form/Height
@onready var _spawns: OptionButton = $Form/Spawns
@onready var _boss: OptionButton = $Form/Boss
@onready var _title: LineEdit = $Form/Title
@onready var _doors: Array[CheckBox] = [$Doors/Top, $Doors/Bottom, $Doors/Left, $Doors/Right]
@onready var _add_to_stage: CheckBox = $AddToStage
@onready var _results: ItemList = $Results
@onready var _preview: Control = $Preview
@onready var _fit: Label = $Fit

## Floor plans from the stage, read once (Refresh by pressing "All + floors").
var _plans: Array[Dictionary] = []


func _ready() -> void:
	if EditorInterface.get_edited_scene_root() and EditorInterface.get_edited_scene_root().is_ancestor_of(self):
		return  # room_dock.tscn opened as a scene: stay a plain layout
	_fill(_spawns, Writer.SPAWNS_DIR, ".tres")
	_fill(_boss, "res://scenes/bosses/", ".tscn")
	_kind.item_selected.connect(_on_kind_selected)
	$Create.pressed.connect(_on_create)
	$CheckButtons/CheckOpen.pressed.connect(_on_check_open)
	$CheckButtons/CheckAll.pressed.connect(func() -> void:
		_plans = Registry.floor_plans()
		_update_preview()
		_show(Report.check_all()))
	_results.item_activated.connect(_on_result_activated)
	$Build.built.connect(_on_check_open)
	_width.value_changed.connect(func(_v: float) -> void: _update_preview())
	_height.value_changed.connect(func(_v: float) -> void: _update_preview())
	for box in _doors:
		box.toggled.connect(func(_on: bool) -> void: _update_preview())
	_plans = Registry.floor_plans()
	_on_kind_selected(_kind.selected)


func _door_flags() -> int:
	var doors := 0
	for side in 4:
		if _doors[side].button_pressed:
			doors |= RoomWalls.bit(side)
	return doors


## Redraws the preview and says which floor plan slots these door spots can fill.
func _update_preview() -> void:
	var kind: String = Writer.KINDS[_kind.selected]
	var doors := _door_flags()
	_preview.show_room(Vector2(_width.value, _height.value), doors, kind)
	var pool: String = Writer.POOL_KIND[kind]
	var total := 0
	var fits := 0
	var plans_hit := 0
	for plan in _plans:
		var hit := false
		for cell: Vector2i in plan.slots:
			if plan.slots[cell] != pool:
				continue
			total += 1
			var needed := 0
			for side in 4:
				if plan.slots.has(cell + RoomWalls.STEP[side]):
					needed |= RoomWalls.bit(side)
			if doors & needed == needed:
				fits += 1
				hit = true
		if hit:
			plans_hit += 1
	if doors == 0:
		_fit.text = "Pick at least one door spot."
	elif fits == 0:
		_fit.text = "These doors fit none of the %d %s slots in the floor plans: the room would never be used." % [total, pool]
	else:
		_fit.text = "Fits %d of %d %s slots (in %d of %d floor plans)." % [fits, total, pool, plans_hit, _plans.size()]
	_fit.modulate = Color(1, 0.55, 0.45) if fits == 0 else Color(1, 1, 1, 0.8)


func _fill(button: OptionButton, dir: String, ext: String) -> void:
	button.clear()
	for file in DirAccess.get_files_at(dir):
		if file.ends_with(ext):
			button.add_item(file.get_basename())
			button.set_item_metadata(button.item_count - 1, dir + file)


## Shows only the fields that the picked kind uses.
func _on_kind_selected(index: int) -> void:
	var kind: String = Writer.KINDS[index]
	for field in ["Spawns", "Boss", "Title"]:
		var used: bool = {"Spawns": kind == "fight", "Boss": kind == "boss", "Title": kind != "fight" and kind != "boss"}[field]
		get_node("Form/" + field).visible = used
		get_node("Form/%sLabel" % field).visible = used
	_update_preview()


func _on_create() -> void:
	var kind: String = Writer.KINDS[_kind.selected]
	var doors := 0
	for side in 4:
		if _doors[side].button_pressed:
			doors |= RoomWalls.bit(side)
	var result := Writer.new().create({name = _name.text, kind = kind, doors = doors, title = _title.text,
		size = Vector2(_width.value, _height.value),
		spawns_template = _spawns.get_item_metadata(_spawns.selected) if _spawns.selected >= 0 else "",
		boss_scene = _boss.get_item_metadata(_boss.selected) if _boss.selected >= 0 else ""})
	if result.error != "":
		_show([{title = "Create room", scene = "", issues = [{level = 2, text = result.error, node = NodePath()}]}])
		return
	var fs := EditorInterface.get_resource_filesystem()
	fs.update_file(result.scene)
	if result.spawns != "":
		fs.update_file(result.spawns)
	var notes: Array = [{level = 0, text = "Created " + result.scene, node = NodePath()}]
	if _add_to_stage.button_pressed:
		notes.append(_place(result.scene, Writer.POOL_KIND[kind]))
	EditorInterface.open_scene_from_path(result.scene)
	var section := Report.check_room(EditorInterface.get_edited_scene_root(), result.scene)
	section.issues = notes + section.issues
	_show([section])
	_name.clear()


## Places the room in stage.tscn (saving and reloading the stage if it is open).
func _place(scene_path: String, pool_kind: String) -> Dictionary:
	var stage_open := EditorInterface.get_open_scenes().has(Registry.STAGE_PATH)
	if stage_open:
		EditorInterface.save_all_scenes()
	var err := Registry.register(scene_path, pool_kind, scene_path.get_file().get_basename().to_pascal_case())
	if err != "":
		return {level = 2, text = err, node = NodePath()}
	EditorInterface.get_resource_filesystem().update_file(Registry.STAGE_PATH)
	if stage_open:
		EditorInterface.reload_scene_from_path(Registry.STAGE_PATH)
	return {level = 0, text = "Placed in stage.tscn under " + Registry.POOL_OF[pool_kind], node = NodePath()}


func _on_check_open() -> void:
	var root := EditorInterface.get_edited_scene_root()
	if root == null or root.get_node_or_null(^"Walls") is not RoomWalls:
		_show([{title = "Open a room scene first", scene = "", issues = []}])
		return
	_show([Report.check_room(root, root.scene_file_path)])


func _show(sections: Array) -> void:
	_results.clear()
	for section: Dictionary in sections:
		var worst := 0
		for issue: Dictionary in section.issues:
			worst = maxi(worst, issue.level)
		_add_line(section.title, worst, section.scene, NodePath())
		for issue: Dictionary in section.issues:
			_add_line("    " + issue.text, issue.level, section.scene, issue.node)


func _add_line(text: String, level: int, scene: String, node: NodePath) -> void:
	var index := _results.add_item(text, get_theme_icon(ICONS[level], &"EditorIcons"))
	_results.set_item_tooltip(index, text.strip_edges())
	_results.set_item_metadata(index, {scene = scene, node = node})


## Opens the room the line is about and selects its node.
func _on_result_activated(index: int) -> void:
	var meta: Dictionary = _results.get_item_metadata(index)
	if meta.scene == "":
		return
	EditorInterface.open_scene_from_path(meta.scene)
	var root := EditorInterface.get_edited_scene_root()
	var node := root.get_node_or_null(meta.node) if root and not (meta.node as NodePath).is_empty() else null
	if node:
		EditorInterface.get_selection().clear()
		EditorInterface.get_selection().add_node(node)
		EditorInterface.edit_node(node)
