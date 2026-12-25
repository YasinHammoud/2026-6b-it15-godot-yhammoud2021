class_name Stage
extends Node2D
## A stage is one scene with every room placed in it (see stage.tscn), so all
## rooms are visible in the editor. Each run picks one of the placed FloorPlans
## and fills its slots with rooms (FloorBuilder): Rooms/StartRoom, fights from
## Rooms/Pool, a treasure room from Rooms/Special, a shop from Rooms/Shops, one surprise
## room from Rooms/Surprise (never the same kind twice in a run) and one
## boss room from Rooms/BossRooms. Neighbouring rooms are joined by doors; walking
## through one fades to that room. Cleared rooms stay cleared when you come back.
## Only the current room runs.

## Emitted when the floor is built: room per grid cell (for the minimap).
signal floor_built(rooms: Dictionary)
## Emitted each time the player enters the room at `cell`.
signal room_entered(cell: Vector2i)

@export var display_name: String = "Stage 1"
## 0 = a new random run every time; any other number replays the same run.
@export var run_seed: int = 0
## Ticks given back each time a room is cleared (see GDD).
@export var clear_refill_ticks: int = 1
@export var fade_time: float = 0.25
## Pickups that enemies may drop (each enemy's `drop_chance` is in its EnemyData).
@export var drop_table: DropTable
## Chance (0-1) that clearing a room drops one more pickup in its centre.
@export var clear_drop_chance: float = 0.5
## Brass cog pickup dropped by enemies (how many is `cogs` in their EnemyData).
@export var cog_scene: PackedScene
## Random floor layouts (`data/floors/floor_recipe.tres`). Empty = only the placed FloorPlans.
@export var floor_recipe: FloorRecipe
## Which enemies this stage's rooms may spawn and the share of earlier-stage
## guests (`data/stages/stage_2_enemies.tres`). Empty = every SpawnRule as written.
@export var enemies: StageEnemies
## Minibosses and overwound enemies in this stage's fight rooms. Empty = none.
@export var surprises: SurpriseData
## The game scene the boss room's gear stair leads to (`res://scenes/main_2.tscn`).
## Empty = climbing it wins the run and leads to the ending (the last stage).
@export_file("*.tscn") var next_stage: String = ""
## Shown when the boss is beaten; empty = the line about the gear stair.
@export_multiline var boss_cleared_text: String = ""
## Track in assets/audio/music/ while nothing else asks for one (empty = silence).
@export var music: StringName = &"theme"
## False: no jingle when the boss room clears (the final boss ends quietly).
@export var boss_jingle: bool = true

var _drop_rng := RandomNumberGenerator.new()

var room: Room
var cell: Vector2i
var _floor: Dictionary[Vector2i, Room] = {}
var _busy: bool = false
## The treasure room's clock, or null on a floor without one.
var _clock: StoppedClock
## This floor's time lender, or null.
var _lender: TimeLender
## Where this floor hides its secret room until the wall is broken, or null.
var _secret: SecretSpot
## Kinds of surprise rooms this run had (Room.surprise_id), this floor's too.
var _surprises: Array[StringName] = []
## Rolls this floor's miniboss and overwound enemies, or null.
var _floor_surprises: FloorSurprises
## True once the boss is dead: the run goes on until the player climbs the gear stair.
var boss_beaten: bool = false
## The room whose miniboss was beaten last (it leaves no extra pickup).
var _beaten_mini_boss: Room
## Ticks the time lender gave back when the boss died.
var _returned: int = 0
## Seconds since the current room was entered (for the fast-clear challenge).
var _room_time: float = 0.0

@onready var _player: Player = $Player
@onready var _camera: FollowCamera = $Camera2D
@onready var _hud: Hud = $Hud
@onready var _intro: BossIntro = $BossIntro
@onready var _fade: ColorRect = $Fade/ColorRect
@onready var _tracker: HabitTracker = $HabitTracker


