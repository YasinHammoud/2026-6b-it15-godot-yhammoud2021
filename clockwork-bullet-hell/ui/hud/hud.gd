class_name Hud
extends CanvasLayer
## In-game HUD, kept free of words: wristwatch health, watch icon + spring gauge,
## a frame per fitting slot, buffs, ammo, cogs, minimap, boss bar and short messages.
## Everything else (menu, stats, fitting list, controls) is the PauseScreen.
## RunEndPanel is the win and death screen.

@onready var _wristwatch: Wristwatch = $Wristwatch
@onready var _message: Label = $Message
@onready var _speech: Label = $Speech
@onready var _boss_bar: Control = $BossBar
@onready var _boss_name: Label = $BossBar/Name
@onready var _boss_hp: TextureProgressBar = $BossBar/Bar
@onready var _governor: GovernorGauge = $BossBar/Name/Governor
@onready var _cogs: Label = $Cogs/Count
@onready var _charges: Label = $Charges
@onready var _ammo_label: Label = $AmmoLabel
@onready var _pause: PauseScreen = $PauseScreen
@onready var _settings_panel: Control = $SettingsPanel
@onready var _codex: CodexPanel = $CodexPanel

@onready var _watch_icon: TextureRect = $WatchIcon
@onready var _wind_gauge: TextureProgressBar = $WindGauge
## A second use the spring can store (Fusee).
@onready var _wind_stored: TextureProgressBar = $WindStored
## How many uses are stored, as a number (Fusee).
@onready var _stored_count: Label = $StoredCount
## Glowing bar shown over the gauge while the spring is fully wound.
@onready var _wind_full: TextureRect = $WindFull
## HP ticks the ability costs right now, hidden while it is free.
@onready var _watch_cost: Label = $WatchCost
@onready var _minimap: Minimap = $Minimap
## The same map, big and centred, shown while the `map` key is held.
@onready var _big_map: Minimap = $BigMap
@onready var _last_enemy_arrow: LastEnemyArrow = $LastEnemyArrow

var _message_tween: Tween
var _shield: int = 0
var _boost: float = 1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # stays readable while paused
	GameState.state_changed.connect(_on_state_changed)
	GameState.cogs_changed.connect(func(c: int) -> void: _cogs.text = str(c))
	_cogs.text = str(GameState.cogs)
	_pause.settings_requested.connect(_open_settings)
	_settings_panel.closed.connect(_on_panel_closed)
	_pause.codex_requested.connect(_open_codex)
	_codex.closed.connect(_on_panel_closed)


func bind(player: Player) -> void:
	_wristwatch.bind(player.health)
	_last_enemy_arrow.player = player
	player.watch_slot.failed.connect(_on_watch_failed)
	player.watch_slot.wind_changed.connect(func(_w: float) -> void: _update_wind(player.watch_slot))
	player.gun.charged_shots_changed.connect(_on_charged_shots_changed)
	player.gun.ammo_changed.connect(_on_ammo_changed)
	if player.gun.data:
		_on_ammo_changed(player.gun.ammo, player.gun.data.magazine_size, false)
	player.gun.boost_changed.connect(func(m: float) -> void: _boost = m; _update_buffs())
	player.health.shield_changed.connect(func(s: int) -> void: _shield = s; _update_buffs())
	player.picked_up.connect(func(p: PickupData) -> void: flash_message(tr(p.display_name).to_upper(), 0.8))
	$FittingIcons.bind(player.fittings)
	player.interactor.target_changed.connect(func(thing: Area2D) -> void:
		($FittingIcons as FittingIcons).point_at(FittingSlots.offered_by(thing)))
	_pause.bind(player.fittings)
	($HintBar as HintBar).bind(player)
	player.fittings.fitted.connect(func(f: FittingData) -> void: flash_message(tr(f.display_name).to_upper(), 1.2))
	player.fittings.paired.connect(func(p: FittingPair) -> void: flash_message(player.fittings.pair_name(p).to_upper(), 2.5))
	player.fittings.refused.connect(func(_f: FittingData) -> void: flash_message("NEEDS A SILVER OR GOLD WATCH", 1.2))
	_update_buffs()
	_on_watch_changed(player.watch_slot.watch)
	_update_wind(player.watch_slot)
	_message.hide()


func _on_watch_changed(watch: WatchData) -> void:
	_wristwatch.apply_watch(watch)
	_watch_icon.texture = watch.icon if watch else null
	_pause.set_watch(watch)


func _update_wind(slot: WatchSlot) -> void:
	var price: int = slot.cost()
	_wind_gauge.value = slot.gauge()
	_wind_stored.visible = slot.max_wind() > 1.0
	_wind_stored.value = slot.stored()
	_stored_count.visible = _wind_stored.visible and slot.stored_count() > 0
	_stored_count.text = str(slot.stored_count())
	_wind_full.visible = slot.watch != null and price == 0 and not slot.is_lent()
	_watch_cost.visible = price > 0
	_watch_cost.text = "-%d" % price


