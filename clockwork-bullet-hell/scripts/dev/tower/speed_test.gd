extends SceneTree
## Dev test (not part of the game): how much time the HabitTracker costs in the worst fight.
##   godot --headless --fixed-fps 120 --path . -s res://scripts/dev/tower/speed_test.gd
## 1000 bullets fly around a player who strafes and dashes for 20 s, and every second 100 of
## them are aimed at the player at once. The bullets can't hit, so
## the tracker looks all the time. Only the tracker is timed, never the bullets.
## Point the APPDATA environment variable at a scratch folder first. Exit code 1 when it fails.

const BULLETS := 1000
const SECONDS := 20.0
const AIMED := 100
const TICK := 1.0 / 120.0
## Most the tracker may cost per 60th of a second on average, and in a single call, in ms.
const MOST_ON_AVERAGE := 0.3
const MOST_AT_ONCE := 2.0
const START := Vector2(420, 230)
const MOVES: Array[StringName] = [&"move_left", &"move_up", &"move_right", &"move_down"]

var _started: bool = false
var _world: Node2D
var _player: CharacterBody2D
var _tracker: Node
var _notes: int = 0


func _process(_delta: float) -> bool:
	if _started:
		return false
	_started = true
	if OS.get_environment("APPDATA").to_lower().ends_with("appdata\\roaming"):
		print("FAIL this is the real user folder: set APPDATA to a scratch folder")
		quit(1)
	else:
		_run()
	return false


func _run() -> void:
	seed(1)
	_build()
	var bullet_scene: PackedScene = load("res://scenes/bullets/enemy_bullet.tscn")
	var times: Array[float] = []
	var checks: int = 0
	var most_alive: int = 0
	var most_threats: int = 0
	for step in roundi(SECONDS / TICK):
		var alive: Array[Node] = get_nodes_in_group(&"enemy_bullets")
		most_alive = maxi(most_alive, alive.size())
		for bullet: Node2D in alive:
			if bullet.global_position.distance_to(_player.global_position) > 330.0:
				bullet.global_position = _spot(250.0)
		for i in BULLETS - alive.size():
			var bullet: Area2D = bullet_scene.instantiate()
			bullet.setup(_spot(60.0), Vector2.from_angle(randf() * TAU) * randf_range(60.0, 200.0), 1)
			bullet.collision_mask = 0
			bullet.collision_layer = 0
			_world.add_child(bullet)
		if step % 120 == 8:
			# They meet where the player will be in 0.7 s if they go on.
			var goal: Vector2 = _player.global_position + _player.velocity * 0.7
			for i in AIMED:
				var way := Vector2.from_angle(TAU * i / AIMED)
				alive[i].global_position = goal + way * (84.0 + i % 5 * 2.0)
				alive[i].velocity = -way * 120.0
		if step % 60 == 0:
			_steer(step / 60)
		await physics_frame
		var before: int = Time.get_ticks_usec()
		_tracker._physics_process(TICK)
		times.append((Time.get_ticks_usec() - before) / 1000.0)
		checks += 1 if _tracker.danger.in_danger() else 0
		if _tracker.danger.in_danger():
			most_threats = maxi(most_threats, _tracker.danger.seeker.moment._threats.size())
	for action in MOVES:
		Input.action_release(action)
	Input.action_release(&"dash")
	var sum: float = times.reduce(func(a: float, b: float) -> float: return a + b)
	var average: float = sum / (SECONDS * 60.0)
	var sorted: Array = times.duplicate()
	sorted.sort()
	print("%d bullets, at most %d in one moment, %d notes, %d of %d ticks in danger, thrown away %s" % [most_alive, most_threats, _notes, checks, times.size(), _tracker.discarded])
	print("slowest calls (ms): ", sorted.slice(-5))
	var fast: bool = average <= MOST_ON_AVERAGE
	var smooth: bool = sorted[-1] <= MOST_AT_ONCE
	print("%s %.3f ms per 60th of a second on average (at most %.1f)" % ["ok  " if fast else "FAIL", average, MOST_ON_AVERAGE])
	print("%s %.3f ms for the slowest call (at most %.1f)" % ["ok  " if smooth else "FAIL", sorted[-1], MOST_AT_ONCE])
	var busy: bool = _notes > 5 and most_alive == BULLETS and most_threats >= AIMED / 2
	print("%s the tracker had work to do" % ["ok  " if busy else "FAIL"])
	print("ALL PASSED" if fast and smooth and busy else "FAILED")
	_world.free()
	quit(0 if fast and smooth and busy else 1)


## A real room with an enemy that does nothing.
func _build() -> void:
	_world = Node2D.new()
	root.add_child(_world)
	current_scene = _world
	var room: Node2D = load("res://scenes/dev/test_arena_room.tscn").instantiate()
	var enemy: Node2D = load("res://scenes/enemies/cog_turret.tscn").instantiate()
	enemy.position = Vector2(540, 90)
	enemy.process_mode = Node.PROCESS_MODE_DISABLED
	room.get_node(^"Enemies").add_child(enemy)
	_world.add_child(room)
	_player = load("res://scenes/player/player.tscn").instantiate()
	_world.add_child(_player)
	_player.global_position = START
	_tracker = load("res://scenes/tower/habit_tracker.tscn").instantiate()
	_tracker.player = _player
	_tracker.live = true
	_world.add_child(_tracker)
	_tracker.noted.connect(func(_note: RefCounted) -> void: _notes += 1)
	var game: Node = root.get_node(^"GameState")
	game.practice = load("res://scripts/dev/practice_setup.gd").new()
	game.start_game()
	_player.watch_slot.watch = load("res://data/watches/pocket_bellows.tres")
	room.set_active(true)
	_tracker.enter_room(room)
	_tracker.set_physics_process(false)  # called and timed by hand


func _steer(turn: int) -> void:
	for action in MOVES:
		Input.action_release(action)
	Input.action_press(MOVES[turn % 4])
	Input.action_release(&"dash")
	if turn % 3 == 2:
		Input.action_press(&"dash")


func _spot(nearest: float) -> Vector2:
	return _player.global_position + Vector2.from_angle(randf() * TAU) * randf_range(nearest, 320.0)