func _ready() -> void:
	_drop_rng.randomize()
	TimeWarp.reset()  # a restart never inherits a running slow-time
	AudioManager.base_track = music
	var rng := make_rng()
	if GameState.carry != null:
		_surprises = GameState.carry.surprises.duplicate()
	_floor = build_floor(rng)
	for c in _floor:
		var r: Room = _floor[c]
		r.use_doors(FloorBuilder.needed_sides(c, _floor))
		r.prepare(rng)  # each room gets its own seed for its spawns
		r.enemy_pool = enemies
		r.cleared.connect(_on_room_cleared)
		r.exited.connect(_on_room_exited)
		r.enemy_killed.connect(_on_enemy_killed)
		r.enemy_appeared.connect(func(enemy: Node) -> void: Unlocks.note_seen(enemy.get(&"data")))
		r.wave_started.connect(func(n: int, total: int) -> void: _hud.flash_message(tr("WAVE %d / %d") % [n, total], 1.0))
		var lift := _lift_of(r)
		if lift:
			lift.used.connect(go_to_next_stage)
		if r.surprise_id != &"":
			_surprises.append(r.surprise_id)
		if r.has_node(^"Props/StoppedClock"):
			_clock = r.get_node(^"Props/StoppedClock")
		if r.has_node(^"Props/TimeLender"):
			_lender = r.get_node(^"Props/TimeLender")
		if r is BellRoom:
			(r as BellRoom).round_won.connect(_on_bell_round_won.bind(r))
	_hide_secret(rng)
	if surprises != null:
		_floor_surprises = FloorSurprises.new(surprises, rng)
	var fights: int = _floor.values().filter(_is_fight).size()
	var carried: bool = GameState.carry != null
	if carried:  # a later stage: the run's rooms add up
		GameState.rooms_total += fights
		_take_carry(GameState.carry)
	else:
		GameState.rooms_total = fights
	_hud.bind(_player)
	if _clock:
		_clock.tune_asked.connect(_hud.open_tuning.bind(_player.fittings))
		_update_clock()
	_intro.finished.connect(_hud.show_boss)
	Settings.changed.connect(_update_room_label)  # another language
	floor_built.connect(_hud.set_floor)
	room_entered.connect(_hud.visit_room)
	floor_built.emit(_floor)
	# Watch challenges (see the Unlocks autoload).
	_player.hit.connect(Unlocks.note_hit)
	_player.watch_slot.used.connect(func(_w: WatchData) -> void: Unlocks.note_ability())
	_player.fittings.fitted.connect(Unlocks.note_seen)
	GameState.cogs_changed.connect(_on_cogs_changed)
	_enter_room(_floor.find_key($Rooms/StartRoom), -1)
	if carried:
		_hud.flash_message(tr("+%d ticks") % GameState.STAGE_BONUS_TICKS, 2.5)  # the FloorTitleCard names the floor


func _process(delta: float) -> void:
	_room_time += delta
	if room and room.get_parent() != $Rooms/BossRooms:  # a boss heats its own music (Boss)
		AudioManager.heat(room.enemies_left > 0)


## One RNG for the whole run, so `run_seed` replays rooms and enemies exactly.
func make_rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	if run_seed != 0:
		rng.seed = run_seed
	else:
		rng.randomize()
	return rng


## Makes a random layout (FloorGenerator, `floor_recipe.generated_chance` of runs) or
## picks one placed FloorPlan, then fills it with rooms (another try if one can't be filled).
func build_floor(rng: RandomNumberGenerator) -> Dictionary[Vector2i, Room]:
	var pools := {
		FloorSlot.Role.START: [$Rooms/StartRoom as Room],
		FloorSlot.Role.FIGHT: _rooms_under($Rooms/Pool),
		FloorSlot.Role.SPECIAL: _rooms_under($Rooms/Special),
		FloorSlot.Role.SHOP: _rooms_under($Rooms/Shops),
		FloorSlot.Role.BOSS: _rooms_under($Rooms/BossRooms),
		FloorSlot.Role.SURPRISE: _new_surprises(),
	}
	if floor_recipe != null and rng.randf() < floor_recipe.generated_chance:
		for i in floor_recipe.attempts:
			var roles := FloorGenerator.generate(floor_recipe, rng)
			if roles.is_empty():
				continue
			var generated := FloorBuilder.build(roles, pools, rng)
			if not generated.is_empty():
				return generated
		push_warning("No random layout fit the rooms' door spots; using a placed floor plan")
	var plans: Array = $FloorPlans.get_children().filter(func(n: Node) -> bool: return n is FloorPlan)
	RngUtil.shuffle(plans, rng)
	for plan: FloorPlan in plans:
		var built := FloorBuilder.build(plan.roles(), pools, rng)
		if not built.is_empty():
			return built
		push_warning("Floor plan %s can't be filled with the rooms' door spots" % plan.name)
	push_error("No floor plan fits the rooms")
	return {Vector2i.ZERO: $Rooms/StartRoom as Room}


