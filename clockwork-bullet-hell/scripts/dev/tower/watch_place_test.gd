extends "res://scripts/dev/tower/danger_test.gd"
## Dev test (not part of the game): does the tower see how the player uses a wound watch and where
## they fight? Same room, player and helpers as danger_test.gd.
##   godot --headless --fixed-fps 120 --path . -s res://scripts/dev/tower/watch_place_test.gd
## Point the APPDATA environment variable at an empty scratch folder first. Exit code 1 when it fails.

const WATCHER := "res://scripts/tower/watch_watcher.gd"
const TURRET := "res://scenes/enemies/cog_turret.tscn"
const SOLDIER := "res://scenes/enemies/windup_soldier.tscn"
const CHARIOT := "res://scenes/enemies/scythed_chariot.tscn"
## Open floor of the test room, no cover within 160 px.
const OPEN_SPOT := Vector2(860, 150)
## Middle of the room's first pillar, 32 x 32 px.
const PILLAR := Vector2(288, 320)
## A stretch and a bit.
const STRETCH := 4.1

## Every note as "question answer", and the notes themselves.
var _seen: Array[String] = []
var _all: Array = []
## Also note a distance that nearly every place in the room would have given.
var _without_choice: bool = true


func _run() -> void:
	if not ResourceLoader.exists(WATCHER):
		print("FAIL there is a WatchWatcher\nFAILED")
		quit(1)
		return
	_warp = load("res://scripts/components/time_warp.gd")
	await _wound()
	await _early()
	await _springs()
	await _who_moves()
	await _distances()
	await _comes_and_goes()
	_without_choice = false
	await _chances()
	_careless()
	await _covers()
	await _spots()
	await _carried()
	await _arena()
	_clear()
	print("FAILED" if _failed else "ALL PASSED")
	quit(1 if _failed else 0)


# --- One answer per wound spring ---

func _wound() -> void:
	_begin()
	await _wait(1.0)
	await _use()
	_expect("used after 1 s", &"watch", ["once"])
	_check("  the situation leaves out whether it was wound", _all[0].situation.has(&"health") and not _all[0].situation.has(&"wound"))
	_check("  all four answers were possible", _sorted(_all[0].possible) == ["between", "need", "once", "saved"])
	_begin()
	await _wait(5.0)
	await _use()
	_expect("used after 5 s", &"watch", ["between"])
	_begin()
	await _wait(7.9)
	_expect("not used for 7.9 s: nothing yet", &"watch", [])
	await _wait(1.1)
	_expect("not used for 9 s", &"watch", ["saved"])
	await _wait(1.0)
	await _use()
	_expect("and a use at 10 s adds nothing", &"watch", ["saved"])
	_begin()
	_player.health.set_hp(2)
	await _wait(1.0)
	await _use()
	_expect("used after 1 s with 2 ticks left", &"watch", ["need"])
	_begin("pocket_bellows")
	_player.global_position = START
	await _wait(0.1)
	await _shot_and_wait(0.1)
	await _use()
	_expect("used after 1 s, a bullet is about to hit", &"watch", ["need"])
	_expect("  and the danger note says so too", &"danger", ["watch"])
	var opens: int = 0
	_begin("pocket_bellows")
	_player.global_position = START
	await _wait(0.1)
	_bullet(START + Vector2(-129, 0), Vector2(SPEED, 0))
	while not _tracker.danger.in_danger() and opens < 240:
		await _frames(1)
		opens += 1
	var agree: bool = true
	var both: int = 0
	for i in 28:  # from 10 frames before the danger opens: also between two of the watcher's looks
		_begin("pocket_bellows")
		_player.global_position = START
		await _wait(0.1)
		_bullet(START + Vector2(-129, 0), Vector2(SPEED, 0))
		if i < 14:
			await _frames(opens - 10 + i)
		else:  # or walks up after 0.15 s, 2 to 41 px
			await _frames(opens + 18)
			_hold([&"move_up"])
			await _frames(2 + 3 * (i - 14))
		await _use()
		var needed: bool = _first(&"watch") != null and _first(&"watch").answer == &"need"
		var saved_by_it: bool = _first(&"danger") != null and _first(&"danger").answer == &"watch"
		agree = agree and needed == saved_by_it
		both += int(needed and saved_by_it)
	_check("the watch and the danger note always agree (%d of 28 in need)" % both, agree and both >= 8 and both < 24)
	for worn: String in ["pocket_bellows", "gearheart"]:
		_begin(worn)
		_player.global_position = START
		await _wait(0.1)
		await _shot_and_wait(0.2)
		_hold([&"move_up"])
		await _wait(0.3)  # 36 px: the bullet will miss
		await _use()
		_expect("%s: walked clear of the bullet, then used it" % worn, &"watch", ["once"])
		await _wait(0.5)
		_expect("  that was the answer to the danger", &"danger", ["walk"])
	_begin()  # an attack watch: no answer to the bullet, but still used in need
	_player.global_position = START
	await _shot_and_wait(0.1)
	await _use()
	_expect("an attack watch in danger", &"watch", ["need"])
	_begin()
	await _wait(5.0)
	_enemy().health.take_damage(9999)
	await _wait(5.0)
	await _use()
	_expect("the fight is over after 5 s", &"watch", [])
	_begin()
	await _wait(5.0)
	_player.hold(true)
	await _wait(5.0)
	_player.hold(false)
	await _wait(1.0)
	_expect("a scene holds the player: the clock stands still", &"watch", [])
	await _wait(2.5)
	_expect("and goes on after it", &"watch", ["saved"])


