extends SceneTree
## Dev test (not part of the game): does the tower see what the player did about a bullet?
##   godot --headless --fixed-fps 120 --path . -s res://scripts/dev/tower/danger_test.gd
## A real room, player and tracker, an enemy that does nothing and bullets placed by hand; the
## player is moved with input actions. Every case starts anew. TimeWarp runs on the real clock,
## which is slower than this test, so slow time here is set for long and reset by the case.
## Point the APPDATA environment variable at a scratch folder first. Exit code 1 when it fails.

const TRACKER := "res://scenes/tower/habit_tracker.tscn"
const ROOM := "res://scenes/dev/test_arena_room.tscn"
const BULLET := "res://scenes/bullets/enemy_bullet.tscn"
const NOTE := "res://scenes/bullets/enemy_note.tscn"
const START := Vector2(420, 230)
const SPEED := 120.0
const MOVES: Array[StringName] = [&"move_left", &"move_right", &"move_up", &"move_down", &"dash", &"watch_ability"]
## Game seconds after which something hangs.
const LONGEST := 400.0

var _failed: bool = false
var _started: bool = false
var _time: float = 0.0
var _world: Node2D
var _room: Node2D
var _player: CharacterBody2D
var _tracker: Node
var _notes: Array = []
var _warp: GDScript


func _process(delta: float) -> bool:
	_time += delta
	if not _started:
		_started = true
		if OS.get_environment("APPDATA").to_lower().ends_with("appdata\\roaming"):
			print("FAIL this is the real user folder: set APPDATA to a scratch folder")
			quit(1)
		elif not ResourceLoader.exists(TRACKER):
			print("FAIL there is a HabitTracker\nFAILED")
			quit(1)
		else:
			_run()
	elif _time > LONGEST:
		print("FAIL the test hangs")
		quit(1)
	return false


func _run() -> void:
	_warp = load("res://scripts/components/time_warp.gd")
	await _answers()
	await _no_danger()
	await _possible()
	await _watches()
	await _changed_mind()
	await _early_and_late()
	await _on_time()
	await _moved_by_others()
	await _bent_bullets()
	await _not_recording()
	await _fights()
	await _situation()
	await _deadly()
	_clear()
	print("FAILED" if _failed else "ALL PASSED")
	quit(1 if _failed else 0)


# --- The five answers ---

func _answers() -> void:
	_fresh()
	await _shot_and_wait(0.1)
	_hold([&"move_left", &"dash"])
	await _finish("dash into the bullet", &"through", [&"through", &"away", &"walk"])
	_fresh()
	await _shot_and_wait(0.1)
	_hold([&"move_up", &"dash"])
	await _finish("dash aside well before it", &"away", [&"through", &"away", &"walk"])
	_fresh()
	await _shot_and_wait(0.1)
	_hold([&"move_right", &"dash"])
	await _finish("dash straight away from it", &"away")
	_fresh()
	await _shot_and_wait(0.1)
	_hold([&"move_up"])
	await _finish("walk aside", &"walk", [&"through", &"away", &"walk"])
	_fresh()
	_hold([&"move_up"])
	_bullet(START + Vector2(-130, -125), Vector2(SPEED, 0))
	await _until_danger()
	await _wait(0.15)
	_hold([])
	await _finish("stop walking and let it pass in front", &"walk")
	_fresh("pocket_bellows")
	await _shot_and_wait(0.1)
	_hold([&"watch_ability"])
	await _finish("Pocket Bellows", &"watch", [&"through", &"away", &"walk", &"watch"])
	_fresh()
	await _shot_and_wait(0.0)
	await _finish("stand still and get hit", &"none", [&"through", &"away", &"walk"])
	_check("and it did hit", _player.health.hp == 11)
	_fresh()
	for i in 20:
		_bullet(START + Vector2(-130 - i % 5 * 3, -38 + i * 4), Vector2(SPEED, 0))
	await _until_danger()
	await _wait(0.1)
	_hold([&"move_left", &"dash"])
	await _finish("20 bullets of one volley: one note", &"through")


# --- Review focus 5: nothing happens to the player ---

