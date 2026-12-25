@tool
extends RefCounted
## Checks enemy scenes: the scene loads, its EnemyData and AttackData are there and make
## sense, the Body sprite fits its size class (assets/README.md), the hitbox, collision
## layers and nodes its script needs, and that rooms and the test arena use it.
## A section is {title, scene, issues}; an issue is {level, text, node}, like the room checker.

const Kinds := preload("res://addons/enemy_tools/enemy_kinds.gd")
const Registry := preload("res://addons/enemy_tools/enemy_registry.gd")
const PASS := 0
const WARN := 1
const ERROR := 2
const LEVEL_TAGS: Array[String] = ["ok", "WARN", "ERROR"]
## EnemyBrain.DISTANCE_BAND: a burst enemy closer than keep_distance minus this backs off.
const DISTANCE_BAND := 20.0

var _issues: Array = []


static func check_all() -> Array[Dictionary]:
	var sections: Array[Dictionary] = []
	var used: Array[String] = []
	for path in Registry.enemy_scenes():
		var section := check_scene(path)
		sections.append(section)
		used.append_array(section.get("data", []))
	var loose: Array = []
	for file in DirAccess.get_files_at(Kinds.ENEMY_DATA):
		if file.ends_with(".tres") and not used.has(Kinds.ENEMY_DATA + file):
			loose.append({level = WARN, text = file + " is not used by any enemy scene", node = NodePath()})
	sections.append({title = "data/enemies", scene = "", issues = loose})
	return sections


## Checks one enemy scene file (`root` = an edited scene to check instead of loading it).
static func check_scene(path: String, root: Node = null) -> Dictionary:
	var checker: RefCounted = load("res://addons/enemy_tools/enemy_checker.gd").new()
	var data_paths: Array[String] = []
	var free_it := root == null
	if root == null:
		var packed := ResourceLoader.load(path, "PackedScene", ResourceLoader.CACHE_MODE_REPLACE) as PackedScene
		root = packed.instantiate() if packed else null
	if root == null:
		checker._add(ERROR, "The scene doesn't load")
	else:
		checker._check(root, path)
		var data: EnemyData = root.get(&"data") if root is Enemy else null
		if data:
			data_paths.append(data.resource_path)
		if free_it:
			root.free()
	return {title = path.get_file(), scene = path, issues = checker._issues, data = data_paths}


func _check(root: Node, path: String) -> void:
	if not root is Enemy:
		_add(ERROR, "The root has no Enemy script (enemy.gd or one that extends it)")
		return
	var enemy := root as Enemy
	var data := enemy.data
	if data == null:
		_add(ERROR, "No EnemyData set as `data` on the root")
		return
	if not data.resource_path.begins_with(Kinds.ENEMY_DATA):
		_add(WARN, "Its EnemyData isn't a .tres in data/enemies/")
	if not enemy.is_in_group(&"enemies"):
		_add(ERROR, "The root isn't in the group `enemies` (bullets, spacing and room counts use it)")
	var attack := Kinds.attack_of_script(enemy.get_script().resource_path)
	var flies: bool = attack != "" and Kinds.ATTACKS[attack].get("flies", false)
	var mask := 2 if flies else (3 if Kinds.OVER_WATER.has(enemy.get_script().resource_path) else 35)
	if enemy.collision_layer != 4 or enemy.collision_mask != mask:
		_add(ERROR, "Collision layer must be 3 (enemies, value 4) and mask %d (35 = world + player + water, 3 = it crosses water, 2 = it flies)" % mask)
	var shape := enemy.get_node_or_null(^"CollisionShape2D") as CollisionShape2D
	var radius := 0.0
	if shape == null or not shape.shape is CircleShape2D:
		_add(ERROR, "Needs a CollisionShape2D with a CircleShape2D (the hitbox)", ^"CollisionShape2D")
	else:
		radius = (shape.shape as CircleShape2D).radius
	for node: String in ["Health", "BulletEmitter"]:
		if enemy.get_node_or_null(node) == null:
			_add(ERROR, "Missing the %s node" % node)
	_check_body(enemy, data, radius, path)
	_check_behaviour(enemy, data, attack)
	_check_attack(data.attack, attack)
	if Registry.rooms_with(path).is_empty():
		_add(WARN, "No room spawns it (add a SpawnRule in data/rooms/*_spawns.tres)")
	if not Registry.in_dev_panel(path):
		_add(WARN, "Not in the test arena list (ui/menu/dev_panel.tscn)")


func _check_body(enemy: Node, data: EnemyData, radius: float, path: String) -> void:
	var body := enemy.get_node_or_null(^"Body") as Sprite2D
	if body == null or body.texture == null:
		_add(ERROR, "Needs a Body Sprite2D with a PNG", ^"Body")
		return
	var art := body.texture.resource_path.get_file()
	var px := maxf(float(body.texture.get_width()) / body.hframes * body.scale.x, float(body.texture.get_height()) / body.vframes * body.scale.y)
	var size: Dictionary = Kinds.SIZES[data.size_class]
	if not art.begins_with(path.get_file().get_basename()):
		_add(WARN, "Placeholder art (%s): draw %s%s.png (%s, %d-%d px)" % [art, Kinds.ENEMY_ART.trim_prefix("res://"),
			path.get_file().get_basename(), size.name, size.low, size.high], ^"Body")
	elif px < size.low or px > size.high:
		_add(WARN, "Sprite is %d px, %s enemies are %d-%d px (assets/README.md)" % [px, size.name, size.low, size.high], ^"Body")
	if radius * 2.0 > px:
		_add(WARN, "Hitbox (%d px across) is bigger than the sprite (%d px)" % [radius * 2.0, px], ^"CollisionShape2D")


