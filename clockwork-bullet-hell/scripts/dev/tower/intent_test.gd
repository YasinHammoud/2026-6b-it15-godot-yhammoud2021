extends "res://scripts/dev/tower/danger_test.gd"
## Dev test (not part of the game): did the player mean it? Walking out on purpose, moving on by
## habit or restless (`drift`), what got ready during a moment, and answers at the last instant.
##   godot --headless --fixed-fps 120 --path . -s res://scripts/dev/tower/intent_test.gd
## Point the APPDATA environment variable at a scratch folder first. Exit code 1 when it fails.


func _run() -> void:
	_warp = load("res://scripts/components/time_warp.gd")
	await _on_purpose()
	await _circles()
	await _restless()
	await _ready_meanwhile()
	await _last_instant()
	_clear()
	print("FAILED" if _failed else "ALL PASSED")
	quit(1 if _failed else 0)


func _on_purpose() -> void:
	for reaction: float in [0.12, 0.25, 0.4]:
		_fresh()
		await _shot_and_wait(reaction)
		_hold([&"move_up"])
		await _finish("steps aside %.2f s after the danger began" % reaction, &"walk", [&"through", &"away", &"walk"])
	_fresh()
	await _shot_and_wait(0.2)
	_hold([&"move_up"])
	await _wait(0.2)
	_hold([])
	await _finish("steps aside and stops once clear", &"walk")
	# Two shots, one behind the other. Out of the first one's way, on to the second's, out again.
	_fresh()
	_bullet(START + Vector2(-129, 0), Vector2(SPEED, 0))
	_bullet(START + Vector2(-150, 0), Vector2(SPEED, 0))
	await _until_danger()
	await _wait(0.2)
	_hold([&"move_up"])
	await _wait(0.13)
	_hold([])
	await _wait(0.32)  # the first one passes
	_hold([&"move_down"])
	await _wait(0.07)
	_hold([&"move_up"])
	await _finish("walks out, and is back near its way once the first shot has passed", &"walk")
	_fresh()
	await _shot_and_wait(0.02)
	_hold([&"move_up"])
	await _wait(1.6)
	_check("a step nobody could have made as an answer: thrown away as drift", _notes.is_empty() and _drifted() == 1, _seen())
	_fresh()
	await _shot_and_wait(0.49)
	_hold([&"move_up"])
	await _finish("a step long after: drift", &"drift", [&"through", &"away", &"walk"])
	# Walks and stands in turns, and the next step comes 0.15 s after the danger began. It may
	# have been an answer or not: nobody can tell, but it counts as a moment without a dash.
	_fresh()
	_bullet(START + Vector2(-213, 0), Vector2(SPEED, 0))
	for way: Vector2 in [Vector2.ZERO, Vector2.UP, Vector2.ZERO, Vector2.DOWN, Vector2.ZERO, Vector2.UP, Vector2.ZERO]:
		_steer(way)
		await _wait(0.25)
	await _finish("an answer in the rhythm of stop and go: drift, and not thrown away", &"drift", [&"through", &"away", &"walk"])
	# Steps out, then back into its way, then out again too late to be the first answer.
	_fresh()
	await _shot_and_wait(0.12)
	_hold([&"move_up"])
	await _wait(0.12)
	_hold([&"move_down"])
	await _wait(0.12)
	_hold([])  # back where they were
	await _wait(0.12)
	_hold([&"move_up"])
	await _wait(1.6)
	_check("out and back into it: no walk", _notes.all(func(n: RefCounted) -> bool: return n.answer != &"walk"), _seen())
	_fresh()
	await _shot_and_wait(0.1)
	_player.drift = Vector2(0, 90)
	await _wait(1.5)
	_check("the river alone: a false alarm, no drift", _notes.is_empty() and _thrown() == [0, 1] and _drifted() == 0, _seen())