func _no_danger() -> void:
	_fresh()
	_bullet(START + Vector2(-130, -30), Vector2(SPEED, 0))
	await _wait(2.5)
	_expect_none("a bullet flies past a player who stands still")
	_fresh()
	_player.global_position = Vector2(330, 320)  # behind the first pillar
	_bullet(Vector2(180, 320), Vector2(SPEED, 0))
	await _wait(2.0)
	_expect_none("a pillar stops the bullet")
	_fresh()
	_bullet(START + Vector2(-60, -100), Vector2.ZERO)
	for i in 20:
		_hold([&"move_left" if i % 2 == 0 else &"move_right"])
		await _wait(0.5)
	_expect_none("back and forth for 10 s, a hanging bullet far off")
	_fresh()
	_warp.slow(0.35, 1000.0)
	_bullet(START + Vector2(-50, 0), Vector2(SPEED, 0))  # 41 px at 42 px/s: 0.98 s
	await _wait(0.3)
	_check("slowed bullet that arrives later than 0.6 s: no danger yet", not _tracker.danger.in_danger())
	await _wait(0.4)
	_check("slowed bullet, now close: danger", _tracker.danger.in_danger())
	_fresh()
	var notes := load("res://scripts/bullets/note_bullet.gd")
	notes.flow = 0.0
	_bullet(START + Vector2(-14, 0), Vector2(SPEED, 0), NOTE)
	await _wait(1.0)
	_expect_none("a hanging note right beside the player")
	notes.flow = PI  # the middle of a step: three times its speed for a moment
	_bullet(START + Vector2(-140, 0), Vector2(SPEED, 0), NOTE)
	await _frames(2)
	var far: Array = _forecast().hits_within(Vector2.ZERO, 0.6)
	notes.end_song()
	_check("a note is judged by its average speed, not the peak of the beat", far.is_empty())


# --- What was possible ---

func _possible() -> void:
	_fresh()
	_ring(20, 78.0)
	await _until_danger()
	_hold([&"move_left", &"dash"])
	await _finish("ring without a gap, dash", [&"through", &"away"], [&"through", &"away"])
	_fresh()
	_ring(20, 78.0)
	_player._dash_cooldown = 5.0
	_player.watch_slot.watch = load("res://data/watches/gearheart.tres")
	await _until_danger()
	_hold([&"move_left"])
	await _wait(1.5)
	_check("ring, no dash, no watch that helps: forced, no note", _notes.is_empty() and _thrown() == [1, 0])
	_fresh()
	_player._dash_cooldown = 5.0
	await _shot_and_wait(0.1)
	_hold([&"move_up"])
	await _wait(1.5)
	_check("dash recharging, only walking left: forced", _notes.is_empty() and _thrown() == [1, 0])
	_fresh("pocket_bellows")
	_player._dash_cooldown = 5.0
	await _shot_and_wait(0.1)
	_hold([&"move_up"])
	await _finish("dash recharging, player walks", &"walk", [&"walk", &"watch"])
	_fresh("pocket_bellows")
	_player._dash_cooldown = 0.7  # ready 0.3 s before the bullet is there
	await _shot_and_wait(0.45)
	_hold([&"move_left", &"dash"])
	await _finish("the dash got ready in time and is used", &"through", [&"walk", &"watch", &"through", &"away"])
	_fresh("pocket_bellows")
	_player._dash_cooldown = 0.7
	await _shot_and_wait(0.4)
	_hold([&"move_up"])
	await _finish("the dash got ready in time, but the player walks", &"walk", [&"walk", &"watch", &"through", &"away"])
	_fresh()
	_player.global_position = Vector2(470, 415)  # above the low wall
	var wall := _player.global_position
	_bullet(wall + Vector2(0, -130), Vector2(0, SPEED))
	await _until_danger()
	await _finish("a wall behind the player doesn't stop them from walking aside", &"none", [&"through", &"away", &"walk"])


# --- Watches ---