## On some floors a fight room gets a cracked wall with a secret room behind it. The room
## joins the floor (and the maps) only when the wall breaks.
func _hide_secret(rng: RandomNumberGenerator) -> void:
	if floor_recipe == null or not has_node(^"Rooms/Secrets") or rng.randf() >= floor_recipe.secret_chance:
		return
	_secret = SecretSpot.find(_floor, _pool_rooms(), rng)
	if _secret == null:
		return
	var rooms := _rooms_under($Rooms/Secrets)
	var hidden: Room = rooms[rng.randi() % rooms.size()]
	hidden.use_doors(RoomWalls.bit(RoomWalls.OPPOSITE[_secret.side]))
	hidden.prepare(rng)
	hidden.exited.connect(_on_room_exited)
	_secret.from.crack.arm(_secret.from.get_node("Doors/" + RoomWalls.DOOR_NAMES[_secret.side]))
	_secret.from.crack.broken.connect(_on_secret_found.bind(hidden))


func _on_secret_found(found: Room) -> void:
	_floor[_secret.cell] = found
	_secret.from.add_door(_secret.side)
	_hud.add_room(_secret.cell, found)
	_hud.visit_room(cell)  # redraws both maps


## Combat and boss rooms (the ones that count for "rooms cleared").
func _is_fight(r: Room) -> bool:
	return r.get_parent() == $Rooms/Pool or r.get_parent() == $Rooms/BossRooms


## True when every combat room of the floor is cleared (only the boss is left).
func _last_fight_cleared() -> bool:
	return _pool_rooms().all(func(r: Room) -> bool: return r.is_cleared)


## This floor's fights without the boss.
func _pool_rooms() -> Array[Room]:
	return Array(_floor.values().filter(func(r: Room) -> bool: return r.get_parent() == $Rooms/Pool), TYPE_OBJECT, &"Node2D", Room)


## The clock in the treasure room counts the fights. True if it strikes now.
func _update_clock() -> bool:
	if _clock == null:
		return false
	var fights := _pool_rooms()
	var done: int = fights.filter(func(r: Room) -> bool: return r.is_cleared).size()
	if not _clock.set_progress(done, fights.size()):
		return false
	for r: Room in _floor.values():
		if r.is_ancestor_of(_clock):
			r.map_icon = _clock.map_icon
	_hud.visit_room(cell)  # redraws both maps with the new icon
	return true


## Surprise rooms of a kind this run didn't have yet (all of them once it had every kind).
func _new_surprises() -> Array[Room]:
	if not has_node(^"Rooms/Surprise"):
		return []
	var rooms := _rooms_under($Rooms/Surprise)
	var fresh: Array[Room] = []
	for r in rooms:
		if not r.surprise_id in _surprises:
			fresh.append(r)
	return rooms if fresh.is_empty() else fresh


func _rooms_under(parent: Node) -> Array[Room]:
	var found: Array[Room] = []
	for child in parent.get_children():
		if child is Room:
			found.append(child)
	return found


## Enters the room at `at`, through its door on `side` (-1 = at its PlayerSpawn).
func _enter_room(at: Vector2i, side: int) -> void:
	_clear_bullets(true)
	cell = at
	room = _floor[at]
	room.entry = room.spawn.global_position if side < 0 else room.entry_point(side)
	var first_visit: bool = not room.is_cleared and room.get_enemies().is_empty()
	if _floor_surprises and room.get_parent() == $Rooms/Pool and not room.has_started():
		_floor_surprises.prepare(room)
	for r: Room in get_tree().get_nodes_in_group(&"rooms"):
		r.set_active(r == room)
	_player.global_position = room.entry
	_camera.set_room(room.get_rect())
	_room_time = 0.0
	_tracker.enter_room(room)
	if not room.is_cleared:
		_player.watch_slot.enter_room()
	_update_room_label()
	room_entered.emit(at)
	_hud.enter_room(room)
	if room.title != "" and first_visit:
		_hud.flash_message(room.title, 1.8)
	if room.get_parent() == $Rooms/BossRooms and room.get_enemies().is_empty():
		_open_lift()  # a boss room without its boss yet (stage 2 placeholders)
	for enemy in room.get_enemies():
		if enemy is MiniBoss:
			$FloorTitleCard.hide()
			_hud.announce(enemy)
		elif enemy is Boss:
			Unlocks.note_boss_started()
			$FloorTitleCard.hide()
			_intro.play(enemy, _player, _hud)  # the boss bar comes when it is over


