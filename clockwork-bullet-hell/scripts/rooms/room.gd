class_name Room
extends Node2D
## One room of a stage. Enemies come from two places:
## - placed directly under `Enemies` (always there, e.g. the boss), and
## - `spawns` (a RoomSpawns .tres): random count, type and position inside the
##   placed `SpawnAreas`, in one or more waves, rolled from the run's seed.
## The exit door stays locked until every wave has died.

## Emitted once when the last enemy of the last wave dies (not for empty rooms).
signal cleared
## Emitted when the player walks through an open door (`side` is a RoomWalls.WallSide).
signal exited(side: int)
## Emitted for every enemy (or boss) that dies here.
signal enemy_killed(enemy: Node)
## Emitted when an enemy or boss starts fighting here (placed or spawned).
signal enemy_appeared(enemy: Node)
## Emitted when a wave appears (only for rooms with more than one wave).
signal wave_started(number: int, total: int)

## Keeps spawned enemies this far from pillars and cover walls.
const OBSTACLE_MARGIN: float = 14.0
## Keeps spawned enemies this far from each other.
const ENEMY_SPACING: float = 28.0
## Enemies of one group appear this close to each other if there is a free spot.
const GROUP_RADIUS: float = 90.0

@export var spawns: RoomSpawns
## Shown as a message when the room is entered (e.g. "WATCHMAKER'S SHOP"). Empty = none.
@export var title: String = ""
## Icon on the minimap (shop, treasure, boss...). Empty = a plain room.
@export var map_icon: Texture2D
## Kind of surprise room (Rooms/Surprise), e.g. `rest`: a run never has the same one twice. Empty = none.
@export var surprise_id: StringName = &""

## The stage's enemy mix (set by the Stage; null = every SpawnRule as written).
var enemy_pool: StageEnemies
## Where the player comes in this time (keeps spawned enemies away from it).
var entry: Vector2
## True once every wave has died (or at once for rooms without enemies).
var is_cleared: bool = false
var enemies_left: int = 0
var wave: int = 0
var _enemies_list: Array[Node] = []
var _rng: RandomNumberGenerator
var _started: bool = false
## The waves still to come, rolled in one go when the room starts (see planned()).
var _plan: Array = []
## One enemy of this scene appears overwound, in this wave (0 = none).
var _overwound: PackedScene
var _overwound_wave: int = 0

@onready var spawn: Marker2D = $PlayerSpawn
@onready var _enemies: Node2D = $Enemies
@onready var _obstacles: Node2D = $Obstacles
@onready var _spawn_areas: Node2D = $SpawnAreas
@onready var _walls: RoomWalls = $Walls
@onready var _nav: RoomNavigation = $Navigation
## Shows and ticks when this room hides a secret one (set up by the Stage).
@onready var crack: SecretCrack = $Crack


func _ready() -> void:
	add_to_group(&"rooms")
	entry = spawn.global_position
	for side in 4:
		_door_node(side).entered.connect(exited.emit.bind(side))


## True if this room has a door spot on `side` (a RoomWalls.WallSide).
func has_door_spot(side: int) -> bool:
	return _walls.doors & RoomWalls.bit(side) != 0


## Keeps only the doors on `sides` (a bit per side) and walls up the other spots.
func use_doors(sides: int) -> void:
	_walls.open_sides = sides


## A closed door spot becomes an open door (the secret room behind it was found).
func add_door(side: int) -> void:
	_walls.open_sides |= RoomWalls.bit(side)
	_door_node(side).open(true)


## Just inside the door on `side`, where the player appears when coming through it.
func entry_point(side: int) -> Vector2:
	var door := _door_node(side)
	return door.global_position + Vector2.DOWN.rotated(door.rotation) * 28.0


func _door_node(side: int) -> Door:
	return get_node(NodePath("Doors/" + RoomWalls.DOOR_NAMES[side])) as Door