func _watches() -> void:
	_fresh("gearheart")
	await _shot_and_wait(0.05)
	_hold([&"watch_ability"])
	await _wait(0.1)
	_check("an attack watch doesn't end the moment", _tracker.danger.in_danger() and _player.watch_slot.wind == 0.0)
	_hold([&"move_up", &"dash"])
	await _finish("Gearheart, then dash", &"away", [&"through", &"away", &"walk"])
	_fresh("gearheart", "grasshopper_lever")
	await _shot_and_wait(0.1)
	_hold([&"move_left", &"watch_ability"])
	await _finish("Gearheart with the Grasshopper Lever", &"watch", [&"through", &"away", &"walk", &"watch"])
	_fresh("gauntlet_watch")
	await _shot_and_wait(0.1)
	_hold([&"watch_ability"])
	await _frames(3)
	_check("the Gauntlet Watch lunges", _player.is_lunging())
	await _finish("Gauntlet Watch", &"watch", [&"through", &"away", &"walk", &"watch"])
	_fresh("mainspring_heart", "strike_hammer")
	_hold([&"watch_ability"])
	await _frames(2)
	_hold([])
	var echoes: Array[int] = []
	_player.watch_slot.echoed.connect(func(_n: int) -> void: echoes.append(1))
	_bullet(START + Vector2(-215, 0), Vector2(SPEED, 0))  # there 0.2 s after the echo
	await _until_danger()
	while echoes.is_empty() and _tracker.danger.in_danger():
		await physics_frame
	await _frames(2)
	_check("a Strike Hammer echo doesn't end the moment", echoes.size() == 1 and _tracker.danger.in_danger())
	_hold([&"move_up", &"dash"])
	await _finish("echo, then dash", &"away", [&"through", &"away", &"walk"])
	_fresh("pocket_bellows")
	_player.watch_slot.lend()
	await _shot_and_wait(0.1)
	_hold([&"move_up"])
	await _finish("the watch is lent", &"walk", [&"through", &"away", &"walk"])
	_fresh("pocket_bellows")
	_player.watch_slot.wind = 0.0
	_player.health.set_hp(1)
	await _shot_and_wait(0.1)
	_hold([&"move_up"])
	await _finish("the last tick can't be paid", &"walk", [&"through", &"away", &"walk"])
	_fresh("pocket_bellows")
	_player.watch_slot.wind = 0.0
	await _shot_and_wait(0.1)
	_hold([&"watch_ability"])
	await _finish("an early use, paid with a tick", &"watch", [&"through", &"away", &"walk", &"watch"])


# --- Which reaction was the first? ---

func _changed_mind() -> void:
	_fresh()
	await _shot_and_wait(0.15)
	_hold([&"move_up"])
	await _wait(0.3)  # 36 px clear of it
	_hold([&"move_right", &"dash"])
	await _finish("walked well clear, then a dash for speed", &"walk")
	_fresh()
	await _shot_and_wait(0.05)
	_hold([&"move_right"])  # as fast as the bullet: it never gets closer
	await _wait(0.15)
	_hold([&"move_up", &"dash"])
	await _finish("backed off, still in its path, then dashed", &"away")
	_fresh()
	await _shot_and_wait(0.05)
	_hold([&"move_up"])
	await _wait(0.07)
	_hold([&"move_down"])
	await _wait(0.07)
	_hold([&"move_left", &"dash"])
	await _finish("a jink up and back, then dashed", &"through")
	_fresh()
	await _shot_and_wait(0.05)
	_hold([&"move_up"])
	await _wait(0.07)
	_hold([&"move_down"])
	await _wait(0.07)
	_hold([])
	await _finish("a jink up and back, then hit", &"none")
	# Strafes all the time, never because of the bullet: it is still their feet that save them.
	_fresh()
	_bullet(START + Vector2(24, -150), Vector2(0, SPEED))
	for i in 12:
		_hold([&"move_right" if i % 2 == 0 else &"move_left"])
		await _wait(0.4)
	_check("strafing all the time: only walks, no dash, no hit", _player.health.hp == 12
		and _notes.all(func(n: RefCounted) -> bool: return n.answer == &"walk") and _notes.size() <= 1)
	# The same strafing beside a stream that never comes near.
	_fresh()
	for i in 12:
		_bullet(START + Vector2(-110, -160 - i * 60), Vector2(0, SPEED))
		_hold([&"move_right" if i % 2 == 0 else &"move_left"])
		await _wait(0.4)
	_expect_none("strafing beside a stream of bullets")


