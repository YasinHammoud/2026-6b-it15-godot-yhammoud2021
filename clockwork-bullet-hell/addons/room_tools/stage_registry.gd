@tool
extends RefCounted
## Reads and edits which rooms are placed in stage.tscn. The stage's groups are the
## room pools FloorBuilder fills the floor plans from (see Stage.build_floor()).
## Adding a room writes one ext_resource and one node block into stage.tscn, so the
## room is a normal placed instance there.

const STAGE_PATH := "res://scenes/stages/stage.tscn"
## Every stage scene, in run order (index 0 = stage 1).
const STAGES: Array[String] = ["res://scenes/stages/stage.tscn", "res://scenes/stages/stage_2.tscn",
	"res://scenes/stages/stage_3.tscn", "res://scenes/stages/stage_top.tscn"]
const ROOM_BASE := "res://scenes/rooms/room_base.tscn"
const ROOMS_DIR := "res://scenes/rooms/"
const FLOOR_SLOT := preload("res://scripts/stages/floor_slot.gd")
## Stage group per room kind (each is a pool of rooms for that FloorSlot role).
const POOL_OF := {"fight": "Rooms/Pool", "special": "Rooms/Special", "shop": "Rooms/Shops", "boss": "Rooms/BossRooms",
	"surprise": "Rooms/Surprise", "secret": "Rooms/Secrets"}
const KIND_OF_ROLE: Array[String] = ["start", "fight", "special", "shop", "boss", "surprise"]
## Rooms in a group sit this far apart along x (see PROJECT.md).
const ROW_STEP := 1200.0


## Every room placed in the stage: [{name, scene, kind, position}] (position in the stage).
static func rooms(stage_path: String = STAGE_PATH) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var state := _stage_state(stage_path)
	var origin: Dictionary = {".": Vector2.ZERO}
	for i in state.get_node_count():
		var path := _clean(state.get_node_path(i))
		var parent := _clean(state.get_node_path(i, true))
		var pos: Vector2 = origin.get(parent, Vector2.ZERO) + _position(state, i)
		origin[path] = pos
		var scene := state.get_node_instance(i)
		if scene == null:
			continue
		var kind: String = ""
		for k: String in POOL_OF:
			if POOL_OF[k] == parent:
				kind = k
		if parent == "Rooms" and state.get_node_name(i) == &"StartRoom":
			kind = "start"
		if kind != "":
			found.append({name = String(state.get_node_name(i)), scene = scene.resource_path, kind = kind,
				position = pos, stage = stage_path})
	return found


## The rooms of every stage in STAGES (each with its `stage`).
static func all_rooms() -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for stage_path in STAGES:
		if ResourceLoader.exists(stage_path):
			found.append_array(rooms(stage_path))
	return found


## The stage's random floor recipe (its `floor_recipe`), or null.
static func recipe(stage_path: String) -> FloorRecipe:
	var state := _stage_state(stage_path)
	for j in state.get_node_property_count(0):
		if state.get_node_property_name(0, j) == &"floor_recipe":
			return state.get_node_property_value(0, j) as FloorRecipe
	return null


## The placed floor plans: [{name, slots: {Vector2i: kind}}], top-left slot at (0, 0).
static func floor_plans(stage_path: String = STAGE_PATH) -> Array[Dictionary]:
	var plans: Array[Dictionary] = []
	var state := _stage_state(stage_path)
	for i in state.get_node_count():
		if _clean(state.get_node_path(i, true)) != "FloorPlans" or state.get_node_instance(i) == null:
			continue
		var plan := state.get_node_instance(i).instantiate()
		var slots: Dictionary = {}
		var low := Vector2i(1 << 20, 1 << 20)
		for child in plan.get_children():
			if child.get_script() == FLOOR_SLOT:
				var cell := Vector2i(((child as Node2D).position / 64.0).round())
				slots[cell] = KIND_OF_ROLE[int(child.get(&"role"))]
				low = low.min(cell)
		var moved: Dictionary = {}
		for cell: Vector2i in slots:
			moved[cell - low] = slots[cell]
		plans.append({name = String(state.get_node_name(i)), slots = moved})
		plan.free()
	return plans


