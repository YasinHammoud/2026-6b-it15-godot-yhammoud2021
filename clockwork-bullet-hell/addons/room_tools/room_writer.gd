@tool
extends RefCounted
## Writes a new room scene inherited from room_base.tscn, in the same plain format
## as the hand-made rooms, so it opens and edits like any other room. Fight rooms
## get one SpawnArea and a copy of a RoomSpawns .tres; the other kinds get their props.

const ROOMS_DIR := "res://scenes/rooms/"
const SPAWNS_DIR := "res://data/rooms/"
const KINDS: Array[String] = ["fight", "treasure", "rest", "special", "shop", "boss"]
## Stage pool kind per room kind (treasure and rest rooms are special rooms).
const POOL_KIND := {"fight": "fight", "treasure": "special", "rest": "surprise", "special": "special",
	"shop": "shop", "boss": "boss"}
const DEFAULT_TITLE := {"treasure": "TREASURE VAULT", "rest": "WATCHMAKER'S REST", "shop": "WATCHMAKER'S SHOP"}
const ICON := {"treasure": "icon_treasure", "rest": "icon_rest", "shop": "icon_shop", "boss": "icon_boss"}
const SPAWN_MARGIN := 48.0
## PlayerSpawn sits this far inside the first door spot (bottom, left, right, top).
const SPAWN_INSET := 56.0

var _ext := PackedStringArray()
var _subs := PackedStringArray()
var _nodes := PackedStringArray()


## `p`: name, kind, size (Vector2), doors (RoomWalls flags), spawns_template (a .tres
## path, fight only), boss_scene (path, boss only), title, tileset (a TileSet path, set
## on `Walls`; empty = stage 1 tiles). Returns {error, scene, spawns}.
func create(p: Dictionary) -> Dictionary:
	var file_name: String = String(p.name).strip_edges().to_snake_case()
	var kind: String = p.kind
	var size: Vector2 = p.size
	var scene_path := ROOMS_DIR + file_name + ".tscn"
	var spawns_path := SPAWNS_DIR + file_name + "_spawns.tres"
	if not RegEx.create_from_string("^[a-z][a-z0-9_]*$").search(file_name):
		return {error = "Name must start with a letter and use only letters, digits and _"}
	if not KINDS.has(kind):
		return {error = "Kind must be one of " + ", ".join(KINDS)}
	if FileAccess.file_exists(scene_path):
		return {error = scene_path + " already exists"}
	if int(p.doors) & 15 == 0:
		return {error = "Pick at least one door spot"}
	_ext.append('[ext_resource type="PackedScene" path="res://scenes/rooms/room_base.tscn" id="1_base"]')
	var root := PackedStringArray(['[node name="%s" instance=ExtResource("1_base")]' % file_name.to_pascal_case()])
	if kind == "fight":
		var err := _copy_spawns(String(p.get("spawns_template", "")), spawns_path)
		if err != "":
			return {error = err}
		root.append('spawns = ExtResource("%s")' % _res("Resource", spawns_path, "2_spawns"))
	var title: String = String(p.get("title", "")).strip_edges()
	if title == "":
		title = DEFAULT_TITLE.get(kind, "")
	if title != "":
		root.append("title = \"%s\"" % title.replace("\\", "\\\\").replace("\"", "\\\""))
	if ICON.has(kind):
		root.append('map_icon = ExtResource("%s")' % _res("Texture2D", "res://assets/ui/minimap/%s.png" % ICON[kind], "mm_icon"))
	_nodes.append("\n".join(root))
	var walls := '[node name="Walls" parent="."]\nsize = Vector2(%d, %d)\ndoors = %d' % [size.x, size.y, int(p.doors) & 15]
	if String(p.get("tileset", "")) != "":
		walls += '\ntileset = ExtResource("%s")' % _res("TileSet", p.tileset, "5_tiles")
	_nodes.append(walls)
	_nodes.append('[node name="PlayerSpawn" parent="."]\nposition = %s' % _vec(spawn_point(size, int(p.doors))))
	_add_content(kind, size, p)
	var text := "[gd_scene format=3]\n\n%s\n\n" % "\n".join(_ext)
	if not _subs.is_empty():
		text += "\n\n".join(_subs) + "\n\n"
	text += "\n\n".join(_nodes) + "\n"
	var file := FileAccess.open(scene_path, FileAccess.WRITE)
	if file == null:
		return {error = "Can't write " + scene_path}
	file.store_string(text)
	file.close()
	return {error = "", scene = scene_path, spawns = spawns_path if kind == "fight" else ""}