# --- Keys and dashes at awkward times ---

func _early_and_late() -> void:
	_fresh()
	_bullet(START + Vector2(-130, 0), Vector2(SPEED, 0))
	await _until_danger()
	var lead: float = (_only_bullet().global_position.distance_to(START) - 9.0) / SPEED
	_check("danger starts about 0.6 s before the hit (%.3f)" % lead, lead > 0.53 and lead <= 0.605)
	_fresh()
	_tracker.danger.seeker._check_left = 9.0  # no regular look before the dash
	_bullet(START + Vector2(-80, 0), Vector2(SPEED, 0))
	await _wait(0.25)
	_check("nothing noticed yet", not _tracker.danger.in_danger())
	_hold([&"move_left", &"dash"])
	await _finish("dash between two looks", &"through")
	_fresh()
	_tracker.danger.seeker._check_left = 9.0
	_bullet(START + Vector2(-80, 0), Vector2(SPEED, 0))
	await _wait(0.25)
	_hold([&"move_up"])
	await _frames(3)
	_hold([&"move_up", &"dash"])
	await _finish("the direction key a moment before the dash", &"away")
	_fresh("pocket_bellows")
	_hold([&"move_left", &"dash"])
	await _wait(0.3)
	_hold([])
	_bullet(_player.global_position + Vector2(-100, 0), Vector2(SPEED, 0))
	await _finish("a dash before the bullet is even there, then hit", &"none")
	_fresh()
	_bullet(START + Vector2(-90, 0), Vector2(SPEED, 0))  # 0.68 s: not yet a danger
	_hold([&"move_up", &"dash"])
	await _wait(1.5)
	_expect_none("a dash long before the bullet could be seen")
	_fresh()
	_bullet(START + Vector2(-25, 0), Vector2(SPEED, 0))  # there after 0.13 s
	await _wait(1.0)
	_expect_none("hit before it could be seen for 0.2 s")
	_check("and it did hit", _player.health.hp == 11)
	_fresh()
	_player.global_position = Vector2(560, 230)
	_bullet(Vector2(700, 230), Vector2(-420, 0))  # 0.14 s off the screen, then 0.2 s to the player
	await _wait(0.3)
	_check("shot from off the screen: not seen long enough", not _tracker.danger.in_danger())
	# Late sideways dash: nothing touched it, and it went against nothing.
	_fresh()
	await _shot_and_wait(0.3)
	_hold([&"move_down", &"dash"])
	await _finish("dash aside at the last moment", &"away")
	# Dashes back, lands, and another shot flies into the end of the safe time.
	_fresh()
	await _shot_and_wait(0.1)
	_hold([&"move_up", &"dash"])
	await _frames(2)
	_hold([])
	_bullet(START + Vector2(-40, -59), Vector2(170, 0))
	await _finish("dash aside, landed, then another shot flies through", &"away")

	_fresh()
	await _shot_and_wait(0.1)
	_hold([&"move_up", &"dash"])
	await _wait(0.2)
	_player.health.invincible = false  # the safe time ends, and something is right there
	_player.take_hit(1)
	await _finish("dashed, and hit as the dash ends", &"away")

## Every shot hits a player who stands still, so it is known when the danger really began. The
## tower looks every few frames only: it may be a little late, but must know how late.
func _on_time() -> void:
	var late: float = 0.0
	var error: float = 0.0
	for i in 12:
		_fresh()
		_bullet(START + Vector2(-110.0 - i * 0.7, 0), Vector2(SPEED, 0))
		await _until_danger()
		var since: float = 0.6 - (_only_bullet().global_position.distance_to(START) - 9.0) / SPEED
		late += since / 12.0
		# The tracker counts this frame before it uses the age.
		error += (_tracker.danger.seeker.moment.age + 1.0 / 120.0 - since) / 12.0
	# Half the 6 frames between two looks, one to search and one until it shows here.
	_check("a moment opens 5 frames late on average (%.3f)" % late, late <= 0.044)
	_check("and knows its age, on average to 0.005 s (%.3f)" % error, absf(error) <= 0.005)
	_fresh()
	var gone: Node2D = _bullet(START + Vector2(-60, 0), Vector2(SPEED, 0))
	await _wait(0.25)
	_forecast().scan()
	_check("a shot that hits is found", _forecast().hits_within(Vector2.ZERO, 0.6) == [gone])
	gone.queue_free()
	_check("but not once it is on its way out", _forecast().hits_within(Vector2.ZERO, 0.6).is_empty())


