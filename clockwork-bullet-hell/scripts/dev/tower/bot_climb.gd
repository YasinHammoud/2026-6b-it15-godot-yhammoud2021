extends RefCounted
## Dev tests: a scripted player (bot_player.gd) climbs the tower for real. Real rooms of all
## three floors with their own enemies, a real Player and HabitTracker, the tower save, and
## TowerMemory that writes the notes down. The player's ticks are refilled now and then, so that
## a fight never ends the climb, but low health still happens.

const TRACKER := "res://scenes/tower/habit_tracker.tscn"
const PLAYER := "res://scenes/player/player.tscn"
const GUNS: Array[String] = ["brass_pistol", "crossbow", "encore"]
## Watches that can answer a shot, and those that can't. Not the Master's Watch: lent, it is no
## question at all.
const PROTECTING: Array[String] = ["castle_chime", "drafting_watch", "floodgate", "gauntlet_watch", "orrery", "pocket_bellows",
	"runaway_gear", "tempo_regulator"]
const ATTACKING: Array[String] = ["gearheart", "mainspring_heart", "vitruvian_gyro"]
const FLOORS: Array[Dictionary] = [
	{"rooms": "room_%02d", "count": 15, "pool": "", "bosses": ["boss_room", "loose_gears_room", "toolmaker_room"]},
	{"rooms": "siege_%02d", "count": 11, "pool": "res://data/stages/stage_2_enemies.tres",
		"bosses": ["siege_ornithopter_room", "siege_crossbow_room", "davinci_room", "siege_knight_room"]},
	{"rooms": "castle_%02d", "count": 11, "pool": "res://data/stages/stage_3_enemies.tres",
		"bosses": ["castle_elephant_room", "castle_boat_room", "castle_river_room"]},
]
const LOW: int = 3

## Which of FLOORS it climbs.
var floors: Array[int] = [0, 1, 2]
var rooms_per_floor: int = 2
var bosses_per_floor: int = 0
## A fight is left after this many game seconds.
var longest_fight: float = 75.0
## One entry per fight: {climb, fight (as in the notes, -1 without any), room, boss, seconds,
## cleared, notes, hits}.
var fights: Array[Dictionary] = []
var deaths: int = 0
## How often the player was hit.
var hits: int = 0
## The gun and the watch of every climb.
var gear: Array = []
var discarded: Array = []

var _tree: SceneTree
var _clock: RefCounted
var _world: Node2D
var _player: Player
var _tracker: HabitTracker
var _low_for: float = 0.0
## Kept here, or the change in _init() would be forgotten.
var _sentry: EnemyData = load("res://data/enemies/mirror_sentry.tres")
var _refill_after: float = 8.0


func _init(tree: SceneTree) -> void:
	_tree = tree
	_clock = load("res://scripts/dev/tower/game_clock.gd").new()
	# The only shot that could kill at 3 ticks (_care). Only in this process, no file changes.
	_sentry.attack.bullet_damage = 2


## Plays one climb with `bot` and closes it. `protecting`: only watches that can save you.
func play(bot: RefCounted, protecting: bool) -> void:
	_world = Node2D.new()
	_tree.root.add_child(_world)
	_tree.current_scene = _world
	_player = load(PLAYER).instantiate()
	_world.add_child(_player)
	var camera := FollowCamera.new()
	camera.target = _player
	_world.add_child(camera)
	camera.make_current()
	_tracker = load(TRACKER).instantiate()
	_tracker.player = _player
	_world.add_child(_tracker)
	Pad.active = true
	GameState.practice = null
	GameState.start_game()
	_player.gun.equip(load("res://data/guns/%s.tres" % GUNS.pick_random()))
	var watches := PROTECTING if protecting else PROTECTING + ATTACKING
	_player.watch_slot.watch = load("res://data/watches/%s.tres" % watches.pick_random())
	gear.append([_file_of(_player.gun.data), _file_of(_player.watch_slot.watch)])
	_player.hit.connect(func() -> void: hits += 1)
	_player.died.connect(func() -> void:
		deaths += 1
		push_warning("the bot died of ", GameState.last_hit_by.resource_path if GameState.last_hit_by else "?"))
	for stage: Dictionary in floors.map(func(number: int) -> Dictionary: return FLOORS[number]):
		var numbers: Array = range(1, int(stage["count"]) + 1)
		numbers.shuffle()
		for i in rooms_per_floor:
			await _fight(bot, String(stage["rooms"]) % numbers[i], stage["pool"], false, camera)
		var bosses: Array = stage["bosses"].duplicate()
		bosses.shuffle()
		for i in bosses_per_floor:
			await _fight(bot, bosses[i], stage["pool"], true, camera)
	discarded.append(_tracker.discarded.duplicate())
	GameState.win()
	TimeWarp.reset()
	_world.free()
	await _tree.process_frame


func _fight(bot: RefCounted, name: String, pool: String, is_boss: bool, camera: FollowCamera) -> void:
	if GameState.state != GameState.State.PLAYING:
		return
	var room: Room = load("res://scenes/rooms/%s.tscn" % name).instantiate()
	room.enemy_pool = load(pool) if pool != "" else null
	_world.add_child(room)
	_world.move_child(room, 0)
	var sides: Array = range(4).filter(room.has_door_spot)
	room.entry = room.entry_point(sides.pick_random())
	var rng := RandomNumberGenerator.new()
	rng.seed = randi()
	room.prepare(rng)
	room.set_active(true)
	_player.global_position = room.entry
	camera.set_room(room.get_rect())
	var before: int = TowerMemory.climbs[-1]["notes"].size()
	var number: int = TowerMemory.climbs[-1]["fights"]
	_tracker.enter_room(room)
	_player.watch_slot.enter_room()
	bot.enter(_player, room)
	var hit_before: int = hits
	var time: float = 0.0
	var delta: float = 1.0 / Engine.physics_ticks_per_second
	while time < longest_fight and not room.is_cleared and GameState.state == GameState.State.PLAYING:
		_clock.tick(delta)
		_care(delta)
		bot.play(delta)
		await _tree.physics_frame
		time += delta
	bot.let_go()
	var cleared: bool = room.is_cleared
	await _tree.physics_frame
	_tracker.enter_room(room)  # left early: the fight ends here too
	_tracker.set_physics_process(false)
	var noted: int = TowerMemory.climbs[-1]["notes"].size() - before
	fights.append({"climb": gear.size() - 1, "fight": number if noted > 0 else -1, "room": name, "boss": is_boss,
		"seconds": snappedf(time, 0.1), "cleared": cleared, "notes": noted, "hits": hits - hit_before})
	for group: StringName in [&"enemy_bullets", &"player_bullets", &"room_effects", &"pickups"]:
		for node in _tree.get_nodes_in_group(group):
			node.queue_free()
	room.queue_free()
	_player.health.heal(1)
	await _tree.physics_frame
	await _tree.physics_frame


## Low for a while, then it "finds" a refill. Never below 3, so nothing kills it.
func _care(delta: float) -> void:
	var health: Health = _player.health
	if health.hp > LOW:
		_low_for = 0.0
		return
	if _low_for == 0.0:
		_refill_after = randf_range(6.0, 20.0)
	_low_for += delta
	if _low_for >= _refill_after:
		health.set_hp(randi_range(7, 12))
	elif health.hp < LOW:
		health.set_hp(LOW)


func _file_of(gear_data: Resource) -> String:
	return gear_data.resource_path.get_file().get_basename()
