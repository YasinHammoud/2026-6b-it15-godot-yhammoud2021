@tool
extends RefCounted
## Room-local geometry for the room checker: cover rects, spawn area rects, door
## spots and a baked nav floor split into connected parts. Reads the nodes directly
## (no tree needed), the same way Room and RoomNavigation see them at runtime.

const SPAWN_AREA := preload("res://scripts/rooms/spawn_area.gd")
## Same as Room.entry_point(): the player appears this far inside a door.
const ENTRY_DEPTH := 28.0
## Space in front of a door that must stay free of cover and props.
const CLEAR_WIDTH := 64.0
const CLEAR_DEPTH := 64.0
## Same as Room.OBSTACLE_MARGIN: spawn spots this close to cover are skipped.
const OBSTACLE_MARGIN := 14.0
const SAMPLE_STEP := 24.0
## A point this close to the nav floor counts as on it (the floor keeps agent_radius off walls).
const SNAP := 12.0

## [{rect: Rect2, node: Node}] for every collision shape under Obstacles.
var obstacles: Array[Dictionary] = []
## [{rect: Rect2, node: Node}] for every SpawnArea (empty rect if its shape is wrong).
var spawn_areas: Array[Dictionary] = []
var _room: Node
var _walls: RoomWalls
var _polys: Array[PackedVector2Array] = []
var _parent: PackedInt32Array


func _init(room: Node) -> void:
	_room = room
	_walls = room.get_node(^"Walls") as RoomWalls
	var obstacle_root := room.get_node_or_null(^"Obstacles")
	if obstacle_root:
		for shape: CollisionShape2D in obstacle_root.find_children("*", "CollisionShape2D", true, false):
			var rect := _shape_rect(shape)
			if rect != Rect2():
				obstacles.append({rect = rect, node = _top_child(shape, obstacle_root)})
	var area_root := room.get_node_or_null(^"SpawnAreas")
	if area_root:
		for area in area_root.get_children():
			if area.get_script() == SPAWN_AREA:
				var shape := area.get_node_or_null(^"CollisionShape2D") as CollisionShape2D
				spawn_areas.append({rect = _shape_rect(shape) if shape else Rect2(), node = area})


## Transform of `node` relative to the room (works outside the tree).
func local_xform(node: Node) -> Transform2D:
	var xf := Transform2D.IDENTITY
	var n := node
	while n and n != _room:
		if n is Node2D:
			xf = (n as Node2D).transform * xf
		n = n.get_parent()
	return xf


func door_sides() -> Array[int]:
	var sides: Array[int] = []
	for side in 4:
		if _walls.doors & RoomWalls.bit(side):
			sides.append(side)
	return sides


## Where the player appears when coming in through `side`.
func entry_point(side: int) -> Vector2:
	return _walls.door_point(side) - Vector2(RoomWalls.STEP[side]) * ENTRY_DEPTH


## The free space just inside the door on `side`.
func door_clearance(side: int) -> Rect2:
	var inward := -Vector2(RoomWalls.STEP[side])
	var across := Vector2(inward.y, inward.x) * CLEAR_WIDTH / 2.0
	var face := _walls.door_point(side) + inward * RoomWalls.THICKNESS / 2.0
	return Rect2(face - across, Vector2.ZERO).expand(face + across + inward * CLEAR_DEPTH)


func in_obstacle(p: Vector2, margin: float) -> bool:
	for o: Dictionary in obstacles:
		if (o.rect as Rect2).grow(margin).has_point(p):
			return true
	return false


## Grid points inside `rect` where Room would allow a spawn (not next to cover).
func samples_in(rect: Rect2) -> Array[Vector2]:
	var points: Array[Vector2] = []
	var y := rect.position.y + SAMPLE_STEP / 2.0
	while y < rect.end.y:
		var x := rect.position.x + SAMPLE_STEP / 2.0
		while x < rect.end.x:
			if not in_obstacle(Vector2(x, y), OBSTACLE_MARGIN):
				points.append(Vector2(x, y))
			x += SAMPLE_STEP
		y += SAMPLE_STEP
	return points


func spawn_samples() -> Array[Vector2]:
	var points: Array[Vector2] = []
	for a: Dictionary in spawn_areas:
		points.append_array(samples_in(a.rect))
	return points


## Bakes the nav floor like RoomNavigation and joins polygons that share an edge.
func bake(agent_radius: float) -> void:
	var poly := NavigationPolygon.new()
	poly.agent_radius = agent_radius
	poly.add_outline(_corners(_walls.inner_rect()))
	var source := NavigationMeshSourceGeometryData2D.new()
	for o: Dictionary in obstacles:
		source.add_obstruction_outline(_corners(o.rect))
	NavigationServer2D.bake_from_source_geometry_data(poly, source)
	var verts := poly.get_vertices()
	_polys.clear()
	_parent.resize(poly.get_polygon_count())
	var edges: Dictionary = {}
	for i in poly.get_polygon_count():
		_parent[i] = i
		var pts := PackedVector2Array()
		for index in poly.get_polygon(i):
			pts.append(verts[index])
		_polys.append(pts)
		for j in pts.size():
			var a := Vector2i(pts[j].round())
			var b := Vector2i(pts[(j + 1) % pts.size()].round())
			var key := "%s|%s" % [mini(a.x * 100000 + a.y, b.x * 100000 + b.y), maxi(a.x * 100000 + a.y, b.x * 100000 + b.y)]
			if edges.has(key):
				_union(edges[key], i)
			else:
				edges[key] = i


## Connected part of the nav floor at `p` (-1 if `p` is not on the floor).
func component_at(p: Vector2) -> int:
	var best: int = -1
	var best_dist: float = SNAP
	for i in _polys.size():
		if Geometry2D.is_point_in_polygon(p, _polys[i]):
			return _find(i)
		for j in _polys[i].size():
			var q := Geometry2D.get_closest_point_to_segment(p, _polys[i][j], _polys[i][(j + 1) % _polys[i].size()])
			if p.distance_to(q) < best_dist:
				best_dist = p.distance_to(q)
				best = i
	return _find(best) if best >= 0 else -1


func _shape_rect(shape: CollisionShape2D) -> Rect2:
	var xf := local_xform(shape)
	if shape.shape is RectangleShape2D:
		var size: Vector2 = (shape.shape as RectangleShape2D).size
		return xf * Rect2(-size / 2.0, size)
	if shape.shape is CircleShape2D:
		var r: float = (shape.shape as CircleShape2D).radius
		return xf * Rect2(-Vector2(r, r), Vector2(r, r) * 2.0)
	return Rect2()


## The direct child of `root` that holds `node` (a placed pillar, not its shape).
func _top_child(node: Node, root: Node) -> Node:
	while node.get_parent() != root:
		node = node.get_parent()
	return node


func _corners(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


func _find(i: int) -> int:
	while _parent[i] != i:
		_parent[i] = _parent[_parent[i]]
		i = _parent[i]
	return i


func _union(a: int, b: int) -> void:
	_parent[_find(a)] = _find(b)