# --- Someone else did it ---

func _moved_by_others() -> void:
	_fresh()
	await _shot_and_wait(0.05)
	_player.drift = Vector2(0, 90)
	await _wait(1.5)
	_check("the river carries them out: a false alarm", _notes.is_empty() and _thrown() == [0, 1])
	_fresh()
	await _shot_and_wait(0.1)
	_only_bullet().queue_free()
	_hold([&"move_up"])
	await _wait(1.0)
	_check("something else swallowed the bullet: a false alarm", _notes.is_empty() and _thrown() == [0, 1])
	_fresh()
	_player.global_position = Vector2(450, 409)  # slides along the low wall's top, off its end
	_hold([&"move_right", &"move_down"])
	root.canvas_transform.origin.y = -200.0  # the camera is down there
	_bullet(Vector2(600, 409.5), Vector2(-SPEED, 0))
	await _until_danger()
	await _wait(1.2)
	_check("sliding off the end of a wall is no turn", _notes.is_empty() or _notes[0].answer == &"none")
	_fresh()
	await _shot_and_wait(0.1)
	_player.take_hit(1)  # a blade
	await _wait(1.0)
	_expect_none("hit by something else: dropped")
	_fresh()
	await _shot_and_wait(0.1)
	_enemy().health.take_damage(9999)
	await _wait(1.0)
	_expect_none("the last enemy falls: dropped")

	# The player's way is foreseen as they really go: along the wall, off its end, into a corner.
	for case: Array in [["past the end of a wall", Vector2(450, 409), [&"move_right", &"move_down"]],
			["under a wall and round its corner", Vector2(500, 455), [&"move_left", &"move_up"]],
			["straight into a wall", Vector2(480, 405), [&"move_down"]],
			["into a corner of the room", Vector2(905, 60), [&"move_right", &"move_up"]]]:
		_fresh()
		_player.global_position = case[1]
		_hold(case[2])
		await _frames(2)
		var path: RefCounted = load("res://scripts/tower/walk_path.gd").new(_player, _player.velocity, 1.0)
		var worst: float = 0.0
		for i in 120:
			worst = maxf(worst, path.at(i / 120.0).distance_to(_player.global_position))
			await physics_frame
		_check("walking %s is foreseen (%.1f px off at most)" % [case[0], worst], worst < 6.0)

# --- Bullets that don't fly straight on ---

func _bent_bullets() -> void:
	_fresh()
	await _shot_and_wait(0.1)
	_only_bullet().velocity = Vector2(SPEED, 0).rotated(0.9)
	await _wait(1.2)
	_check("it curves away by itself: a false alarm", _notes.is_empty() and _thrown() == [0, 1])
	_fresh()
	await _shot_and_wait(0.1)
	_only_bullet().velocity = Vector2(SPEED, 0).rotated(0.9)
	_hold([&"move_up"])
	await _wait(1.2)
	_check("it curves away while the player walks: no walk", _notes.is_empty() and _thrown() == [0, 1])
	_fresh()
	await _shot_and_wait(0.1)
	_warp.slow(0.35, 1000.0)
	await _wait(0.2)
	_warp.reset()
	_hold([&"move_up"])
	await _finish("slowed for a moment on its way, then walked out", &"walk")
	_fresh()
	var bullet := _bullet(START + Vector2(-130, -40), Vector2(SPEED, 0))
	bullet.carried = Vector2(0, 40.0)
	for i in 180:
		if is_instance_valid(bullet):
			bullet.global_position += bullet.carried / 120.0
		await physics_frame
	await _finish("carried into the player by the river", &"none")
	# A line that is written first and flies later (Clock Scribe).
	_fresh()
	bullet = _bullet(START + Vector2(-60, 0), Vector2.ZERO)
	await _wait(0.5)
	_check("a written line hangs: no danger", not _tracker.danger.in_danger())
	bullet.velocity = Vector2(175, 0)
	await _until_danger()
	await _wait(0.15)
	_hold([&"move_up"])
	await _finish("the line flies, the player walks", &"walk")