## Going round in circles is no answer, and recognition goes on meanwhile.
func _circles() -> void:
	seed(3)
	for lap: float in [1.2, 1.6, 2.0]:
		_fresh()
		var opened: int = 0
		var was: bool = false
		for f in 120 * 12:
			_steer(Vector2.from_angle(TAU * f / 120.0 / lap))
			_player.health.set_hp(12)
			if f % 40 == 0:
				var from := _player.global_position + Vector2.from_angle(randf() * TAU) * 130.0
				_bullet(from, from.direction_to(_player.global_position) * SPEED)
			await physics_frame
			opened += int(_tracker.danger.in_danger() and not was)
			was = _tracker.danger.in_danger()
		_steer(Vector2.ZERO)
		_check("a stick going round in %.1f s: danger is seen (%d times)" % [lap, opened], opened >= 4)
		_check("  and never a walk", _notes.all(func(n: RefCounted) -> bool: return n.answer != &"walk"), _seen())
	# Goes round, and dashes against every shot 0.12 s after the danger began.
	_fresh()
	var danger_for: int = 0
	var dashes: int = 0
	for f in 120 * 20:
		_steer(Vector2.from_angle(TAU * f / 120.0 / 1.6))
		_player.health.set_hp(12)
		if f % 100 == 0:
			var from := _player.global_position + Vector2.from_angle(randf() * TAU) * 110.0
			_bullet(from, from.direction_to(_player.global_position) * SPEED)
		danger_for = danger_for + 1 if _tracker.danger.in_danger() else 0
		if danger_for == 14 and _player.is_dash_ready():
			var near: Array = get_nodes_in_group(&"enemy_bullets")
			near.sort_custom(func(a: Node2D, b: Node2D) -> bool: return _distance(a) < _distance(b))
			_steer(-near[0].velocity.normalized())
			Input.action_press(&"dash")
			dashes += 1
		await physics_frame
		Input.action_release(&"dash")
	_steer(Vector2.ZERO)
	var through: int = _notes.filter(func(n: RefCounted) -> bool: return n.answer == &"through").size()
	_check("dashes out of a circle are seen (%d of %d)" % [through, dashes], dashes >= 3 and through >= dashes - 1, _seen())


func _distance(thing: Node2D) -> float:
	return thing.global_position.distance_to(_player.global_position)


## Who changes course all the time has not answered a shot by changing it once more. But who
## stands, steps aside and stands again has, even if the shots come regularly.
func _restless() -> void:
	seed(5)
	for way: String in ["zigzag", "weave", "stop and go", "tapping", "fast strafing"]:
		var jumps: Array[bool] = await _jumps_of(func(step: int) -> float: return _restless_step(way, step))
		var habit: int = jumps.count(true)
		# Two thirds: the weave turns twice in eight steps as it never did just before.
		_check("%s: %d of %d jumps are habit" % [way, habit, jumps.size()], jumps.size() >= 20 and habit * 3 >= jumps.size() * 2)
	# One step aside for every shot, and calm strafing where no jump follows from the last ones.
	var jumps: Array[bool] = await _jumps_of(func(step: int) -> float:
		_steer(Vector2(0, 1 if step % 4 == 1 else -1) if step % 2 else Vector2.ZERO)
		return 0.25 if step % 2 else 0.8)
	_check("stands for 0.8 s and steps aside: no step begins by habit (%s)" % [jumps], jumps.size() >= 15 and not true in _every_second(jumps))
	jumps = await _jumps_of(func(step: int) -> float:
		_steer(Vector2.from_angle(TAU / 8 * [0, 3, 1, 6, 4, 7, 2, 5][step % 8]))
		return [0.35, 0.9, 0.55][step % 3])
	_check("calm strafing here and there: no habit (%s)" % [jumps], jumps.size() >= 15 and not true in jumps)
	_fresh()
	for i in 10:
		_bullet(_player.global_position + Vector2(-130, 0), Vector2(SPEED, 0))
		await _until_danger()
		await _wait(0.2)
		_steer(Vector2.UP if i % 2 else Vector2.DOWN)
		await _wait(0.3)
		_steer(Vector2.ZERO)
		await _wait(0.6)
	var steps_aside: int = _notes.filter(func(n: RefCounted) -> bool: return n.answer == &"walk").size()
	_check("stands and steps aside 10 times, always at the same pace: walks (%d)" % steps_aside, steps_aside >= 9, _seen())


## Moves for 15 s; `next` steers a step and returns its length. For every jump of the course
## after the first four: is it one by habit?
func _jumps_of(next: Callable) -> Array[bool]:
	_fresh()
	var course: RefCounted = _tracker.danger.seeker.course
	var jumps: Array[bool] = []
	var step: int = 0
	var left: float = 0.0
	for f in 120 * 15:
		left -= 1.0 / 120.0
		if left <= 0.0:
			left += next.call(step)
			step += 1
		await physics_frame
		if course.has_jumped:
			jumps.append(course.is_in_rhythm)
	_steer(Vector2.ZERO)
	return jumps.slice(4)