## Gives the room its own RNG from the run's, so a run_seed replays it.
func prepare(rng: RandomNumberGenerator) -> void:
	_rng = RandomNumberGenerator.new()
	_rng.seed = rng.randi()


## Only the current room runs; the others are paused (but still visible in the editor).
func set_active(active: bool) -> void:
	process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
	if active:
		TowerClock.restart()  # hazards start on a fresh beat with a calm lead-in
	if active and not _started:
		_start()


## False until the player came in for the first time.
func has_started() -> bool:
	return _started


## Where a miniboss may stand, or null: only rooms with enough open floor have this marker.
func mini_boss_spot() -> Marker2D:
	return get_node_or_null(^"MiniBossSpot") as Marker2D


## A miniboss takes the place of all enemies here. Only before the room starts.
func take_over(scene: PackedScene) -> void:
	spawns = null
	var mini_boss := scene.instantiate() as Node2D
	mini_boss.position = mini_boss_spot().global_position - _enemies.global_position
	_enemies.add_child(mini_boss)


## The enemy scenes of every wave to come, one per pick.
func planned() -> Array[PackedScene]:
	var scenes: Array[PackedScene] = []
	if spawns == null:
		return scenes
	if _plan.is_empty():
		_plan_waves()
	for picks: Array[SpawnRule] in _plan:
		for rule in picks:
			scenes.append(rule.enemy_scene)
	return scenes


## One of the planned enemies of this scene will be overwound.
func overwind(scene: PackedScene) -> void:
	var fitting: Array[int] = []
	for i in _plan.size():
		if _plan[i].any(func(rule: SpawnRule) -> bool: return rule.enemy_scene == scene):
			fitting.append(i + 1)
	if not fitting.is_empty():
		_overwound = scene
		_overwound_wave = fitting[_rng.randi() % fitting.size()]


func _plan_waves() -> void:
	for i in spawns.waves:
		_plan.append(spawns.roll_wave(_rng, enemy_pool))


## Centre of the room in world space (origin top-left, size set on `Walls`).
func get_center() -> Vector2:
	return get_rect().get_center()


## The room's area in world space, walls included (the camera stays inside it).
func get_rect() -> Rect2:
	return Rect2(global_position, _walls.size)


## The floor inside the walls in world space (flying enemies stay in it).
func floor_rect() -> Rect2:
	var inner: Rect2 = _walls.inner_rect()
	return Rect2(global_position + inner.position, inner.size)


## The room `node` is in.
static func around(node: Node) -> Room:
	while node and not node is Room:
		node = node.get_parent()
	return node as Room


## Enemies (and bosses) fighting in this room right now.
func get_enemies() -> Array[Node]:
	var alive: Array[Node] = []
	for enemy in _enemies_list:
		if is_instance_valid(enemy):
			alive.append(enemy)
	return alive


func total_waves() -> int:
	return spawns.waves if spawns else 0


func _start() -> void:
	_started = true
	if _rng == null:
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		prepare(rng)
	_nav.bake_room(_walls.inner_rect(), _obstacles)
	for child in _enemies.get_children():
		_track(child)
	_next_wave()


## Spawns the next wave, or opens the door when there is none left.
func _next_wave() -> void:
	if spawns and wave < spawns.waves:
		wave += 1
		_spawn_wave()
		if spawns.waves > 1:
			wave_started.emit(wave, spawns.waves)
	if enemies_left > 0:
		return
	if spawns and wave < spawns.waves:
		_next_wave()  # nothing fitted this wave; go on
		return
	_finish()


## No wave is left (or there never was one). A BellRoom gives its prize here instead.
func _finish() -> void:
	is_cleared = true
	_open_doors(not _enemies_list.is_empty())
	if not _enemies_list.is_empty():
		cleared.emit()


func _open_doors(animate: bool) -> void:
	for side in 4:
		if _walls.has_door(side):
			_door_node(side).open(animate)


