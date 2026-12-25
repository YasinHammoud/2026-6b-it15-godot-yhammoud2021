@tool
extends RefCounted
## Checks one room scene against the room rules (see .claude/skills/room-maker/SKILL.md):
## base nodes, size, doors, door space, spawn areas, props and a nav bake that proves
## every door, the spawn and the spawn areas are reachable. Works on any room node,
## in or out of the tree, in the editor (non-tool scripts) and headless.
## Use: RoomChecker.new().check(room, kind) -> [{level, text, node}].

const Geo := preload("res://addons/room_tools/room_geometry.gd")
const INFO := 0
const WARN := 1
const ERROR := 2
const MIN_SIZE := Vector2(640, 360)
## Rooms sit 1200 px apart in a row and rows are 800 px apart in stage.tscn.
const MAX_SIZE := Vector2(1152, 784)
const BASE_NODES: Array[String] = ["Floor", "Floor/Shade", "Walls", "Walls/Tiles", "Doors/Top", "Doors/Bottom", "Doors/Left",
	"Doors/Right", "PlayerSpawn", "Obstacles", "Navigation", "Enemies", "SpawnAreas"]

var issues: Array[Dictionary] = []
var _room: Node
var _walls: RoomWalls
var _geo: Geo


## `kind`: fight, special, shop, boss or start (see guess_kind for rooms not in the stage).
func check(room: Node, kind: String) -> Array[Dictionary]:
	_room = room
	for path in BASE_NODES:
		if room.get_node_or_null(path) == null:
			_add(ERROR, "Missing %s: make rooms as New Inherited Scene from room_base.tscn" % path)
	_walls = room.get_node_or_null(^"Walls") as RoomWalls
	if _walls == null:
		return issues
	_geo = Geo.new(room)
	_check_size()
	_check_obstacles()
	_check_points(kind)
	_check_hazards()
	_check_decor()
	match kind:
		"fight":
			_check_fight()
		"boss":
			if room.get_node(^"Enemies").get_child_count() == 0:
				_add(WARN, "Boss room without a boss: its gear stair opens at once (placeholder until the boss is built)")
		_:
			if room.get(&"spawns") != null:
				_add(WARN, "A %s room has spawns set: its doors lock until the enemies die" % kind)
	_check_reach(kind)
	return issues


## Best guess of a room's kind from its content (for rooms not placed in the stage).
static func guess_kind(room: Node) -> String:
	if room.get(&"spawns") != null:
		return "fight"
	var enemies := room.get_node_or_null(^"Enemies")
	if enemies and enemies.get_child_count() > 0:
		return "boss"
	return "special"


func _check_size() -> void:
	var size: Vector2 = _walls.size
	var text := "%dx%d" % [size.x, size.y]
	if size.x < MIN_SIZE.x or size.y < MIN_SIZE.y:
		_add(ERROR, "Size %s is smaller than one screen (640x360)" % text, _walls)
	if fmod(size.x, 16.0) != 0.0 or fmod(size.y, 16.0) != 0.0:
		_add(WARN, "Size %s is not a multiple of 16 px (tiles won't line up)" % text, _walls)
	if size.x > MAX_SIZE.x or size.y > MAX_SIZE.y:
		_add(WARN, "Size %s is over %dx%d: it overlaps its neighbours in stage.tscn"
			% [text, MAX_SIZE.x, MAX_SIZE.y], _walls)
	if _walls.doors == 0:
		_add(ERROR, "No door spots: tick at least one of `doors` on Walls", _walls)


func _check_obstacles() -> void:
	var inner := _walls.inner_rect()
	for o: Dictionary in _geo.obstacles:
		var rect: Rect2 = o.rect
		if not inner.encloses(rect):
			_add(WARN, "%s overlaps the outer wall" % o.node.name, o.node)
		for side in _geo.door_sides():
			if rect.intersects(_geo.door_clearance(side)):
				_add(ERROR, "%s blocks the %s door (keep 64x64 px in front of it free)"
					% [o.node.name, RoomWalls.DOOR_NAMES[side]], o.node)


## PlayerSpawn, props and placed enemies must be on the floor and out of the doorways.
func _check_points(kind: String) -> void:
	var inner := _walls.inner_rect()
	var spawn := _room.get_node_or_null(^"PlayerSpawn") as Node2D
	var nodes: Array[Node] = []
	if spawn:
		nodes.append(spawn)
	for group in [^"Props", ^"Enemies"]:
		var parent := _room.get_node_or_null(group)
		if parent:
			nodes.append_array(parent.get_children())
	for node in nodes:
		if not node is Node2D:
			continue
		var p: Vector2 = _geo.local_xform(node).origin
		if not inner.has_point(p):
			_add(ERROR, "%s is outside the walls" % node.name, node)
		elif _geo.in_obstacle(p, 0.0) and not _floats(node, p):
			_add(ERROR, "%s is inside cover" % node.name, node)
		elif node != spawn or kind == "start":
			for side in _geo.door_sides():
				if _geo.door_clearance(side).has_point(p):
					_add(WARN if node == spawn else ERROR, "%s stands in front of the %s door"
						% [node.name, RoomWalls.DOOR_NAMES[side]], node)