func _early() -> void:
	_begin()
	_player.watch_slot.wind = 0.5
	_player.health.set_hp(5)
	await _wait(1.0)
	await _use()
	_expect("used at half wind", &"early", ["ticks"])
	_expect("  and no note about a wound watch", &"watch", [])
	_check("  2 ticks were paid, but the note knows how it was before", _player.health.hp == 3
		and _all[0].situation[&"health"] == &"fine" and not _all[0].situation.has(&"wound"))
	_begin()
	_player.watch_slot.wind = 0.0
	_player.health.set_hp(1)
	await _wait(1.0)
	await _use()
	_expect("the last tick can't be paid: nothing happened", &"early", [])
	_begin()
	_player.take_hit(1)
	await _wait(0.3)
	await _use()
	_expect("used while nothing can hurt them", &"watch", [])
	_begin()
	_player.watch_slot.wind = 1.0 - 1e-6  # 30 hits of a thirtieth
	await _wait(5.0)
	await _use()
	_expect("wound but for a rounding error", &"watch", ["between"])
	_expect("  and nothing was paid", &"early", [])


# --- Several springs, and someone else's use ---

func _springs() -> void:
	_begin("pocket_bellows")
	_player.watch_slot.wind = 0.9
	await _wait(6.0)
	root.get_node(^"GameState").damage_dealt.emit(3)
	await _wait(1.0)
	await _use()
	_expect("wound in the middle of the fight, used 1 s later", &"watch", ["once"])
	root.get_node(^"GameState").damage_dealt.emit(30)
	await _wait(3.0)
	await _use()
	_expect("wound again, used 3 s later", &"watch", ["once", "between"])
	_begin("pocket_bellows", "fusee")
	_player.watch_slot.wind = 2.0
	await _wait(1.0)
	await _use()
	await _wait(1.0)
	await _use()
	_expect("a Fusee, two uses 1 s apart", &"watch", ["once", "once"])
	_begin("pocket_bellows", "fusee")
	await _wait(5.0)
	root.get_node(^"GameState").damage_dealt.emit(30)  # stored behind the one they are keeping
	await _wait(1.0)
	await _use()
	_expect("a second use is stored meanwhile: the first one's clock goes on", &"watch", ["between"])
	await _wait(1.0)
	await _use()
	_expect("  and the stored one has its own", &"watch", ["between", "once"])
	_begin("pocket_bellows", "fusee")
	_player.watch_slot.wind = 2.0
	await _wait(9.0)
	await _use()
	_expect("saved, then one of two used", &"watch", ["saved"])
	await _wait(1.0)
	await _use()
	_expect("  the stored one is a new spring", &"watch", ["saved", "once"])
	_begin("tempo_regulator", "fusee")
	_player.watch_slot.wind = 2.0
	await _wait(1.0)
	await _use()
	await _wait(6.0)  # it can't be used for 5 s
	await _use()
	_expect("the clock waits until it can be used again", &"watch", ["once", "once"])
	_begin("mainspring_heart", "strike_hammer")
	await _wait(1.0)
	await _use()
	await _wait(2.5)
	_expect("a Strike Hammer echo is no use", &"watch", ["once"])
	_begin()
	_player.watch_slot.lend()
	await _wait(9.0)
	await _use()
	_expect("the watch is lent", &"watch", [])
	_begin("masters_watch")
	await _wait(1.0)
	await _use()
	_check("  (it is lent now)", _player.watch_slot.is_lent())
	await _wait(3.0)
	_expect("the use that lends it counts", &"watch", ["once"])


