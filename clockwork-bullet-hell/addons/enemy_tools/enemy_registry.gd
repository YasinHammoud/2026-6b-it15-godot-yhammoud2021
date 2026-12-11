@tool
extends RefCounted
## Where an enemy is used: the rooms' spawn rules (data/rooms/*_spawns.tres, the pools
## Room rolls its waves from) and the test arena's pick list (ui/menu/dev_panel.tscn).
## Adding writes plain text blocks into those files (one ext_resource plus one
## SpawnRule sub_resource or one placed DevPickRow), like the room tool does with the stage.

const SPAWNS_DIR := "res://data/rooms/"
const DEV_PANEL := "res://ui/menu/dev_panel.tscn"
const DEV_LIST := "EnemyList/Enemies"
const ENEMY_SCENES := "res://scenes/enemies/"


## Every enemy scene in scenes/enemies/.
static func enemy_scenes() -> Array[String]:
	var paths: Array[String] = []
	for file in DirAccess.get_files_at(ENEMY_SCENES):
		if file.ends_with(".tscn"):
			paths.append(ENEMY_SCENES + file)
	return paths


static func spawn_files() -> Array[String]:
	var paths: Array[String] = []
	for file in DirAccess.get_files_at(SPAWNS_DIR):
		if file.ends_with("_spawns.tres"):
			paths.append(SPAWNS_DIR + file)
	return paths


## Spawns files with a rule for `scene_path`.
static func rooms_with(scene_path: String) -> Array[String]:
	var found: Array[String] = []
	for path in spawn_files():
		if FileAccess.get_file_as_string(path).contains('path="%s"' % scene_path):
			found.append(path)
	return found


static func in_dev_panel(scene_path: String) -> bool:
	return FileAccess.get_file_as_string(DEV_PANEL).contains('path="%s"' % scene_path)


## Adds a SpawnRule for `scene_path` to a RoomSpawns .tres. Returns an error or "".
static func add_to_spawns(spawns_path: String, scene_path: String, weight: float, max_per_wave: int) -> String:
	var lines := _read(spawns_path)
	if lines.is_empty():
		return "Can't read " + spawns_path
	if "\n".join(lines).contains('path="%s"' % scene_path):
		return "%s already spawns %s" % [spawns_path.get_file(), scene_path.get_file()]
	var tag := scene_path.get_file().get_basename()
	var rule_id := ""
	var last_ext := -1
	var resource_at := -1
	var rules_at := -1
	for i in lines.size():
		if lines[i].begins_with("[ext_resource"):
			last_ext = i
			if lines[i].contains("spawn_rule.gd"):
				rule_id = RegEx.create_from_string(' id="([^"]+)"').search(lines[i]).get_string(1)
		elif lines[i].begins_with("[resource]"):
			resource_at = i
		elif lines[i].begins_with("rules = "):
			rules_at = i
	if rule_id == "" or resource_at < 0 or rules_at < 0 or not lines[rules_at].ends_with("])"):
		return spawns_path.get_file() + " doesn't look like a RoomSpawns file with rules"
	lines[rules_at] = lines[rules_at].trim_suffix("])") + ', SubResource("Rule_%s")])' % tag
	var block := PackedStringArray(['[sub_resource type="Resource" id="Rule_%s"]' % tag,
		'script = ExtResource("%s")' % rule_id, 'enemy_scene = ExtResource("3_%s")' % tag])
	if not is_equal_approx(weight, 1.0):
		block.append("weight = %s" % str(weight))
	if max_per_wave > 0:
		block.append("max_per_wave = %d" % max_per_wave)
	block.append("")
	for k in range(block.size() - 1, -1, -1):
		lines.insert(resource_at, block[k])
	lines.insert(last_ext + 1, '[ext_resource type="PackedScene" path="%s" id="3_%s"]' % [scene_path, tag])
	return _write(spawns_path, lines)


## Places a DevPickRow for `scene_path` at the end of the test arena's enemy list.
static func add_to_dev_panel(scene_path: String, label: String) -> String:
	if in_dev_panel(scene_path):
		return "The test arena already lists " + scene_path.get_file()
	var lines := _read(DEV_PANEL)
	var tag := scene_path.get_file().get_basename()
	var last_ext := -1
	var last_row := -1
	for i in lines.size():
		if lines[i].begins_with("[ext_resource"):
			last_ext = i
		elif lines[i].begins_with("[node") and lines[i].contains('parent="%s"' % DEV_LIST):
			last_row = i
	if last_row < 0:
		return "dev_panel.tscn has no %s list" % DEV_LIST
	var at := last_row + 1
	while at < lines.size() and not lines[at].begins_with("["):
		at += 1
	var block := PackedStringArray(['[node name="%s" parent="%s" instance=ExtResource("3_row")]' % [tag.to_pascal_case(), DEV_LIST],
		"layout_mode = 2", 'scene = ExtResource("e_%s")' % tag, 'label_text = "%s"' % label.replace("\"", "'"), ""])
	for k in range(block.size() - 1, -1, -1):
		lines.insert(at, block[k])
	lines.insert(last_ext + 1, '[ext_resource type="PackedScene" path="%s" id="e_%s"]' % [scene_path, tag])
	return _write(DEV_PANEL, lines)


static var _crlf := false


static func _read(path: String) -> PackedStringArray:
	var text := FileAccess.get_file_as_string(path)
	_crlf = text.contains("\r\n")
	return text.replace("\r\n", "\n").split("\n") if text != "" else PackedStringArray()


static func _write(path: String, lines: PackedStringArray) -> String:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return "Can't write " + path
	var out := "\n".join(lines)
	file.store_string(out.replace("\n", "\r\n") if _crlf else out)
	return ""
