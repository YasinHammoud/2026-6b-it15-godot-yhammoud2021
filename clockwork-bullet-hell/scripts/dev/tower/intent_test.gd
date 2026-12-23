extends "res://scripts/dev/tower/danger_test.gd"
## Dev test (not part of the game): did the player mean it? Walking out on purpose, moving on by
## habit (`drift`), what got ready during a moment, and answers at the last instant.
##   godot --headless --fixed-fps 120 --path . -s res://scripts/dev/tower/intent_test.gd
## Point the APPDATA environment variable at a scratch folder first. Exit code 1 when it fails.


func _run() -> void:
	_warp = load("res://scripts/components/time_warp.gd")
	await _on_purpose()
	await _circles()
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