# --- Distance ---

func _distances() -> void:
	await _stand(SOLDIER, 110.0)
	_expect_all("a soldier where it wants to be", ["distance middle", "spot floor"])
	_check("  all distances were possible", _sorted(_first(&"distance").possible) == ["close", "far", "middle"])
	await _stand(SOLDIER, 170.0)
	_expect("60 px farther", &"distance", ["far"])
	await _stand(SOLDIER, 60.0)
	_expect("50 px closer", &"distance", ["close"])
	await _stand("res://scenes/enemies/spring_hopper.tscn", 60.0)
	_expect("a hopper that comes close by itself", &"distance", ["middle"])
	await _stand("res://scenes/enemies/spring_hopper.tscn", 34.0)
	_expect("closer than 10 px is impossible: 34 is close to a hopper", &"distance", ["close"])
	await _stand(TURRET, 60.0)
	_expect("a turret 60 px away", &"distance", ["close"])
	await _stand(TURRET, 220.0)
	_expect("a turret 220 px away", &"distance", ["far"])
	await _stand(TURRET, 140.0)
	_expect("a turret 140 px away", &"distance", ["middle"])
	for case: Array in [[80.0, "close"], [140.0, "middle"], [200.0, "far"]]:
		await _stand("res://scenes/enemies/cuckoo.tscn", case[0])
		_expect("a cuckoo clock never moves, %d px" % case[0], &"distance", [case[1]])
	_begin("gearheart", "", SOLDIER)
	for i in 41:  # circles at the edge of two bands
		_player.global_position = OPEN_SPOT + Vector2(5 if i % 2 == 0 else -5, 0)
		_enemy().global_position = OPEN_SPOT + Vector2(-150, 0)
		await _wait(0.1)
	_expect("half of the time far, half middle: no note", &"distance", [])
	_expect("  but still open floor", &"spot", ["floor"])
	_begin("gearheart", "", TURRET, 12)
	for i in 12:
		_room.get_enemies()[i].global_position = Vector2(100 + i % 4 * 240, 100 + i / 4 * 180)
	_player.global_position = Vector2(220, 190)
	await _wait(STRETCH)
	var note: RefCounted = _first(&"distance")
	_check("turrets everywhere: far was not possible", note != null and _sorted(note.possible) == ["close", "middle"])