func _update_room_label() -> void:
	_hud.set_room_label(tr("%s  -  rooms cleared %d / %d") % [tr(display_name), GameState.rooms_cleared, GameState.rooms_total])


func _on_room_exited(side: int) -> void:
	if _busy or GameState.state != GameState.State.PLAYING:
		return
	var next: Vector2i = cell + RoomWalls.STEP[side]
	if not _floor.has(next):
		return
	_busy = true
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, fade_time)
	tween.tween_callback(_enter_room.bind(next, RoomWalls.OPPOSITE[side]))
	tween.tween_property(_fade, "color:a", 0.0, fade_time)
	tween.tween_callback(func() -> void: _busy = false)


func _on_room_cleared() -> void:
	_clear_bullets()
	if boss_jingle or room.get_parent() != $Rooms/BossRooms:
		AudioManager.play(&"room_clear")
	_call_cogs.call_deferred()  # deferred: the last kill's cogs join the room a frame later
	_player.health.heal(clear_refill_ticks)
	GameState.rooms_cleared += 1
	_update_room_label()
	if room.get_parent() == $Rooms/BossRooms:
		_open_lift()
		var text: String = tr(boss_cleared_text) if boss_cleared_text != "" else \
			tr("BOSS DEFEATED  +%d tick\nThe gear stair is free: climb it when you are ready") % clear_refill_ticks
		if _returned > 0:
			text += "\n" + tr("The lender returns your %d ticks, empty") % _returned
		_hud.flash_message(text, 3.0)
	elif room.get_parent() == $Rooms/Pool and _last_fight_cleared():
		var next_step := "The gear stair is waiting" if boss_beaten else "Only the boss is left"
		if _update_clock():
			next_step = "The clock in the treasure vault strikes"
		_hud.flash_message(tr("STAGE CLEAR  +%d tick\n%s") % [clear_refill_ticks, tr(next_step)], 2.5)
	else:
		_update_clock()
		_hud.flash_message(tr("ROOM CLEARED  +%d tick") % clear_refill_ticks)
	if _drop_rng.randf() < clear_drop_chance and room != _beaten_mini_boss:
		_drop_pickup(room.get_center())
	if _secret and room == _secret.from:
		room.crack.wake()
	if room.get_parent() == $Rooms/Pool:
		Unlocks.note_room_cleared(_room_time)


## A bell wave was beaten: calm again, but it is no cleared room (no tick, no count).
func _on_bell_round_won(_number: int, bell_room: BellRoom) -> void:
	_clear_bullets()
	AudioManager.play(&"room_clear")
	_call_cogs.call_deferred()
	var last: bool = bell_room.rounds_won >= bell_room.rounds.size()
	_hud.flash_message("WAVE BEATEN\nPick a fitting" if last else "WAVE BEATEN\nRing again or leave", 2.0)


## The boss is dead: the time lender closes and you get your ticks back, empty.
func _end_loan() -> void:
	if _lender == null:
		return
	_returned = _player.stats.max_hp - _player.health.max_hp
	_player.lend_ticks(0)
	_lender.close()


## The boss room's way up (its `Props/Lift`, a gear stair), or null for other rooms.
func _lift_of(r: Room) -> StageExit:
	return r.get_node_or_null(^"Props/Lift") as StageExit


## Shows the boss room's reward choice (`Props/BossReward`), unlocks its gear
## stair and shows the stair's exit icon on the minimap.
func _open_lift() -> void:
	var reward := room.get_node_or_null(^"Props/BossReward") as FittingOffer
	if reward:
		reward.open()
	var lift := _lift_of(room)
	if lift == null:
		return
	lift.open()
	if next_stage != "" and GameState.practice == null:
		GameState.load_ahead(next_stage)
	if lift.map_icon:
		room.map_icon = lift.map_icon
	_hud.visit_room(cell)  # redraws both maps with the new icon


