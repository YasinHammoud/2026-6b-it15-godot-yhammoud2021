class_name Room
extends Node2D
## One room of a stage. Under `Enemies` you can place enemies directly (always
## there) or EnemySlot nodes (random per run, see prepare()). The exit door
## stays locked until every enemy has died; rooms with no enemies open at once.

## Emitted once when the last enemy dies (not for empty rooms).
signal cleared
## Emitted when the player walks through the open exit door.
signal exited
## Emitted for every enemy (or boss) that dies here.
signal enemy_killed(enemy: Node)

## How many EnemySlots get an enemy each run (capped by the number of slots).
@export var min_enemies: int = 1
@export var max_enemies: int = 3

var enemies_left: int = 0
var _enemies_list: Array[Node] = []
var _prepared: bool = false
var _started: bool = false

@onready var spawn: Marker2D = $PlayerSpawn
@onready var _enemies: Node2D = $Enemies
@onready var _door: Door = $Door


func _ready() -> void:
	add_to_group(&"rooms")
	_door.entered.connect(exited.emit)


## Rolls this run's enemies: fills a random number of slots, each with one of
## its alternatives, and empties the other slots.
func prepare(rng: RandomNumberGenerator) -> void:
	_prepared = true
	var slots: Array = _enemies.get_children().filter(func(c: Node) -> bool: return c is EnemySlot)
	RngUtil.shuffle(slots, rng)
	var count: int = clampi(rng.randi_range(min_enemies, max_enemies), 0, slots.size())
	for i in slots.size():
		if i < count:
			slots[i].keep_one(rng)
		else:
			slots[i].empty()


## Only the current room runs; the others are paused (but still visible in the editor).
func set_active(active: bool) -> void:
	process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
	if active and not _started:
		_start()


## Centre of the room in world space (rooms are 640x360, origin top-left).
func get_center() -> Vector2:
	return global_position + Vector2(320, 180)


## Enemies (and bosses) fighting in this room this run.
func get_enemies() -> Array[Node]:
	var alive: Array[Node] = []
	for enemy in _enemies_list:
		if is_instance_valid(enemy):
			alive.append(enemy)
	return alive


func _start() -> void:
	_started = true
	if not _prepared:
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		prepare(rng)
	for child in _enemies.get_children():
		var group: Array = child.get_children() if child is EnemySlot else [child]
		for enemy in group:
			if enemy.has_signal("died"):
				_enemies_list.append(enemy)
				enemy.died.connect(_on_enemy_died)
	enemies_left = _enemies_list.size()
	if enemies_left == 0:
		_door.open()


func _on_enemy_died(enemy: Node) -> void:
	enemy_killed.emit(enemy)
	enemies_left -= 1
	if enemies_left == 0:
		_door.open()
		cleared.emit()