func _who_moves() -> void:
	_begin("gearheart", "", CHARIOT)
	_player.global_position = OPEN_SPOT
	_enemy().global_position = OPEN_SPOT + Vector2(-50, 0)
	_enemy()._charge_left = 1.0
	await _wait(STRETCH)
	_expect_all("a charging chariot: no distance", ["spot floor"])
	_enemy()._charge_left = 0.0
	await _wait(4.3)
	_expect("it got stuck beside them, they never moved: nobody chose that", &"distance", [])
	_player.global_position += Vector2(0, 60)
	_enemy().global_position = _player.global_position + Vector2(-50, 0)
	await _wait(4.2)
	_expect("they moved, and it is still beside them", &"distance", ["close"])
	_begin("gearheart", "", SOLDIER)
	_player.global_position = OPEN_SPOT
	_enemy().global_position = OPEN_SPOT + Vector2(-50, 0)
	var lure: Node2D = load("res://scenes/fittings/ticking_lure.tscn").instantiate()
	lure.time = 20.0
	lure.position = OPEN_SPOT
	_world.add_child(lure)
	await _wait(STRETCH)
	_expect("a soldier that is after a Ticking Lure", &"distance", [])
	await _stand("res://scenes/bosses/davinci_tank.tscn", 150.0)
	_expect("a tank that keeps 130 px", &"distance", ["middle"])
	_check("  against a boss", _first(&"distance").situation[&"against"] == &"boss")
	_begin("gearheart", "", "res://scenes/bosses/davinci_tank.tscn")
	_player.global_position = OPEN_SPOT
	_enemy().global_position = OPEN_SPOT + Vector2(-50, 0)
	_enemy().mode = 2
	await _wait(STRETCH)
	_expect("a tank that rams", &"distance", [])
	await _stand("res://scenes/bosses/mainspring.tscn", 80.0)
	_expect("a boss without a distance of its own", &"distance", ["close"])
	await _stand("res://scenes/bosses/mechanical_knight.tscn", 60.0)
	_expect("a knight that walks up to them", &"distance", ["middle"])
	_begin("gearheart", "", "res://scenes/bosses/ornithopter.tscn")
	_player.global_position = OPEN_SPOT
	_enemy().global_position = OPEN_SPOT + Vector2(-50, 0)
	_enemy().mode = 2
	await _wait(STRETCH)
	_expect("an Ornithopter that flies over them", &"distance", [])
	_begin()
	_enemy().global_position = OPEN_SPOT + Vector2(-600, 0)
	_add_enemy("res://scenes/enemies/aerial_screw.tscn", OPEN_SPOT + Vector2(-60, 0))
	await _wait(STRETCH)
	_expect("an Aerial Screw circles over them, pushed in by the wall", &"distance", ["middle"])
	_begin("gearheart", "", "res://scenes/bosses/loose_gears.tscn")
	_player.global_position = OPEN_SPOT
	_enemy().global_position = Vector2(400, 200)
	for i in 3:
		_enemy()._gears[i].global_position = OPEN_SPOT + Vector2(-80 - 100 * i, 0)
	await _wait(STRETCH)
	_expect("a Loose Gear beside them, the boss's node far off", &"distance", ["close"])
	_begin("gearheart", "", "res://scenes/bosses/master_mechanism.tscn")
	_player.global_position = OPEN_SPOT
	_enemy().global_position = OPEN_SPOT + Vector2(-300, 0)
	_enemy().phase_index = 1
	await _wait(STRETCH)
	_expect("the rail round the dial leaves no choice of walls", &"spot", [])


## The nearest enemy changes or moves, but not because the player went somewhere.
func _comes_and_goes() -> void:
	_begin("gearheart", "", SOLDIER)
	_enemy().global_position = OPEN_SPOT + Vector2(-270, 0)
	await _wait(STRETCH)
	_expect("a soldier that just came needs 3.75 s to walk up", &"distance", [])
	await _wait(4.0)
	_expect("  it still isn't there: they keep away from it", &"distance", ["far"])
	_begin("gearheart", "", CHARIOT)
	_enemy().global_position = OPEN_SPOT + Vector2(-90, 0)
	await _wait(STRETCH)
	_enemy()._charge_left = 1.0
	await _wait(0.3)
	_enemy().global_position = OPEN_SPOT + Vector2(-10, 0)
	_enemy()._charge_left = 0.0
	await _wait(1.6)  # it needs 1.75 s to get away
	_enemy().global_position = OPEN_SPOT + Vector2(-90, 0)
	await _wait(2.4)
	_expect("a chariot charges at them and backs off again", &"distance", ["middle", "middle"])
	_begin("gearheart", "", SOLDIER)
	_player.global_position = PILLAR + Vector2(26, 0)
	_enemy().global_position = PILLAR + Vector2(-30, 0)
	_enemy()._brain.has_line_of_sight = false
	await _wait(STRETCH)
	_expect("a soldier that searches for them behind a pillar", &"distance", [])
	_expect("  they are behind cover all the same", &"cover", ["behind"])
	_begin("gearheart", "", TURRET, 2)
	_player.global_position = OPEN_SPOT
	_room.get_enemies()[0].global_position = OPEN_SPOT + Vector2(0, 60)
	_room.get_enemies()[1].global_position = OPEN_SPOT + Vector2(-400, 0)
	await _wait(3.2)
	_enemy().health.take_damage(9999)
	await _wait(STRETCH - 3.2)
	_expect("the close one falls after 3.2 s", &"distance", ["close"])
	_begin("gearheart", "", TURRET)
	_player.global_position = OPEN_SPOT
	_enemy().global_position = OPEN_SPOT + Vector2(-220, 0)
	await _wait(STRETCH + 3.0)
	_add_enemy(TURRET, OPEN_SPOT + Vector2(0, 40))
	await _wait(1.0)
	_expect("one of the next wave lands beside them 3 s into a stretch", &"distance", ["far", "far"])
	_begin()
	_player.global_position = OPEN_SPOT
	await _wait(3.0)
	_enemy().health.take_damage(9999)
	await _wait(2.0)
	_expect_all("the fight ends within a stretch", [])