## True for a boss on the water (the Musical Boat): only WaterChannels are under it and its
## collision mask leaves out the water layer (6, value 32).
func _floats(node: Node, p: Vector2) -> bool:
	if not node is CollisionObject2D or (node as CollisionObject2D).collision_mask & 32 != 0:
		return false
	return _geo.obstacles.all(func(o: Dictionary) -> bool:
		return o.node is WaterChannel or not (o.rect as Rect2).has_point(p))


## Hazards under `Hazards` must keep their danger area off the doors, PlayerSpawn and
## the spawn areas (enemies would appear inside them).
func _check_hazards() -> void:
	var parent := _room.get_node_or_null(^"Hazards")
	if parent == null:
		return
	var spawn := _room.get_node_or_null(^"PlayerSpawn") as Node2D
	var first: Node = null  # pendulums must swing in step: same every_n_beats and beat_offset
	for node in parent.get_children():
		if node.get(&"swing_degrees") == null:
			continue
		if first == null:
			first = node
		elif node.every_n_beats != first.every_n_beats or node.beat_offset % node.every_n_beats != first.beat_offset % first.every_n_beats:
			_add(WARN, "%s swings out of step with %s: give pendulums the same every_n_beats and beat_offset (use `opposite` to mirror)"
				% [node.name, first.name], node)
	for node in parent.get_children():
		if not node.has_method(&"danger_offset"):
			continue
		var center: Vector2 = _geo.local_xform(node) * (node.danger_offset() as Vector2)
		var radius: float = node.get(&"danger_radius")
		for side in _geo.door_sides():
			if _circle_hits(center, radius, _geo.door_clearance(side)):
				_add(ERROR, "%s hurts in front of the %s door" % [node.name, RoomWalls.DOOR_NAMES[side]], node)
		if spawn and _geo.local_xform(spawn).origin.distance_to(center) < radius + 16.0:
			_add(WARN, "%s hurts at PlayerSpawn" % node.name, node)
		for a: Dictionary in _geo.spawn_areas:
			if _circle_hits(center, radius, a.rect):
				_add(ERROR, "%s overlaps %s: enemies can spawn inside it" % [node.name, a.node.name], node)


## Looks-only sprites under `Decor` (see assets/README.md): no collision, under everything that
## moves, inside the room, and off every door spot (a closed one can show the secret crack).
func _check_decor() -> void:
	var parent := _room.get_node_or_null(^"Decor")
	if parent == null:
		return
	for body in parent.find_children("*", "CollisionObject2D", true, false):
		_add(ERROR, "%s under Decor has collision: decorations are looks only" % body.name, body)
	for node in parent.find_children("*", "Sprite2D", true, false):
		var sprite := node as Sprite2D
		var rect: Rect2 = _geo.local_xform(sprite) * sprite.get_rect()
		if sprite.z_index >= 0:
			_add(ERROR, "%s is drawn over the fight (z_index -8 for floor pieces, -4 for wall pieces)" % sprite.name, sprite)
		if not Rect2(Vector2.ZERO, _walls.size).encloses(rect):
			_add(ERROR, "%s sticks out of the room" % sprite.name, sprite)
		for side in _geo.door_sides():
			if rect.intersects(_door_gap(side)):
				_add(ERROR, "%s covers the %s door spot" % [sprite.name, RoomWalls.DOOR_NAMES[side]], sprite)


## The gap a door spot leaves in its wall.
func _door_gap(side: int) -> Rect2:
	var at := _walls.door_point(side)
	var half := RoomWalls.DOOR_WIDTH / 2.0
	match side:
		RoomWalls.WallSide.TOP:
			return Rect2(at.x - half, 0, half * 2.0, RoomWalls.TOP_THICKNESS)
		RoomWalls.WallSide.BOTTOM:
			return Rect2(at.x - half, _walls.size.y - RoomWalls.THICKNESS, half * 2.0, RoomWalls.THICKNESS)
		RoomWalls.WallSide.LEFT:
			return Rect2(0, at.y - half, RoomWalls.THICKNESS, half * 2.0)
	return Rect2(_walls.size.x - RoomWalls.THICKNESS, at.y - half, RoomWalls.THICKNESS, half * 2.0)


static func _circle_hits(center: Vector2, radius: float, rect: Rect2) -> bool:
	var closest := center.clamp(rect.position, rect.end)
	return closest.distance_to(center) < radius