# --- When the tower doesn't look ---

func _not_recording() -> void:
	_fresh()
	_player.take_hit(1)
	_bullet(START + Vector2(-60, 0), Vector2(SPEED, 0))  # there in 0.43 s, untouchable for 0.9 s
	await _wait(1.5)
	_expect_none("right after a hit")
	_fresh()
	_player.hold(true)
	_bullet(START + Vector2(-60, 0), Vector2(SPEED, 0))
	await _wait(0.35)
	_check("held: no danger", not _tracker.danger.in_danger())
	_player.hold(false)
	_fresh()
	await _shot_and_wait(0.1)
	_player.hold(true)
	await _frames(2)
	_check("held in the middle: dropped", not _tracker.danger.in_danger())
	_player.hold(false)
	_only_bullet().queue_free()
	await _wait(0.5)
	_expect_none("and no note")
	_fresh("gearheart", "", "res://scenes/bosses/mainspring.tscn")
	var intro: CanvasLayer = load("res://scenes/bosses/boss_intro.tscn").instantiate()
	var hud: Node = load("res://ui/hud/hud.tscn").instantiate()
	_world.add_child(hud)
	_world.add_child(intro)
	hud.bind(_player)
	intro.play(_enemy(), _player, hud)
	_bullet(START + Vector2(-90, 0), Vector2(SPEED, 0))
	await _wait(0.5)
	_check("a boss's entrance plays: no danger", intro.is_playing() and not _tracker.danger.in_danger())
	_expect_none("and no note")
	_fresh()
	_enemy().health.take_damage(9999)
	_bullet(START + Vector2(-90, 0), Vector2(SPEED, 0))
	await _wait(1.5)
	_expect_none("a cleared room")
	_check("although it hit", _player.health.hp == 11)
	_fresh()
	root.get_node(^"GameState").ending = true
	_bullet(START + Vector2(-90, 0), Vector2(SPEED, 0))
	await _wait(1.5)
	_expect_none("the ending plays")
	_fresh()
	_tracker.live = false
	_tracker.enter_room(_room)
	_check("nothing records: the tracker is switched off", not _tracker.is_physics_processing())
	await _shot_and_wait(0.1, false)
	_hold([&"move_left", &"dash"])
	await _wait(1.0)
	_expect_none("switched off")


func _fights() -> void:
	_fresh()
	_check("no fight before anything ran", not _tracker.in_fight())
	await _frames(2)
	_check("a living enemy: a fight", _tracker.in_fight())
	_enemy().health.take_damage(9999)
	await _frames(3)
	_check("the room is cleared: it is over", not _tracker.in_fight())
	_fresh()
	await _frames(2)
	_room.spawns = load("res://data/rooms/room_01_spawns.tres").duplicate()
	_room.spawns.waves = 2
	_room.wave = 1
	_room.spawns.wave_delay = 1.0
	_enemy().health.take_damage(9999)
	await _frames(3)
	_check("between two waves: still the same fight, but nothing is recorded",
		_tracker.in_fight() and not _tracker.is_recording())
	_fresh()
	await _frames(2)
	_tracker.enter_room(_room)
	_check("leaving ends it", not _tracker.in_fight())


# --- What a note says about the moment ---