# --- How likely a distance was for somebody who doesn't care ---

func _chances() -> void:
	var hopper := "res://scenes/enemies/spring_hopper.tscn"
	await _stand(hopper, 150.0)
	_expect_all("one hopper in a big room, nearly every place is far from it: no choice", ["spot floor"])
	await _stand(TURRET, 220.0)
	var note: RefCounted = _first(&"distance")
	var sum: float = 0.0
	for answer: StringName in note.chances:
		sum += note.chances[answer]
	_check("a turret: the note has a chance for every possible distance %s" % note.chances,
		_sorted(note.chances.keys()) == _sorted(note.possible) and absf(sum - 1.0) < 0.03)
	_begin()
	_player.global_position = OPEN_SPOT
	_room.entry = OPEN_SPOT + Vector2(40, 0)
	_tracker.rules.most_likely = 1.0  # only the door matters here
	_enemy().global_position = OPEN_SPOT + Vector2(-220, 0)
	await _wait(STRETCH)
	_expect_all("still at the door they came in by", [])
	_player.global_position += Vector2(0, 60)
	await _wait(STRETCH)
	_expect("  they left it", &"distance", ["far"])


## The imaginary players the chances come from, in a room of 900 x 600 without cover.
func _careless() -> void:
	_begin()
	_player.global_position = OPEN_SPOT
	var rules: Resource = load("res://data/tower/tracking_rules.tres").duplicate()
	rules.careless_players = 200
	var ground := Rect2(5000, 5000, 900, 600)
	var walkers: RefCounted = load("res://scripts/tower/careless_players.gd").new(_player, rules)
	var from: Vector2 = _player.global_position
	_player.global_position = ground.get_center()
	var ring := func(at: Vector2) -> StringName: return &"close" if at.distance_to(ground.get_center()) < 90.0 else &"far"
	var side := func(at: Vector2) -> StringName: return &"close" if at.x < ground.get_center().x else &"far"
	var found: Array[Dictionary] = []
	for question: Callable in [side, ring, func(_at: Vector2) -> StringName: return &"far"]:
		for i in 400:  # half a minute to spread out
			walkers.stroll(ground, 0.1)
		walkers.forget_stretch()
		for i in 40:
			walkers.stroll(ground, 0.1)
			walkers.look(question)
		found.append(walkers.chances(&"far", 40))
	_player.global_position = from
	_check("half of the careless are on the left: %s" % found[0], absf(found[0][&"close"] - 0.5) < 0.12)
	_check("few stay close to one spot: %s" % found[1], found[1].get(&"close", 0.0) < 0.2)
	_check("one answer everywhere: no other was possible %s" % found[2], found[2] == {&"far": 1.0})
	walkers.forget_stretch()
	walkers.look(side)
	_check("too short to judge anybody: %s" % walkers.chances(&"far", 40), walkers.chances(&"far", 40) == {&"far": 0.0})

# --- Cover ---