## The jumps that start walking, if standing and walking take turns and the first one starts it.
func _every_second(jumps: Array[bool]) -> Array:
	return range(0, jumps.size(), 2).map(func(i: int) -> bool: return jumps[i])


## Steers the next step and returns how long it takes.
func _restless_step(way: String, step: int) -> float:
	match way:
		"zigzag":
			_steer(Vector2.RIGHT.rotated(PI / 4 * (1 if step % 2 else -1)) * (1 if step % 16 < 8 else -1))
			return 0.3
		"weave":
			_steer([Vector2.LEFT, Vector2.UP, Vector2.RIGHT, Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.DOWN][step % 8])
			return randf_range(0.27, 0.33)
		"stop and go":
			_steer(Vector2.from_angle(TAU / 4 * (step / 4)) if step % 2 else Vector2.ZERO)
			return 0.3
		"tapping":
			_steer(Vector2.from_angle(TAU / 4 * (step / 6)) if step % 2 else Vector2.ZERO)
			return 0.12 if step % 2 else 0.2
	_steer(Vector2.from_angle(TAU / 8 * randi_range(0, 7)))
	return randf_range(0.12, 0.28)


func _ready_meanwhile() -> void:
	var all: Array = [&"through", &"away", &"walk", &"watch"]
	_fresh("pocket_bellows")
	_player._dash_cooldown = 0.6
	await _shot_and_wait(0.4)
	_hold([&"watch_ability"])
	await _finish("the dash got ready, then the Pocket Bellows", &"watch", all)
	_fresh("pocket_bellows")
	_player.watch_slot._cooldown = 0.6
	await _shot_and_wait(0.4)
	_hold([&"move_left", &"dash"])
	await _finish("the Pocket Bellows got ready, then a dash", &"through", all)
	_fresh("pocket_bellows")
	_ring(20, 78.0)
	_player._dash_cooldown = 0.6
	await _until_danger()
	await _wait(0.4)
	_hold([&"watch_ability"])
	await _finish("a ring without a gap, the dash got ready, then the watch", &"watch", [&"through", &"away", &"watch"])


func _last_instant() -> void:
	_fresh("tempo_regulator")
	await _shot_and_wait(0.1)
	_hold([&"move_up"])
	await _wait(0.07)
	_hold([&"move_down"])
	await _wait(0.07)
	_hold([&"watch_ability"])
	await _frames(3)
	_only_bullet().queue_free()  # slow time runs on the real clock
	await _finish("a jink, still in its way, then the Tempo Regulator", &"watch")
	_fresh("pocket_bellows")
	_tracker.danger.seeker._check_left = 9.0  # no regular look before the use
	_bullet(START + Vector2(-80, 0), Vector2(SPEED, 0))
	await _wait(0.25)
	_check("nothing noticed yet", not _tracker.danger.in_danger())
	var seen: Array[bool] = []
	_player.watch_slot.about_to_use.connect(func() -> void: seen.append(_tracker.danger.in_danger()))
	_hold([&"watch_ability"])
	await _finish("watch between two looks", &"watch")
	_check("and in_danger() is right just before the use", seen == [true])
	# Another shot, not one of this moment, flies through a dash that goes aside.
	_fresh()
	await _shot_and_wait(0.1)
	await _wait(0.2)
	_hold([&"move_up", &"dash"])
	_bullet(_player.global_position + Vector2(-24, -30), Vector2(300, 0))
	await _finish("a dash aside meets a shot from another moment", &"away")
	_fresh("gearheart", "grasshopper_lever")
	await _shot_and_wait(0.1)
	_hold([&"watch_ability"])
	await _wait(0.1)
	_check("the Grasshopper Lever, standing still: no answer, the moment goes on", _tracker.danger.in_danger())
	_hold([&"move_up", &"dash"])
	await _finish("  then a dash", &"away", [&"through", &"away", &"walk"])


func _drifted() -> int:
	return _tracker.discarded.get(&"drift", 0)


func _seen() -> String:
	return "%s, thrown away %s" % [_notes.map(func(n: RefCounted) -> StringName: return n.answer), _tracker.discarded]