func _add_content(kind: String, size: Vector2, p: Dictionary) -> void:
	var c := (size / 2.0).round()
	match kind:
		"fight":
			_subs.append('[sub_resource type="RectangleShape2D" id="Rect_area1"]\nsize = %s' % _vec(spawn_area_rect(size).size))
			var script := _res("Script", "res://scripts/rooms/spawn_area.gd", "3_area")
			_nodes.append('[node name="Area1" type="Area2D" parent="SpawnAreas"]\nposition = %s\ncollision_layer = 0\ncollision_mask = 0\nmonitoring = false\nmonitorable = false\nscript = ExtResource("%s")' % [_vec(spawn_area_rect(size).get_center()), script])
			_nodes.append('[node name="CollisionShape2D" type="CollisionShape2D" parent="SpawnAreas/Area1"]\nshape = SubResource("Rect_area1")')
		"boss":
			var boss_path: String = p.get("boss_scene", "")
			if boss_path != "":
				var id := _res("PackedScene", boss_path, "4_boss")
				_nodes.append('[node name="%s" parent="Enemies" instance=ExtResource("%s")]\nposition = %s'
					% [boss_path.get_file().get_basename().to_pascal_case(), id, _vec(Vector2(c.x, roundf(size.y * 0.28)))])
		"treasure", "rest", "special", "shop":
			_nodes.append('[node name="Props" type="Node2D" parent="."]')
			if kind == "treasure":
				_prop("TreasureChest", "treasure_chest", c)
			elif kind == "rest":
				_prop("RestBench", "rest_bench", c)
			elif kind == "shop":
				_shop(c)


func _shop(c: Vector2) -> void:
	_prop("Shopkeeper", "shopkeeper", c + Vector2(0, -64))
	var pedestal := _res("PackedScene", ROOMS_DIR + "shop_pedestal.tscn", "5_pedestal")
	var stock := [["TickRefill", "tick_refill", 5], ["BrassShield", "brass_shield", 10], ["RepairKit", "repair_kit", 14]]
	for i in stock.size():
		var item := _res("Resource", "res://data/pickups/%s.tres" % stock[i][1], "6_item%d" % i)
		var icon := _res("Texture2D", "res://assets/sprites/pickups/%s.png" % stock[i][1], "7_icon%d" % i)
		_nodes.append('[node name="%s" parent="Props" instance=ExtResource("%s")]\nposition = %s\nitem = ExtResource("%s")\nprice = %d\nicon = ExtResource("%s")'
			% [stock[i][0], pedestal, _vec(c + Vector2((i - 1) * 96, 24)), item, stock[i][2], icon])


func _prop(node_name: String, scene: String, at: Vector2) -> void:
	var id := _res("PackedScene", ROOMS_DIR + scene + ".tscn", "8_" + scene)
	_nodes.append('[node name="%s" parent="Props" instance=ExtResource("%s")]\nposition = %s' % [node_name, id, _vec(at)])


func _copy_spawns(template: String, path: String) -> String:
	if FileAccess.file_exists(path):
		return path + " already exists"
	if not FileAccess.file_exists(template):
		return "Pick a spawns template from " + SPAWNS_DIR
	var text := FileAccess.get_file_as_string(template)
	var lines := text.split("\n")
	lines[0] = RegEx.create_from_string(' uid="[^"]*"').sub(lines[0], "")  # a copy needs its own uid
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return "Can't write " + path
	file.store_string("\n".join(lines))
	return ""


## The SpawnArea a new fight room starts with (room-local): the floor inside the walls
## (the top wall is 3 tiles high) less SPAWN_MARGIN on every side.
static func spawn_area_rect(size: Vector2) -> Rect2:
	var t := RoomWalls.THICKNESS
	var top := RoomWalls.TOP_THICKNESS
	return Rect2(Vector2(t, top) + Vector2.ONE * SPAWN_MARGIN,
		size - Vector2(t * 2.0, top + t) - Vector2.ONE * SPAWN_MARGIN * 2.0)


## Where props go: [[name, position]] for treasure, rest, shop and boss rooms.
static func prop_points(kind: String, size: Vector2) -> Array:
	var c := (size / 2.0).round()
	match kind:
		"treasure":
			return [["chest", c]]
		"rest":
			return [["bench", c]]
		"shop":
			return [["keeper", c + Vector2(0, -64)], ["", c + Vector2(-96, 24)], ["", c + Vector2(0, 24)], ["", c + Vector2(96, 24)]]
		"boss":
			return [["boss", Vector2(c.x, roundf(size.y * 0.28))]]
	return []


static func spawn_point(size: Vector2, doors: int) -> Vector2:
	var c := (size / 2.0).round()
	for side: int in [RoomWalls.WallSide.BOTTOM, RoomWalls.WallSide.LEFT, RoomWalls.WallSide.RIGHT, RoomWalls.WallSide.TOP]:
		if doors & RoomWalls.bit(side):
			return [Vector2(c.x, RoomWalls.TOP_THICKNESS - RoomWalls.THICKNESS + SPAWN_INSET), Vector2(c.x, size.y - SPAWN_INSET),
				Vector2(SPAWN_INSET, _side_door_y(size)), Vector2(size.x - SPAWN_INSET, _side_door_y(size))][side]
	return c


## Height of a side door with door_at 0.5 (like RoomWalls: the middle of the wall below the top wall).
static func _side_door_y(size: Vector2) -> float:
	var top := RoomWalls.TOP_THICKNESS
	return roundf((top + (size.y - top - RoomWalls.THICKNESS) / 2.0) / 16.0) * 16.0


func _res(type: String, path: String, id: String) -> String:
	_ext.append('[ext_resource type="%s" path="%s" id="%s"]' % [type, path, id])
	return id


func _vec(v: Vector2) -> String:
	return "Vector2(%d, %d)" % [v.x, v.y]