func _covers() -> void:
	await _hide_at(PILLAR + Vector2(26, 0), PILLAR + Vector2(-190, 0))
	_expect("behind a pillar", &"cover", ["behind"])
	_check("  both were possible", _sorted(_first(&"cover").possible) == ["behind", "open"])
	await _hide_at(PILLAR + Vector2(0, -40), PILLAR + Vector2(-190, -40))
	_expect("beside it with a free line", &"cover", ["open"])
	await _hide_at(PILLAR + Vector2(110, 0), PILLAR + Vector2(-190, 0))
	_expect("the pillar is in between, but far off: can't tell", &"cover", [])
	await _hide_at(PILLAR + Vector2(110, 0), PILLAR + Vector2(110, -200))
	_expect("in the open, a pillar 94 px away", &"cover", ["open"])
	await _hide_at(OPEN_SPOT, OPEN_SPOT + Vector2(-150, 0))
	_expect("no cover to reach", &"cover", [])
	_begin()
	var channel: Node2D = load("res://scenes/rooms/water_channel.tscn").instantiate()
	channel.position = OPEN_SPOT + Vector2(-80, 0)
	_room.get_node(^"Obstacles").add_child(channel)
	_player.global_position = OPEN_SPOT
	_enemy().global_position = OPEN_SPOT + Vector2(-200, 0)
	await _wait(STRETCH)
	_expect("water stops no bullets: no cover", &"cover", [])
	_begin()
	_player.global_position = PILLAR + Vector2(26, 0)
	_enemy().global_position = PILLAR + Vector2(-190, 0)
	await _wait(1.5)
	_room.get_node(^"Obstacles/Pillar1").free()
	_room.get_node(^"Obstacles/WallH1").free()
	await _wait(STRETCH - 1.5)
	_expect("all cover breaks after 1.5 s", &"cover", [])
	_begin("drafting_watch")
	_player.global_position = PILLAR + Vector2(0, -80)
	_enemy().global_position = PILLAR + Vector2(200, -80)
	var wall: Node2D = load("res://scenes/watches/drafting_watch.tscn").instantiate()
	_world.add_child(wall)
	wall.add_to_group(&"drafting_walls")
	wall.global_position = _player.global_position + Vector2(32, 0)
	wall._half = 32.0
	wall._left = 20.0
	await _wait(STRETCH)
	_expect("behind their own Drafting Watch wall: not in the open", &"cover", [])


func _spots() -> void:
	for case: Array in [["in a corner", Vector2(40, 72), "corner"], ["along a wall", Vector2(40, 200), "wall"],
			["at the wall opposite", Vector2(800, 540), "wall"], ["in the middle", OPEN_SPOT, "floor"]]:
		_begin()
		_player.global_position = case[1]
		await _wait(STRETCH)
		_expect(case[0], &"spot", [case[2]])
	for case: Array in [["at an inner wall", PILLAR + Vector2(40, 0)], ["a pillar 60 px away", PILLAR + Vector2(76, 0)]]:
		_begin()
		_player.global_position = case[1]
		await _wait(STRETCH)
		_expect(case[0], &"spot", [] if case[0] == "at an inner wall" else ["floor"])
	_begin()
	await _wait(3.0)
	_player.health.set_hp(2)
	_player.watch_slot.wind = 0.0
	await _wait(STRETCH - 3.0)
	_check("a note tells how it was most of the 4 s, not at the end", _first(&"spot").situation[&"health"] == &"fine"
		and _first(&"spot").situation[&"wound"] == &"yes")
	_player.global_position = OPEN_SPOT
	_check("  all spots were possible", _sorted(_first(&"spot").possible) == ["corner", "floor", "wall"])
	_begin()
	_player.global_position = Vector2(440, 100)
	_hold([&"move_left"])  # 120 px/s: open floor all the way
	await _wait(3.0)
	_hold([])
	_player.global_position = Vector2(40, 200)
	await _wait(STRETCH + 1.0)
	_expect("walks through the middle, then stays at a wall", &"spot", ["floor", "wall"])


# --- Not their own feet, or not in a fight ---

func _carried() -> void:
	_begin()
	_player.global_position = Vector2(800, 80)
	_player.drift = Vector2(0, 60)
	await _wait(STRETCH + 1.0)
	_expect_all("the river pushes them all the time", [])
	_player.drift = Vector2.ZERO
	await _wait(STRETCH)
	_expect("  and then it doesn't any more", &"spot", ["floor"])
	_begin()
	_player.global_position = OPEN_SPOT
	_player.soak(20.0)
	await _wait(STRETCH + 1.0)
	_expect_all("soaked by the river", [])
	_begin()
	_player.global_position = OPEN_SPOT
	_player.hold(true)
	await _wait(STRETCH + 1.0)
	_player.hold(false)
	_expect_all("held by a scene", [])
	_begin()
	_player.global_position = OPEN_SPOT
	_enemy().health.take_damage(9999)
	await _wait(STRETCH + 1.0)
	_expect_all("no fight", [])