func _check_fight() -> void:
	var spawns: Resource = _room.get(&"spawns")
	if spawns == null:
		_add(ERROR, "Fight room without `spawns`: set a RoomSpawns .tres from data/rooms/")
	else:
		var rules: Array = spawns.get(&"rules")
		if rules.is_empty():
			_add(ERROR, "%s has no SpawnRules" % spawns.resource_path.get_file())
		for rule: Resource in rules:
			if rule == null or rule.get(&"enemy_scene") == null:
				_add(ERROR, "%s has a SpawnRule without an enemy scene" % spawns.resource_path.get_file())
		if int(spawns.get(&"min_enemies")) > int(spawns.get(&"max_enemies")):
			_add(ERROR, "%s: min_enemies is above max_enemies" % spawns.resource_path.get_file())
		if rules.all(func(r: Resource) -> bool: return r != null) and not _can_fill(rules, int(spawns.get(&"max_enemies"))):
			_add(WARN, "%s: its rules can never fill the largest wave (max_enemies %d)" % [spawns.resource_path.get_file(), spawns.get(&"max_enemies")])
	var inner := _walls.inner_rect()
	if _geo.spawn_areas.is_empty():
		_add(ERROR, "No SpawnArea under SpawnAreas: nothing can spawn")
	for a: Dictionary in _geo.spawn_areas:
		if a.rect == Rect2():
			_add(ERROR, "%s needs a CollisionShape2D with a RectangleShape2D" % a.node.name, a.node)
		elif not inner.encloses(a.rect):
			_add(ERROR, "%s sticks out of the walls" % a.node.name, a.node)
	if spawns == null:
		return
	var keep_away: float = spawns.get(&"min_player_distance")
	if _geo.spawn_samples().is_empty():
		return
	for side in _geo.door_sides():
		var entry := _geo.entry_point(side)
		if _geo.spawn_samples().all(func(p: Vector2) -> bool: return p.distance_to(entry) < keep_away):
			_add(WARN, "Coming in by the %s door, every spawn spot is within %d px: nothing spawns"
				% [RoomWalls.DOOR_NAMES[side], keep_away])


## True when `rules` (from number `from` on) can fill `places` of a wave exactly, with their
## caps, group sizes and `not_with` lists: the same rule as RoomSpawns._can_fill().
static func _can_fill(rules: Array, places: int, used: Array = [], from: int = 0) -> bool:
	if places <= 0:
		return true
	if from >= rules.size():
		return false
	var rule: Resource = rules[from]
	var size: int = maxi(rule.get(&"group_size"), 1)
	var cost: int = maxi(rule.get(&"places"), 1)
	var most: int = places / cost
	if int(rule.get(&"max_per_wave")) > 0:
		most = mini(most, int(rule.get(&"max_per_wave")) / size)
	for other: Resource in used:
		if other.get(&"not_with").has(rule.get(&"enemy_scene")) or rule.get(&"not_with").has(other.get(&"enemy_scene")):
			most = 0
	for n in range(most, -1, -1):
		if _can_fill(rules, places - n * cost, used + [rule] if n > 0 else used, from + 1):
			return true
	return false


## Every door, the spawn and the spawn areas must be joined on the baked nav floor.
func _check_reach(kind: String) -> void:
	_geo.bake(float(_nav_radius()))
	var main: int = -1
	var main_name: String = ""
	for side in _geo.door_sides():
		var door_name: String = RoomWalls.DOOR_NAMES[side]
		var comp := _geo.component_at(_geo.entry_point(side))
		if comp < 0:
			_add(ERROR, "No walkable floor just inside the %s door" % door_name)
		elif main < 0:
			main = comp
			main_name = door_name
		elif comp != main:
			_add(ERROR, "The %s door can't be reached from the %s door (cover walls it off)" % [door_name, main_name])
	if main < 0:
		return
	var spawn := _room.get_node(^"PlayerSpawn") as Node2D
	if kind == "start" and _geo.component_at(_geo.local_xform(spawn).origin) != main:
		_add(ERROR, "PlayerSpawn can't reach the doors", spawn)
	if kind != "fight":
		return
	for a: Dictionary in _geo.spawn_areas:
		var points: Array[Vector2] = _geo.samples_in(a.rect)
		var bad := points.filter(func(p: Vector2) -> bool: return _geo.component_at(p) != main).size()
		if points.size() > 0 and bad == points.size():
			_add(ERROR, "%s is walled off: enemies there can never reach you" % a.node.name, a.node)
		elif bad > 0:
			_add(WARN, "%d of %d spawn spots in %s are walled off" % [bad, points.size(), a.node.name], a.node)


func _nav_radius() -> float:
	var nav := _room.get_node_or_null(^"Navigation")
	var radius: Variant = nav.get(&"agent_radius") if nav else null
	return radius if radius != null else 10.0


func _add(level: int, text: String, node: Node = null) -> void:
	var path: NodePath = _room.get_path_to(node) if node else NodePath()
	issues.append({level = level, text = text, node = path})