## Room scenes in scenes/rooms/ made from room_base.tscn.
static func room_scenes() -> Array[String]:
	var paths: Array[String] = []
	for file in DirAccess.get_files_at(ROOMS_DIR):
		var path := ROOMS_DIR + file
		if file.ends_with(".tscn") and path != ROOM_BASE \
				and FileAccess.get_file_as_string(path).contains('path="%s"' % ROOM_BASE):
			paths.append(path)
	return paths


## Places `scene_path` as `node_name` in the stage group for `kind`, right of the last
## room there. Returns an error text, or "" when done.
static func register(scene_path: String, kind: String, node_name: String, stage_path: String = STAGE_PATH) -> String:
	if not POOL_OF.has(kind):
		return "No stage pool for kind '%s'" % kind
	var group: String = POOL_OF[kind]
	var x := -ROW_STEP
	for room in rooms(stage_path):
		if room.scene == scene_path:
			return "%s is already in the stage" % scene_path
		if POOL_OF.get(room.kind, "") == group:
			x = maxf(x, _local_x(room.name, group, stage_path))
	var text := FileAccess.get_file_as_string(stage_path)
	var crlf := text.contains("\r\n")
	var lines := text.replace("\r\n", "\n").split("\n")
	var id := "rt_" + scene_path.get_file().get_basename()
	var last_ext := -1
	var group_at := -1
	var last_child := -1
	for i in lines.size():
		if lines[i].begins_with("[ext_resource"):
			last_ext = i
		elif lines[i].begins_with("[node name=\"%s\"" % group.get_file()) and lines[i].contains("parent=\"Rooms\""):
			group_at = i
		elif lines[i].begins_with("[node") and lines[i].contains("parent=\"%s\"" % group):
			last_child = i
	if group_at < 0:
		return "%s has no %s node" % [stage_path.get_file(), group]
	var block := PackedStringArray(['[node name="%s" parent="%s" instance=ExtResource("%s")]' % [node_name, group, id],
		"position = Vector2(%d, 0)" % int(x + ROW_STEP), ""])
	var insert_at := _block_end(lines, maxi(group_at, last_child))
	for k in range(block.size() - 1, -1, -1):
		lines.insert(insert_at, block[k])
	lines.insert(last_ext + 1, '[ext_resource type="PackedScene" path="%s" id="%s"]' % [scene_path, id])
	var out := "\n".join(lines)
	var file := FileAccess.open(stage_path, FileAccess.WRITE)
	if file == null:
		return "Can't write %s" % stage_path
	file.store_string(out.replace("\n", "\r\n") if crlf else out)
	return ""


## Line index just after the node block that starts at `start` (before the next header).
static func _block_end(lines: PackedStringArray, start: int) -> int:
	var i := start + 1
	while i < lines.size() and not lines[i].begins_with("["):
		i += 1
	return i


static func _local_x(node_name: String, group: String, stage_path: String) -> float:
	var state := _stage_state(stage_path)
	for i in state.get_node_count():
		if _clean(state.get_node_path(i)) == group + "/" + node_name:
			return _position(state, i).x
	return 0.0


static func _stage_state(stage_path: String = STAGE_PATH) -> SceneState:
	var scene := ResourceLoader.load(stage_path, "PackedScene", ResourceLoader.CACHE_MODE_REPLACE) as PackedScene
	return scene.get_state()


static func _position(state: SceneState, i: int) -> Vector2:
	for j in state.get_node_property_count(i):
		if state.get_node_property_name(i, j) == &"position":
			return state.get_node_property_value(i, j)
	return Vector2.ZERO


static func _clean(path: NodePath) -> String:
	var s := String(path)
	return s.substr(2) if s.begins_with("./") else s