## The gear stair was climbed: on to `next_stage` with the player's health, spring and
## fittings (GameState adds the stage bonus ticks), or the ending after the last stage.
func go_to_next_stage() -> void:
	if GameState.practice != null:
		GameState.win()
		return
	if next_stage == "":
		GameState.go_to_ending()
		return
	var out := RunCarry.new()
	out.health = _player.health.hp
	out.shield = _player.health.shield
	out.wind = _player.watch_slot.wind
	out.fittings = _player.fittings.all()
	out.surprises = _surprises
	GameState.next_stage(out, next_stage)


## Gives the new Player what it brought from the last stage.
func _take_carry(brought: RunCarry) -> void:
	_player.health.set_hp(brought.health)
	if brought.shield > 0:
		_player.health.add_shield(brought.shield)
	_player.watch_slot.wind = brought.wind
	_player.fittings.restore(brought.fittings)


## Score for every kill. A boss kill rewards once (the boss never comes back);
## its room then clears like any other and unlocks the gear stair (`_on_room_cleared`).
func _on_enemy_killed(enemy: Node) -> void:
	Unlocks.codex.note_killed(enemy.get(&"data"))
	if enemy is MiniBoss:
		GameState.add_score((enemy as MiniBoss).data.score)
		_beaten_mini_boss = room
		_give_mini_boss_reward()
	elif enemy is Boss:
		boss_beaten = true
		_end_loan()
		GameState.add_score((enemy as Boss).data.score)
		Unlocks.note_boss_killed((enemy as Boss).data)  # also drops its boss part
	elif enemy is Enemy:
		var data: EnemyData = (enemy as Enemy).data
		GameState.add_score(data.score)
		if (enemy as Enemy).overwound:
			Unlocks.mark_seen(&"overwound")
		_drop_cogs((enemy as Enemy).cogs(), (enemy as Enemy).global_position)
		if _drop_rng.randf() < data.drop_chance:
			_drop_pickup((enemy as Enemy).global_position)


## What a miniboss leaves behind, where it first stood. Less than a boss's reward.
func _give_mini_boss_reward() -> void:
	var at: Vector2 = room.mini_boss_spot().global_position
	var reward := surprises.reward.instantiate() as MiniBossReward
	reward.position = at - room.global_position
	reward.cogs_wanted.connect(_drop_cogs.bind(at))
	room.add_child.call_deferred(reward)
	reward.open.call_deferred()


## The first cog ever opens its codex page.
func _on_cogs_changed(cogs: int) -> void:
	if cogs > 0:
		Unlocks.mark_seen(&"cogs")


## Spawns a random pickup from `drop_table` in the current room.
func _drop_pickup(at: Vector2) -> void:
	if drop_table == null:
		return
	var scene: PackedScene = drop_table.pick(_drop_rng)
	if scene == null:
		return
	var pickup: Node2D = scene.instantiate()
	pickup.position = room.free_drop_point(at) - room.global_position
	room.add_child.call_deferred(pickup)


## Scatters `count` brass cogs around a point in the current room.
func _drop_cogs(count: int, at: Vector2) -> void:
	if cog_scene == null:
		return
	for i in count:
		var cog: Node2D = cog_scene.instantiate()
		var offset := Vector2.from_angle(_drop_rng.randf() * TAU) * _drop_rng.randf_range(4.0, 14.0)
		cog.position = room.free_drop_point(at + offset) - room.global_position
		room.add_child.call_deferred(cog)


## After a clear every cog left on the floor flies to the player.
func _call_cogs() -> void:
	for node in get_tree().get_nodes_in_group(&"pickups"):
		if node is Pickup and not (node as Pickup).press_to_take:
			(node as Pickup).fly_to_player()


func _clear_bullets(and_pickups: bool = false) -> void:
	var groups: Array[StringName] = [&"enemy_bullets", &"player_bullets", &"room_effects"]  # room_effects: Petard, Ticking Lure
	if and_pickups:
		groups.append(&"pickups")
	for group: StringName in groups:
		for bullet in get_tree().get_nodes_in_group(group):
			bullet.queue_free()