func _situation() -> void:
	_fresh("pocket_bellows")
	_player.gun.equip(load("res://data/guns/crossbow.tres"))
	await _shot_and_wait(0.1)
	_hold([&"move_up"])
	await _wait(1.2)
	var at: Dictionary = _notes[0].situation if _notes.size() == 1 else {}
	_check("the whole situation", at == {&"health": &"fine", &"enemies": &"one", &"fight": &"start", &"against": &"room",
		&"bullets": &"few", &"wound": &"yes", &"gun": &"crossbow", &"worn": &"pocket_bellows"})
	_check("the question is danger", _notes.size() == 1 and _notes[0].question == &"danger")
	_player.health.set_hp(4)
	_check("4 ticks: fine", _piece(&"health") == &"fine")
	_player.health.set_hp(3)
	_check("3 ticks: low", _piece(&"health") == &"low")
	_player.watch_slot.wind = 0.99
	_check("almost wound: no", _piece(&"wound") == &"no")
	for i in 11:
		_bullet(_player.global_position + Vector2(100, -50 + i * 10), Vector2.ZERO)
	_bullet(_player.global_position + Vector2(130, 0), Vector2.ZERO)
	_check("11 bullets near and one far: few", _piece(&"bullets") == &"few")
	_bullet(_player.global_position + Vector2(-100, 0), Vector2.ZERO)
	_check("12 bullets near: many", _piece(&"bullets") == &"many")
	await _wait(4.0)
	_check("5 s later: running", _piece(&"fight") == &"running")
	for expected: Array in [[2, &"few"], [3, &"few"], [4, &"many"]]:
		_fresh("gearheart", "", "res://scenes/enemies/cog_turret.tscn", expected[0])
		await _frames(2)
		_check("%d enemies: %s" % expected, _piece(&"enemies") == expected[1])
	_fresh("gearheart", "", "res://scenes/bosses/mainspring.tscn")
	await _frames(2)
	_check("a boss: against boss", _piece(&"against") == &"boss")


## In a real climb: the note is in the tower's memory before death closes the climb.
func _deadly() -> void:
	var unlocks: Node = root.get_node(^"Unlocks")
	var memory: Node = root.get_node(^"TowerMemory")
	unlocks.save()
	unlocks.start_tower_save()
	_fresh("gearheart", "", "res://scenes/enemies/cog_turret.tscn", 1, false)
	_check("a real climb records", memory.is_recording() and _tracker.is_physics_processing())
	_player.health.set_hp(1)
	await _shot_and_wait(0.0)
	await _wait(1.0)
	_check("the deadly hit is one note: none", _notes.size() == 1 and _notes[0].answer == &"none")
	var climb: Dictionary = memory.climbs[-1] if not memory.climbs.is_empty() else {}
	_check("and it is in the closed climb, one fight", climb.get("closed", false) and climb.fights == 1
		and climb.notes.size() == 1 and climb.notes[0].answer == &"none")
	_fresh("gearheart", "", "res://scenes/enemies/cog_turret.tscn", 1, false)
	await _shot_and_wait(0.1)
	_hold([&"move_up"])
	await _wait(1.0)
	_enemy().health.take_damage(9999)
	await _frames(3)
	climb = memory.climbs[-1]
	_check("a cleared room finishes the fight and saves it", not climb.closed and climb.fights == 1
		and climb.notes.size() == 1 and FileAccess.file_exists("user://tower_notes/climb_%d.json" % climb.number))
	root.get_node(^"GameState").enter_menu()
	unlocks.use_normal_save()


# --- Helpers ---

## A new room, player and tracker; the player stands at START with a wound watch.
func _fresh(worn: String = "gearheart", fitting: String = "", enemy_scene: String = "res://scenes/enemies/cog_turret.tscn",
		enemies: int = 1, practice: bool = true) -> void:
	_clear()
	_world = Node2D.new()
	root.add_child(_world)
	current_scene = _world
	_room = load(ROOM).instantiate()
	for i in enemies:
		var enemy: Node2D = load(enemy_scene).instantiate()
		enemy.position = Vector2(540 + 30 * i, 90)
		enemy.process_mode = Node.PROCESS_MODE_DISABLED
		_room.get_node(^"Enemies").add_child(enemy)
	_world.add_child(_room)
	_player = load("res://scenes/player/player.tscn").instantiate()
	_world.add_child(_player)
	_player.global_position = START
	_tracker = load(TRACKER).instantiate()
	_tracker.player = _player
	_tracker.live = practice
	_world.add_child(_tracker)
	_tracker.noted.connect(func(note: RefCounted) -> void:
		if note.question == &"danger":  # watch_place_test.gd looks at the others
			_notes.append(note))
	var game: Node = root.get_node(^"GameState")
	game.practice = load("res://scripts/dev/practice_setup.gd").new() if practice else null
	game.start_game()
	_player.watch_slot.watch = load("res://data/watches/%s.tres" % worn)
	_player.watch_slot.wind = 1.0
	if fitting != "":
		_player.fittings.fit(load("res://data/fittings/%s.tres" % fitting))
	_room.set_active(true)
	_tracker.enter_room(_room)


