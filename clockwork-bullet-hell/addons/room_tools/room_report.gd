@tool
extends RefCounted
## Runs the checks: one room, or every room scene plus the floor plans.
## A section is {title, scene, issues}; an issue is {level, text, node}.

const Checker := preload("res://addons/room_tools/room_checker.gd")
const FloorCheck := preload("res://addons/room_tools/floor_checker.gd")
const Registry := preload("res://addons/room_tools/stage_registry.gd")
const LEVEL_TAGS: Array[String] = ["ok", "WARN", "ERROR"]


## Kind of the room at `scene_path` from where it is placed in the stage, else a guess.
static func kind_of(scene_path: String, root: Node) -> String:
	for room in Registry.all_rooms():
		if room.scene == scene_path:
			return room.kind
	return Checker.guess_kind(root)


## Checks a room node (an open scene or a fresh instance).
static func check_room(root: Node, scene_path: String) -> Dictionary:
	var kind := kind_of(scene_path, root)
	var issues := Checker.new().check(root, kind)
	if Registry.POOL_OF.has(kind) and not Registry.all_rooms().any(func(r: Dictionary) -> bool: return r.scene == scene_path):
		issues.append({level = Checker.WARN, text = "Not placed in a stage under %s yet" % Registry.POOL_OF[kind], node = NodePath()})
	return {title = "%s (%s)" % [scene_path.get_file(), kind], scene = scene_path, issues = issues}


static func check_all() -> Array[Dictionary]:
	var sections: Array[Dictionary] = []
	var rooms := Registry.all_rooms()
	var kinds: Dictionary = {}
	var paths := Registry.room_scenes()
	for room in rooms:
		kinds[room.scene] = room.kind
		if not paths.has(room.scene):
			paths.append(room.scene)
	var info: Dictionary = {}
	for path in paths:
		var root := (load(path) as PackedScene).instantiate()
		var walls := root.get_node_or_null(^"Walls") as RoomWalls
		info[path] = {size = walls.size if walls else Vector2(640, 360), doors = walls.doors if walls else 0}
		var kind: String = kinds.get(path, Checker.guess_kind(root))
		sections.append({title = "%s (%s)" % [path.get_file(), kind], scene = path, issues = Checker.new().check(root, kind)})
		root.free()
	for stage_path in Registry.STAGES:
		if not ResourceLoader.exists(stage_path):
			continue
		var own := rooms.filter(func(r: Dictionary) -> bool: return r.stage == stage_path)
		sections.append({title = "Floor plans and %s" % stage_path.get_file(), scene = stage_path,
			issues = FloorCheck.new().check(Array(own, TYPE_DICTIONARY, &"", null), info, stage_path)})
	sections.append({title = "Unplaced rooms", scene = "", issues = FloorCheck.new().unplaced(rooms)})
	return sections


static func count(sections: Array[Dictionary], level: int) -> int:
	var n := 0
	for section in sections:
		for issue: Dictionary in section.issues:
			if issue.level == level:
				n += 1
	return n


## Plain text report (for the headless command and the skill).
static func to_text(sections: Array[Dictionary]) -> String:
	var out := PackedStringArray()
	for section in sections:
		var worst := 0
		for issue: Dictionary in section.issues:
			worst = maxi(worst, issue.level)
		out.append("%s %s" % ["[%s]" % LEVEL_TAGS[worst], section.title])
		for issue: Dictionary in section.issues:
			var where := "" if issue.node.is_empty() else "  (%s)" % issue.node
			out.append("    %s: %s%s" % [LEVEL_TAGS[issue.level], issue.text, where])
	out.append("%d errors, %d warnings" % [count(sections, Checker.ERROR), count(sections, Checker.WARN)])
	return "\n".join(out)