func _spawn_wave() -> void:
	var taken: Array[Vector2] = []
	if _plan.is_empty():
		_plan_waves()
	for rule: SpawnRule in _plan.pop_front():
		var first: Variant = null  # the others of a group appear close to it
		for i in rule.group_size:
			var at: Variant = _find_spot(taken, first)
			if at == null:
				continue  # no free spot; skip rather than spawn inside cover
			if first == null:
				first = at
			taken.append(at)
			var enemy: Node2D = rule.enemy_scene.instantiate()
			if wave == _overwound_wave and rule.enemy_scene == _overwound:
				_overwound_wave = 0  # only one
				(enemy as Enemy).overwound = true
			enemy.position = (at as Vector2) - _enemies.global_position
			_enemies.add_child(enemy)
			_track(enemy)


## A random free point in the spawn areas (bigger areas more often), or null.
## With `near`, half of the tries only take a point within GROUP_RADIUS of it.
func _find_spot(taken: Array[Vector2], near: Variant = null) -> Variant:
	var areas: Array[SpawnArea] = []
	var total: float = 0.0
	for child in _spawn_areas.get_children():
		if child is SpawnArea:
			areas.append(child)
			total += child.area()
	if areas.is_empty():
		return null
	for attempt in (80 if near != null else 40):
		var roll: float = _rng.randf() * total
		var area: SpawnArea = areas.back()
		for a in areas:
			roll -= a.area()
			if roll <= 0.0:
				area = a
				break
		var point: Vector2 = area.random_point(_rng)
		if near != null and attempt < 40 and point.distance_to(near) > GROUP_RADIUS:
			continue
		if _is_free(point, taken):
			return point
	return null


func _is_free(point: Vector2, taken: Array[Vector2]) -> bool:
	if point.distance_to(entry) < spawns.min_player_distance:
		return false
	for other in taken:
		if point.distance_to(other) < ENEMY_SPACING:
			return false
	for node in _obstacles.find_children("*", "CollisionShape2D", true, false):
		var shape := node as CollisionShape2D
		var rect_shape := shape.shape as RectangleShape2D
		if rect_shape == null:
			continue
		var size: Vector2 = rect_shape.size
		if Rect2(shape.global_position - size / 2.0, size).grow(OBSTACLE_MARGIN).has_point(point):
			return false
	return true


func _track(enemy: Node) -> void:
	if not enemy.has_signal("died"):
		return
	_enemies_list.append(enemy)
	enemies_left += 1
	enemy.died.connect(_on_enemy_died)
	enemy_appeared.emit(enemy)


func _on_enemy_died(enemy: Node) -> void:
	enemy_killed.emit(enemy)
	enemies_left -= 1
	if enemies_left > 0:
		return
	if spawns and wave < spawns.waves:
		# Short breather; the timer stops while paused and is dropped if the room is freed.
		get_tree().create_timer(spawns.wave_delay, false).timeout.connect(_next_wave)
	else:
		_next_wave()

## A spot for a dropped item near `at`: inside the floor (not in a wall) and
## off pillars and other cover, searching outward in rings if `at` is blocked.
func free_drop_point(at: Vector2) -> Vector2:
	var inner: Rect2 = _walls.inner_rect()
	var floor_rect := Rect2(global_position + inner.position, inner.size).grow(-10.0)
	var start := at.clamp(floor_rect.position, floor_rect.end)
	for ring_i in 12:
		var steps := 1 if ring_i == 0 else 8 * ring_i
		for k in steps:
			var p := start + Vector2.from_angle(TAU * k / steps) * 12.0 * ring_i
			if floor_rect.has_point(p) and not _in_obstacle(p, 8.0):
				return p
	return start


func _in_obstacle(point: Vector2, margin: float) -> bool:
	for node in _obstacles.find_children("*", "CollisionShape2D", true, false):
		var shape := node as CollisionShape2D
		var rect_shape := shape.shape as RectangleShape2D
		if rect_shape == null:
			continue
		var size: Vector2 = rect_shape.size
		if Rect2(shape.global_position - size / 2.0, size).grow(margin).has_point(point):
			return true
	return false

