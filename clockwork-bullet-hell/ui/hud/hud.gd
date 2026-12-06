class_name Hud
extends CanvasLayer
## In-game HUD: wristwatch health, equipped watch, room counter, score,
## boss bar, messages, and the PAUSED / GAME OVER / YOU WIN label.

@onready var _wristwatch: Wristwatch = $Wristwatch
@onready var _watch_label: Label = $WatchLabel
@onready var _room_label: Label = $RoomLabel
@onready var _message: Label = $Message
@onready var _boss_bar: Control = $BossBar
@onready var _boss_name: Label = $BossBar/Name
@onready var _boss_hp: TextureProgressBar = $BossBar/Bar
@onready var _score_label: Label = $ScoreLabel
@onready var _state_label: Label = $StateLabel
@onready var _buff_label: Label = $BuffLabel

@onready var _watch_icon: TextureRect = $WatchIcon

var _message_tween: Tween
var _watch: WatchData
var _charged_shots: int = 0
var _shield: int = 0
var _boost: float = 1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # stays readable while paused
	GameState.score_changed.connect(_on_score_changed)
	GameState.state_changed.connect(_on_state_changed)
	_on_score_changed(GameState.score)


func bind(player: Player) -> void:
	_wristwatch.bind(player.health)
	player.watch_slot.failed.connect(_on_watch_failed)
	player.watch_slot.watch_changed.connect(_on_watch_changed)
	player.gun.charged_shots_changed.connect(_on_charged_shots_changed)
	player.gun.boost_changed.connect(func(m: float) -> void: _boost = m; _update_buffs())
	player.health.shield_changed.connect(func(s: int) -> void: _shield = s; _update_buffs())
	player.picked_up.connect(func(p: PickupData) -> void: flash_message(p.display_name.to_upper(), 0.8))
	_update_buffs()
	_on_watch_changed(player.watch_slot.watch)
	_message.hide()


func _on_watch_changed(watch: WatchData) -> void:
	_watch = watch
	_update_watch_label()


func _on_charged_shots_changed(count: int) -> void:
	_charged_shots = count
	_update_watch_label()


func _update_watch_label() -> void:
	if _watch == null:
		return
	_watch_icon.texture = _watch.icon
	var text := "[Q] %s  -%d tick\n%s" % [_watch.display_name, _watch.tick_cost, _watch.description]
	if _charged_shots > 0:
		text += "\nCharged shots: %d" % _charged_shots
	_watch_label.text = text


func set_room_label(text: String) -> void:
	_room_label.text = text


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


func _on_score_changed(new_score: int) -> void:
	_score_label.text = "SCORE %d" % new_score


func _on_state_changed(new_state: int) -> void:
	match new_state:
		GameState.State.PAUSED:
			_state_label.text = "PAUSED\nEsc to resume   M for menu"
		GameState.State.GAME_OVER:
			_state_label.text = "GAME OVER\nYour watch stopped.  Score %d\nR to restart   M for menu" % GameState.score
		GameState.State.WON:
			_state_label.text = "YOU WIN\nBoss defeated!  Score %d\nR to play again   M for menu" % GameState.score
		_:
			_state_label.hide()
			return
	_message.hide()
	_state_label.show()