func _on_charged_shots_changed(count: int) -> void:
	_charges.visible = count > 0
	_charges.text = str(count)


## The stopped clock struck and the player uses it.
func open_tuning(clock: StoppedClock, fittings: FittingSlots) -> void:
	($TunePanel as TunePanel).open(fittings, clock)


## The stage name and rooms cleared, shown on the pause screen.
func set_room_label(text: String) -> void:
	_pause.set_room_text(text)


## The stage's floor (room per grid cell) for both maps.
func set_floor(rooms: Dictionary) -> void:
	_minimap.set_floor(rooms)
	_big_map.set_floor(rooms)


## A secret room was found.
func add_room(cell: Vector2i, room: Room) -> void:
	_minimap.add_room(cell, room)
	_big_map.add_room(cell, room)


## The first visit to a kind of room explains it.
func enter_room(room: Room) -> void:
	($HintBar as HintBar).enter_room(room)
	track_room(room)


## The arrow to the last enemy looks at this room's fight.
func track_room(room: Room) -> void:
	_last_enemy_arrow.track(room)


func visit_room(cell: Vector2i) -> void:
	_minimap.visit(cell)
	_big_map.visit(cell)


func _process(_delta: float) -> void:
	_big_map.visible = GameState.state == GameState.State.PLAYING and Input.is_action_pressed(&"map")
	_minimap.visible = not _big_map.visible


## Shows a message until replaced.
func show_message(text: String) -> void:
	if _message_tween:
		_message_tween.kill()
	_message.text = text
	_message.modulate.a = 1.0
	_message.show()


## Shows a message that fades out by itself.
func flash_message(text: String, seconds: float = 1.5) -> void:
	show_message(text)
	_message_tween = create_tween()
	_message_tween.tween_interval(seconds)
	_message_tween.tween_property(_message, "modulate:a", 0.0, 0.4)
	_message_tween.tween_callback(_message.hide)


## A miniboss takes over the room: its short entrance, then its health bar.
func announce(mini_boss: MiniBoss) -> void:
	_message.hide()  # instead of the room's title
	($MiniBossCard as MiniBossCard).play(mini_boss.data.display_name, mini_boss.wake_time)
	mini_boss.woke.connect(show_boss.bind(mini_boss))


func show_boss(boss: Boss) -> void:
	_boss_name.text = boss.data.display_name
	_boss_hp.max_value = boss.health.max_hp
	_boss_hp.value = boss.health.hp
	boss.health.changed.connect(func(hp: int, _max_hp: int) -> void:
		_boss_hp.value = hp
		_boss_bar.visible = hp > 0)
	boss.died.connect(func(_b: Node) -> void: _boss_bar.hide())
	_governor.follow(boss.governor)
	boss.governor.braked.connect(func() -> void: ($HintBar as HintBar).give(&"governor"))
	_boss_bar.show()
	if boss.has_signal(&"spoke"):
		boss.connect(&"spoke", _on_boss_spoke)


## A boss says something (the Master Mechanism): its line low on the screen, then gone.
func _on_boss_spoke(line: String) -> void:
	_speech.text = tr("\"%s\"") % tr(line)
	_speech.modulate.a = 0.0
	_speech.show()
	var tween := create_tween()
	tween.tween_property(_speech, ^"modulate:a", 1.0, 0.3)
	tween.tween_interval(3.2)
	tween.tween_property(_speech, ^"modulate:a", 0.0, 0.6)
	tween.tween_callback(_speech.hide)


## The watch icon flashes red when the ability can't be used.
func _on_watch_failed() -> void:
	var tween := create_tween()
	_watch_icon.modulate = Color(1.0, 0.3, 0.2)
	tween.tween_property(_watch_icon, "modulate", Color.WHITE, 0.4)


## Active pickup effects as icons with a number.
func _update_buffs() -> void:
	for n: String in ["ShieldIcon", "Shield"]:
		get_node("Buffs/" + n).visible = _shield > 0
	for n: String in ["BoostIcon", "Boost"]:
		get_node("Buffs/" + n).visible = _boost > 1.0
	$Buffs/Shield.text = str(_shield)
	$Buffs/Boost.text = "x%s" % _boost


## Rounds left; dimmed while reloading.
func _on_ammo_changed(ammo: int, magazine_size: int, reloading: bool) -> void:
	_ammo_label.visible = magazine_size > 0
	_ammo_label.text = "%d/%d" % [ammo, magazine_size]
	_ammo_label.modulate.a = 0.4 if reloading else 1.0


func _open_settings() -> void:
	_pause.hide()
	_settings_panel.open()


func _open_codex() -> void:
	_pause.hide()
	_codex.open()


func _on_panel_closed() -> void:
	if GameState.state == GameState.State.PAUSED:
		_pause.open()


func _on_state_changed(new_state: int) -> void:
	if new_state == GameState.State.PAUSED:
		_message.hide()
		_pause.open()
	else:
		_pause.hide()
