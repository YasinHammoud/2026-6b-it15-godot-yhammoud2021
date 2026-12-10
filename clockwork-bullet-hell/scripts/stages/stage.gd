class_name Stage
extends Node2D
## A stage is one scene with every room placed in it (see stage.tscn), so all
## rooms are visible in the editor. Each run plays: Rooms/StartRoom, then
## `rooms_per_run` rooms picked at random from Rooms/Pool, then one boss room
## picked at random from Rooms/BossRooms. Only the current room runs; the exit
## door fades to the next room, where the camera follows the player.

@export var display_name: String = "Stage 1"
@export var rooms_per_run: int = 3
## 0 = a new random order every run; any other number replays the same run.
@export var run_seed: int = 0
## Ticks given back each time a room is cleared (see GDD).
@export var clear_refill_ticks: int = 1
@export var fade_time: float = 0.25
## Pickups that enemies may drop (each enemy's `drop_chance` is in its EnemyData).
@export var drop_table: DropTable
## Chance (0-1) that clearing a room drops one more pickup in its centre.
@export var clear_drop_chance: float = 0.5

var _drop_rng := RandomNumberGenerator.new()

var room: Room
var room_index: int = -1
var _rooms: Array[Room] = []
var _busy: bool = false
## Seconds since the current room was entered (for the fast-clear challenge).
var _room_time: float = 0.0

@onready var _player: Player = $Player
@onready var _camera: FollowCamera = $Camera2D
@onready var _hud: Hud = $Hud
@onready var _fade: ColorRect = $Fade/ColorRect


func _ready() -> void:
	_drop_rng.randomize()
	TimeWarp.reset()  # a restart never inherits a running slow-time
	var rng := make_rng()
	_rooms = build_run(rng)
	for r in _rooms:
		r.prepare(rng)  # each room gets its own seed for its spawns
		r.cleared.connect(_on_room_cleared)
		r.exited.connect(_on_room_exited)
		r.enemy_killed.connect(_on_enemy_killed)
		r.wave_started.connect(func(n: int, total: int) -> void: _hud.flash_message("WAVE %d / %d" % [n, total], 1.0))
	GameState.rooms_total = _rooms.size() - 1  # the start room has no fight
	_hud.bind(_player)
	# Watch challenges (see the Unlocks autoload).
	_player.hit.connect(Unlocks.note_hit)
	_player.watch_slot.used.connect(func(_w: WatchData) -> void: Unlocks.note_ability())
	_enter_room(0)


func _process(delta: float) -> void:
	_room_time += delta


## One RNG for the whole run, so `run_seed` replays rooms and enemies exactly.
func make_rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	if run_seed != 0:
		rng.seed = run_seed
	else:
		rng.randomize()
	return rng


## Picks this run's room order: start room, shuffled pool rooms, one boss room.
func build_run(rng: RandomNumberGenerator) -> Array[Room]:
	var pool := _rooms_under($Rooms/Pool)
	RngUtil.shuffle(pool, rng)
	var bosses := _rooms_under($Rooms/BossRooms)
	var run: Array[Room] = [$Rooms/StartRoom as Room]
	run.append_array(pool.slice(0, mini(rooms_per_run, pool.size())))
	run.append(bosses[rng.randi_range(0, bosses.size() - 1)])
	return run


func _rooms_under(parent: Node) -> Array[Room]:
	var found: Array[Room] = []
	for child in parent.get_children():
		if child is Room:
			found.append(child)
	return found


func _enter_room(index: int) -> void:
	_clear_bullets(true)
	room_index = index
	room = _rooms[index]
	for r: Room in get_tree().get_nodes_in_group(&"rooms"):
		r.set_active(r == room)
	_player.global_position = room.spawn.global_position
	_camera.set_room(room.get_rect())
	_room_time = 0.0
	_hud.set_room_label("%s  -  room %d / %d" % [display_name, index + 1, _rooms.size()])
	for enemy in room.get_enemies():
		if enemy is Boss:
			_hud.show_boss(enemy)
			_hud.flash_message((enemy as Boss).data.display_name.to_upper(), 2.0)
			Unlocks.note_boss_started()


func _on_room_exited() -> void:
	if _busy:
		return
	if room_index + 1 >= _rooms.size():
		return  # the boss room: GameState.win() already ended the run
	_busy = true
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, fade_time)
	tween.tween_callback(_enter_room.bind(room_index + 1))
	tween.tween_property(_fade, "color:a", 0.0, fade_time)
	tween.tween_callback(func() -> void: _busy = false)


func _on_room_cleared() -> void:
	_clear_bullets()
	_player.health.heal(clear_refill_ticks)
	GameState.rooms_cleared += 1
	if room_index + 2 == _rooms.size():
		_hud.flash_message("STAGE CLEAR  +%d tick\nThe boss waits beyond the door" % clear_refill_ticks, 2.5)
	else:
		_hud.flash_message("ROOM CLEARED  +%d tick" % clear_refill_ticks)
	if _drop_rng.randf() < clear_drop_chance:
		_drop_pickup(room.get_center())
	if room.get_parent() == $Rooms/Pool:
		Unlocks.note_room_cleared(_room_time)


## Score for every kill; beating a boss wins the run.
func _on_enemy_killed(enemy: Node) -> void:
	if enemy is Boss:
		GameState.add_score((enemy as Boss).data.score)
		Unlocks.note_boss_killed()
		GameState.win()
	elif enemy is Enemy:
		var data: EnemyData = (enemy as Enemy).data
		GameState.add_score(data.score)
		if _drop_rng.randf() < data.drop_chance:
			_drop_pickup((enemy as Enemy).global_position)


## Spawns a random pickup from `drop_table` in the current room.
func _drop_pickup(at: Vector2) -> void:
	if drop_table == null:
		return
	var scene: PackedScene = drop_table.pick(_drop_rng)
	if scene == null:
		return
	var pickup: Node2D = scene.instantiate()
	pickup.position = at - room.global_position
	room.add_child.call_deferred(pickup)


func _clear_bullets(and_pickups: bool = false) -> void:
	var groups: Array[StringName] = [&"enemy_bullets", &"player_bullets"]
	if and_pickups:
		groups.append(&"pickups")
	for group: StringName in groups:
		for bullet in get_tree().get_nodes_in_group(group):
			bullet.queue_free()
