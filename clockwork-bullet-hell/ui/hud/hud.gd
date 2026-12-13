class_name Hud
extends CanvasLayer
## In-game HUD: wristwatch health, equipped watch, room counter, score,
## boss bar, messages and the PAUSED label. RunEndPanel is the win and death screen.

@onready var _wristwatch: Wristwatch = $Wristwatch
@onready var _watch_label: Label = $WatchLabel
@onready var _room_label: Label = $RoomLabel
@onready var _message: Label = $Message
@onready var _boss_bar: Control = $BossBar
@onready var _boss_name: Label = $BossBar/Name
@onready var _boss_hp: TextureProgressBar = $BossBar/Bar
@onready var _score_label: Label = $ScoreLabel
@onready var _cog_label: Label = $CogLabel
@onready var _state_label: Label = $StateLabel
@onready var _buff_label: Label = $BuffLabel
@onready var _ammo_label: Label = $AmmoLabel
@onready var _pause_menu: Control = $PauseMenu
@onready var _settings_panel: Control = $SettingsPanel

@onready var _watch_icon: TextureRect = $WatchIcon
@onready var _wind_gauge: TextureProgressBar = $WindGauge
@onready var _minimap: Minimap = $Minimap
## The same map, big and centred, shown while the `map` key is held.
@onready var _big_map: Minimap = $BigMap

var _message_tween: Tween
var _watch: WatchData
var _slot: WatchSlot
var _charged_shots: int = 0
var _shield: int = 0
var _boost: float = 1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # stays readable while paused
	GameState.score_changed.connect(_on_score_changed)
	GameState.state_changed.connect(_on_state_changed)
	_on_score_changed(GameState.score)
	GameState.cogs_changed.connect(func(c: int) -> void: _cog_label.text = "COGS %d" % c)
	$PauseMenu/Resume.pressed.connect(GameState.toggle_pause)
	$PauseMenu/Settings.pressed.connect(_open_settings)
	$PauseMenu/MainMenu.pressed.connect(GameState.go_to_menu)
	_settings_panel.closed.connect(_on_settings_closed)
	Settings.changed.connect(_update_controls_hint)
	_update_controls_hint()


func bind(player: Player) -> void:
	_wristwatch.bind(player.health)
	player.watch_slot.failed.connect(_on_watch_failed)
	_slot = player.watch_slot
	_slot.wind_changed.connect(_on_wind_changed)
	player.gun.charged_shots_changed.connect(_on_charged_shots_changed)
	player.gun.ammo_changed.connect(_on_ammo_changed)
	if player.gun.data:
		_on_ammo_changed(player.gun.ammo, player.gun.data.magazine_size, false)
	player.gun.boost_changed.connect(func(m: float) -> void: _boost = m; _update_buffs())
	player.health.shield_changed.connect(func(s: int) -> void: _shield = s; _update_buffs())
	player.picked_up.connect(func(p: PickupData) -> void: flash_message(p.display_name.to_upper(), 0.8))
	$FittingIcons.bind(player.fittings)
	$PauseFittings.bind(player.fittings)
	player.fittings.fitted.connect(func(f: FittingData) -> void: flash_message("%s\n%s" % [f.display_name.to_upper(), f.description], 1.6))
	player.fittings.refused.connect(func(_f: FittingData) -> void: flash_message("NEEDS A SILVER OR GOLD WATCH", 1.2))
	_update_buffs()
	_on_watch_changed(_slot.watch)
	_on_wind_changed(_slot.wind)
	_message.hide()


func _on_watch_changed(watch: WatchData) -> void:
	_watch = watch
	_wristwatch.apply_watch(watch)
	_update_watch_label()


func _on_wind_changed(wind: float) -> void:
	_wind_gauge.value = wind
	_update_watch_label()


func _on_charged_shots_changed(count: int) -> void:
	_charged_shots = count
	_update_watch_label()


func _update_watch_label() -> void:
	if _watch == null:
		return
	_watch_icon.texture = _watch.icon
	var price: int = _slot.cost() if _slot else _watch.tick_cost
	var cost_text: String = "WOUND" if price == 0 else "-%d tick" % price
	var text := "[Q] %s  %s\n%s" % [_watch.display_name, cost_text, _watch.description]
	if _charged_shots > 0:
		text += "\nCharged shots: %d" % _charged_shots
	_watch_label.text = text


func set_room_label(text: String) -> void:
	_room_label.text = text


## The stage's floor (room per grid cell) for both maps.
func set_floor(rooms: Dictionary) -> void:
	_minimap.set_floor(rooms)
	_big_map.set_floor(rooms)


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


func show_boss(boss: Boss) -> void:
	_boss_name.text = boss.data.display_name
	_boss_hp.max_value = boss.health.max_hp
	_boss_hp.value = boss.health.hp
	boss.health.changed.connect(func(hp: int, _max_hp: int) -> void: _boss_hp.value = hp)
	boss.died.connect(func(_b: Node) -> void: _boss_bar.hide())
	_boss_bar.show()


func _on_watch_failed() -> void:
	var tween := create_tween()
	_watch_label.modulate = Color(1.0, 0.3, 0.2)
	tween.tween_property(_watch_label, "modulate", Color.WHITE, 0.4)


## Active pickup effects under the watch label.
func _update_buffs() -> void:
	var parts: PackedStringArray = []
	if _shield > 0:
		parts.append("Shield x%d" % _shield)
	if _boost > 1.0:
		parts.append("Damage x%s" % _boost)
	_buff_label.text = "   ".join(parts)


func _on_ammo_changed(ammo: int, magazine_size: int, reloading: bool) -> void:
	_ammo_label.visible = magazine_size > 0
	_ammo_label.text = "RELOADING..." if reloading else "AMMO %d / %d" % [ammo, magazine_size]


func _on_score_changed(new_score: int) -> void:
	_score_label.text = "SCORE %d" % new_score


## The hint at the bottom follows the player's key bindings.
func _update_controls_hint() -> void:
	var k := func(action: StringName) -> String: return Settings.event_label(Settings.primary_event(action))
	$Controls.text = "%s%s%s%s move   %s shoot   %s reload   %s dash   %s watch   %s use   %s map   %s pause   %s restart (paused)" % [
		k.call(&"move_up"), k.call(&"move_left"), k.call(&"move_down"), k.call(&"move_right"), k.call(&"shoot"), k.call(&"reload"), k.call(&"dash"),
		k.call(&"watch_ability"), k.call(&"interact"), k.call(&"map"), k.call(&"pause"), k.call(&"restart")]


func _open_settings() -> void:
	_pause_menu.hide()
	$PauseFittings.hide()
	_state_label.hide()
	_settings_panel.open()


func _on_settings_closed() -> void:
	if GameState.state == GameState.State.PAUSED:
		_state_label.show()
		_pause_menu.show()
		$PauseFittings.show()
		$PauseMenu/Resume.grab_focus()


func _on_state_changed(new_state: int) -> void:
	_pause_menu.visible = new_state == GameState.State.PAUSED
	$PauseFittings.visible = _pause_menu.visible
	if _pause_menu.visible:
		$PauseMenu/Resume.grab_focus()
	match new_state:
		GameState.State.PAUSED:
			_state_label.text = "PAUSED"
		_:
			_state_label.hide()
			return
	_message.hide()
	_state_label.show()