func _arena() -> void:
	_clear()
	var game: Node = root.get_node(^"GameState")
	game.practice = load("res://scripts/dev/practice_setup.gd").new()
	game.practice.enemies[load(TURRET)] = 1
	_world = load("res://scenes/dev/test_arena.tscn").instantiate()
	_seen.clear()
	_all.clear()
	root.add_child(_world)
	current_scene = _world
	_player = _world.get_node(^"Player")
	var readout: Label = _world.get_node(^"DevBar/Notes")
	_player.global_position.x -= 110.0  # away from where it came in
	_world.get_node(^"HabitTracker").noted.connect(_remember)
	_check("the arena's notes are hidden at first", not readout.visible)
	var key := InputEventKey.new()
	key.keycode = KEY_F4
	key.pressed = true
	Input.parse_input_event(key)
	await _wait(STRETCH + 0.5)
	_check("F4 shows them", readout.is_visible_in_tree())
	_check("notes arrive in the arena", not _all.is_empty() and "spot: " in readout.text)
	print("     ", readout.text.replace("\n", "\n     "))
	_check("F5 keeps them on the screen", game.practice.shows_notes)
	for i in 7:
		readout.add(_all[0])
	_check("the last five notes stay", readout.text.count("\n") == 4)
	_check("nothing is saved", not DirAccess.dir_exists_absolute("user://tower_notes"))


# --- Helpers ---

## Like _fresh(), with the player on open floor far from the enemy, and all notes are kept.
func _begin(worn: String = "gearheart", fitting: String = "", enemy_scene: String = TURRET, enemies: int = 1) -> void:
	_fresh(worn, fitting, enemy_scene, enemies)
	_tracker.rules = _tracker.rules.duplicate()
	_tracker.place._rules = _tracker.rules
	_tracker.rules.most_likely = 1.0 if _without_choice else 0.7
	_player.global_position = OPEN_SPOT
	_seen.clear()
	_all.clear()
	_tracker.noted.connect(_remember)


func _remember(note: RefCounted) -> void:
	_all.append(note)
	_seen.append("%s %s" % [note.question, note.answer])


## One stretch on open floor with one enemy this far to the left.
func _stand(enemy_scene: String, gap: float) -> void:
	await _hide_at(OPEN_SPOT, OPEN_SPOT + Vector2(-gap, 0), enemy_scene)


func _hide_at(spot: Vector2, enemy_spot: Vector2, enemy_scene: String = TURRET) -> void:
	_begin("gearheart", "", enemy_scene)
	_player.global_position = spot
	_enemy().global_position = enemy_spot
	await _wait(STRETCH)


## Like one of the room's next wave.
func _add_enemy(enemy_scene: String, spot: Vector2) -> void:
	var fresh: Node2D = load(enemy_scene).instantiate()
	fresh.process_mode = Node.PROCESS_MODE_DISABLED
	_room.get_node(^"Enemies").add_child(fresh)
	fresh.global_position = spot
	_room._track(fresh)


## Presses the watch once.
func _use() -> void:
	_hold([&"watch_ability"])
	await _frames(3)
	_hold([])
	await _frames(1)


func _first(question: StringName) -> RefCounted:
	for note: RefCounted in _all:
		if note.question == question:
			return note
	return null


## Exactly these answers to this question, in this order.
func _expect(what: String, question: StringName, answers: Array) -> void:
	var got: Array = []
	for note: RefCounted in _all:
		if note.question == question:
			got.append(String(note.answer))
	_check("%s: %s %s" % [what, question, answers], got == answers, str(got))


## Exactly these notes and no others, in any order.
func _expect_all(what: String, notes: Array) -> void:
	var got: Array = _seen.duplicate()
	got.sort()
	_check("%s: %s" % [what, notes], got == notes, str(got))