func _clear() -> void:
	_hold([])
	_notes.clear()
	_warp.reset()
	root.canvas_transform = Transform2D.IDENTITY
	if _world:
		_world.free()
		_world = null


func _enemy() -> Node:
	return _room.get_enemies()[0]


func _forecast() -> RefCounted:
	return _tracker.danger.seeker.forecast


func _bullet(from: Vector2, flight: Vector2, scene: String = BULLET) -> Area2D:
	var bullet: Area2D = load(scene).instantiate()
	bullet.setup(from, flight, 1)
	_world.add_child(bullet)
	return bullet


## All around the player, flying at them.
func _ring(count: int, distance: float) -> void:
	for i in count:
		var way := Vector2.from_angle(TAU * i / count)
		_bullet(START + way * distance, -way * 80.0)


func _only_bullet() -> Node2D:
	return get_nodes_in_group(&"enemy_bullets")[0]


## One shot from the left that hits a player at START after 1 s.
func _shot_and_wait(reaction: float, danger: bool = true) -> void:
	_bullet(_player.global_position + Vector2(-129, 0), Vector2(SPEED, 0))
	if danger:
		await _until_danger()
	else:
		await _wait(0.45)
	await _wait(reaction)


func _until_danger() -> void:
	for i in 240:
		await physics_frame
		if _tracker.danger.in_danger():
			return
	_check("a danger is noticed", false)


## Holds exactly these actions from now on.
func _hold(actions: Array) -> void:
	for action in MOVES:
		if action in actions:
			if not Input.is_action_pressed(action):
				Input.action_press(action)
		elif Input.is_action_pressed(action):
			Input.action_release(action)


## Steers with a stick.
func _steer(way: Vector2) -> void:
	for pair: Array in [[&"move_right", way.x], [&"move_left", -way.x], [&"move_down", way.y], [&"move_up", -way.y]]:
		if pair[1] > 0.01:
			Input.action_press(pair[0], pair[1])
		else:
			Input.action_release(pair[0])


func _wait(seconds: float) -> void:
	await _frames(roundi(seconds * 120.0))


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _piece(name: StringName) -> StringName:
	return _tracker.situation()[name]


func _thrown() -> Array:
	return [_tracker.discarded[&"forced"], _tracker.discarded[&"false_alarm"]]


## Exactly one note with this answer (or one of these), and exactly these possible answers.
func _finish(what: String, answer: Variant, possible: Array = []) -> void:
	await _wait(1.6)
	var seen: Array = _notes.map(func(n: RefCounted) -> String: return "%s of %s" % [n.answer, n.possible])
	var right: bool = _notes.size() == 1 and (_notes[0].answer in answer if answer is Array else _notes[0].answer == answer)
	if right and not possible.is_empty():
		right = _sorted(_notes[0].possible) == _sorted(possible)
	_check("%s: %s" % [what, answer], right, "%s, thrown away %s" % [seen, _thrown()])
	if _notes.size() == 1:
		_check("  'none' is never a possible answer", not &"none" in _notes[0].possible)


func _expect_none(what: String) -> void:
	_check("%s: no note, nothing thrown away" % what, _notes.is_empty() and _thrown() == [0, 0],
		"%s, thrown away %s" % [_notes.map(func(n: RefCounted) -> StringName: return n.answer), _thrown()])


func _sorted(names: Array) -> Array:
	var texts: Array = names.map(func(n: StringName) -> String: return String(n))
	texts.sort()
	return texts


func _check(what: String, ok: bool, got: String = "") -> void:
	print("%s %s%s" % ["ok  " if ok else "FAIL", what, "" if ok or got == "" else "   (got %s)" % got])
	_failed = _failed or not ok
