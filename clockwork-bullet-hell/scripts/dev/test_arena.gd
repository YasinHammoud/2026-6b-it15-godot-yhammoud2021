class_name TestArena
extends Node2D
## Dev builds only: one placed room where the enemies, bosses and watch picked
## in the main menu's DevPanel (GameState.practice) are fought straight away.
## Nothing here is saved (no unlocks, stats or cogs). Keys: F1 god mode,
## F2 refill HP, F3 wind the watch, F4 what the tower notes about you, F5 restart the fight,
## F6 back to the menu.
## Release builds go straight back to the menu.

## Gap between bosses when more than one is picked.
const BOSS_GAP: float = 120.0

var _setup: PracticeSetup

@onready var _room: Room = $Room
@onready var _player: Player = $Player
@onready var _camera: FollowCamera = $Camera2D
@onready var _hud: Hud = $Hud
@onready var _status: Label = $DevBar/Status
## Watches you as in The Tower Remembers (`live`), but saves nothing.
@onready var _tracker: HabitTracker = $HabitTracker
@onready var _notes: NoteReadout = $DevBar/Notes


func _ready() -> void:
	if not OS.is_debug_build():
		GameState.go_to_menu.call_deferred()
		return
	# Run straight from the editor: an empty fight (pick things in the menu instead).
	_setup = GameState.practice if GameState.practice else PracticeSetup.new()
	GameState.practice = _setup
	GameState.start_game()
	TimeWarp.reset()
	if _setup.watch:
		_player.watch_slot.watch = _setup.watch
	if _setup.gun:
		_player.gun.equip(_setup.gun)
	_player.health.god_mode = _setup.god_mode
	_notes.visible = _setup.shows_notes
	_hud.bind(_player)
	for fitting in _setup.fittings:
		_player.fittings.fit(fitting)
	_hud.set_floor({Vector2i.ZERO: _room})
	_hud.visit_room(Vector2i.ZERO)
	_room.use_doors(0)  # no way out: F6 leaves
	_room.spawns = _setup.make_spawns()
	_room.cleared.connect(_on_cleared)
	_room.enemy_killed.connect(_on_enemy_killed)
	_player.global_position = _room.spawn.global_position
	_room.entry = _player.global_position
	if _setup.overwound:
		$Room/Enemies.child_entered_tree.connect(_overwind)  # before its _ready
	_place_bosses()
	_room.set_active(true)
	_tracker.noted.connect(_notes.add)
	_tracker.enter_room(_room)
	_hud.track_room(_room)
	if _setup.bosses.is_empty():  # an arena with its boss already placed in the room
		for enemy in _room.get_enemies():
			if enemy is Boss:
				_hud.show_boss(enemy)
				(enemy as Boss).start_music()
	_camera.set_room(_room.get_rect())
	_update_label()
	if _setup.is_empty() and _setup.arena == "":
		_hud.flash_message("NOTHING PICKED\nF6 opens the test menu", 3.0)


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.keycode:
		KEY_F1:
			_setup.god_mode = not _setup.god_mode
			_player.health.god_mode = _setup.god_mode
			_hud.flash_message("GOD MODE " + ("ON" if _setup.god_mode else "OFF"), 0.8)
			_update_label()
		KEY_F2:
			_player.health.heal(_player.health.max_hp)
			_hud.flash_message("HP REFILLED", 0.8)
		KEY_F3:
			_player.watch_slot.wind = 1.0
			_player.watch_slot.wind_changed.emit(1.0)
		KEY_F4:
			_setup.shows_notes = not _setup.shows_notes
			_notes.visible = _setup.shows_notes
		KEY_F5:
			GameState.restart()
		KEY_F6:
			GameState.go_to_menu()
		_:
			return
	if is_inside_tree():  # not after F5 and F6: the scene is already changing
		get_viewport().set_input_as_handled()


## Bosses picked in the DevPanel, in a row at the room's BossSpawn (the room tracks them).
func _place_bosses() -> void:
	if _setup.bosses.is_empty():
		return
	var at: Vector2 = ($Room/BossSpawn as Marker2D).global_position
	var picked: Array[PackedScene] = []
	for scene in _setup.bosses:
		for i in _setup.bosses[scene]:
			picked.append(scene)
	var enemies: Node2D = $Room/Enemies
	for i in picked.size():
		var boss: Node2D = picked[i].instantiate()
		var offset := (i - (picked.size() - 1) / 2.0) * BOSS_GAP
		boss.position = at + Vector2(offset, 0.0) - enemies.global_position
		enemies.add_child(boss)
		if boss is MiniBoss:
			_hud.announce(boss)
		elif i == 0 and boss is Boss:
			_hud.show_boss(boss)
			(boss as Boss).start_music()


func _overwind(node: Node) -> void:
	if node is Enemy and (node as Enemy).can_be_overwound():
		(node as Enemy).overwound = true


func _update_label() -> void:
	var watch_name: String = _player.watch_slot.watch.display_name if _player.watch_slot.watch else "none"
	_hud.set_room_label("TEST ARENA  -  watch %s%s" % [watch_name, "  -  GOD MODE" if _setup.god_mode else ""])


func _on_cleared() -> void:
	_hud.flash_message("FIGHT CLEARED\nF5 fights again, F6 opens the test menu", 3.0)


func _on_enemy_killed(enemy: Node) -> void:
	if enemy is Boss:
		GameState.add_score((enemy as Boss).data.score)
	elif enemy is Enemy:
		GameState.add_score((enemy as Enemy).data.score)
