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

var _message_tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # stays readable while paused
	GameState.score_changed.connect(_on_score_changed)
	GameState.state_changed.connect(_on_state_changed)
	_on_score_changed(GameState.score)


func bind(player: Player) -> void:
	_wristwatch.bind(player.health)
	var watch: WatchData = player.watch_slot.watch
	if watch:
		_watch_label.text = "[Q] %s  -%d tick\n%s" % [watch.display_name, watch.tick_cost, watch.description]
	player.watch_slot.failed.connect(_on_watch_failed)
	_message.hide()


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


func _on_score_changed(new_score: int) -> void:
	_score_label.text = "SCORE %d" % new_score


func _on_state_changed(new_state: int) -> void:
	match new_state:
		GameState.State.PAUSED:
			_state_label.text = "PAUSED\nEsc to resume"
		GameState.State.GAME_OVER:
			_state_label.text = "GAME OVER\nYour watch stopped.  Score %d\nPress R to restart" % GameState.score
		GameState.State.WON:
			_state_label.text = "YOU WIN\nBoss defeated!  Score %d\nPress R to play again" % GameState.score
		_:
			_state_label.hide()
			return
	_message.hide()
	_state_label.show()