func _check_behaviour(enemy: Node, data: EnemyData, attack: String) -> void:
	if data.move_speed < 0.0 or data.strafe < 0.0 or data.strafe > 1.0 or data.max_hp <= 0:
		_add(ERROR, "max_hp must be above 0, move_speed 0 or more and strafe 0-1")
	if data.move_speed > 0.0 and (data.keep_distance <= 0.0 or data.acceleration <= 0.0):
		_add(ERROR, "A moving enemy needs keep_distance and acceleration above 0")
	if attack == "":
		return  # its own script: only the shared checks
	var info: Dictionary = Kinds.ATTACKS[attack]
	for node: Array in info.nodes:
		if enemy.get_node_or_null(NodePath(node[0])) == null:
			_add(ERROR, "The %s script needs a %s node" % [attack, node[0]])
	if not info.moves and data.move_speed > 0.0:
		_add(WARN, "%s enemies never move: move_speed is ignored" % attack)
	if info.get("timed", false) and (data.windup_time <= 0.0 or data.cooldown <= 0.0):
		_add(ERROR, "Timed attacks need windup_time and cooldown above 0")
	if attack == "burst" and data.min_attack_distance > data.keep_distance - DISTANCE_BAND:
		_add(ERROR, "min_attack_distance %d is past keep_distance - %d: it would back off forever and never fire" % [data.min_attack_distance, DISTANCE_BAND])
	if attack == "sniper" and data.lock_time >= data.windup_time:
		_add(ERROR, "lock_time must be shorter than windup_time")
	if attack == "mine" and (data.blast_radius <= 0.0 or data.trigger_range <= 0.0):
		_add(ERROR, "A mine needs blast_radius and trigger_range above 0")
	if attack == "charge" and (data.charge_speed <= 0.0 or data.charge_time <= 0.0 or data.recover_time < data.charge_time):
		_add(ERROR, "A charger needs charge_speed and charge_time above 0, and recover_time at least charge_time")
	if attack == "shield" and (data.shield_arc_degrees <= 0.0 or data.shield_turn_speed <= 0.0):
		_add(ERROR, "A shield bearer needs shield_arc_degrees and shield_turn_speed above 0")
	if attack in ["rings", "rows", "shield"] and (data.attack == null or data.attack.repeat_count < 1):
		_add(ERROR, "attack.repeat_count must be 1 or more")
	if attack == "mine" and enemy.get(&"wound_texture") == null:
		_add(WARN, "No wound_texture on the root (shown while it winds up)")


func _check_attack(attack: AttackData, behaviour: String) -> void:
	if attack == null:
		_add(ERROR, "EnemyData has no AttackData (`attack`)")
		return
	if attack.bullet_scene == null:
		_add(ERROR, "AttackData has no bullet_scene")
	if attack.bullet_damage <= 0 or attack.bullet_speed <= 0.0:
		_add(ERROR, "bullet_damage and bullet_speed must be above 0")
	if behaviour != "shooter" and behaviour != "":
		return  # the timed scripts fire on their own clock
	if attack.patterns.is_empty() or attack.fire_interval <= 0.0:
		_add(ERROR, "A shooter needs at least one pattern and fire_interval above 0")
	for pattern: int in attack.patterns:
		if pattern < 0 or pattern >= Kinds.COUNT_FIELD.size():
			_add(ERROR, "Unknown pattern %d" % pattern)
		elif int(attack.get(Kinds.COUNT_FIELD[pattern])) < 1:
			_add(ERROR, "%s is 0: the %s pattern fires nothing" % [Kinds.COUNT_FIELD[pattern], Kinds.PATTERN_NAMES[pattern]])


func _add(level: int, text: String, node: NodePath = NodePath()) -> void:
	_issues.append({level = level, text = text, node = node})


static func count(sections: Array[Dictionary], level: int) -> int:
	var n := 0
	for section in sections:
		for issue: Dictionary in section.issues:
			n += 1 if issue.level == level else 0
	return n


## Plain text report (for the headless command and the skill).
static func to_text(sections: Array[Dictionary]) -> String:
	var out := PackedStringArray()
	for section in sections:
		var worst := 0
		for issue: Dictionary in section.issues:
			worst = maxi(worst, issue.level)
		out.append("[%s] %s" % [LEVEL_TAGS[worst], section.title])
		for issue: Dictionary in section.issues:
			var where := "" if issue.node.is_empty() else "  (%s)" % issue.node
			out.append("    %s: %s%s" % [LEVEL_TAGS[issue.level], issue.text, where])
	out.append("%d errors, %d warnings" % [count(sections, ERROR), count(sections, WARN)])
	return "\n".join(out)
