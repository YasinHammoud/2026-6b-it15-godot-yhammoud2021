class_name Flashback
extends Room
## The tutorial: the master trains you in his workshop, before he vanished.
## Goes through the TutorialSteps placed under `Steps`; after the last one the
## tower clock strikes, he is gone, and the intro follows. The menu key (M) skips.
## Runs as a practice game (GameState.practice): no stats, cogs or unlocks, and
## every hit is healed, so it can't be lost.

## The watch the master lends you, whatever is picked at the rack.
@export var lent_watch: WatchData
## Pause after a finished lesson.
@export var step_pause: float = 0.8

var _index: int = -1
var _progress: float = 0.0
## Between two lessons, or in the ending: nothing counts.
var _waiting: bool = true
var _reload_started: bool = false
var _was_dashing: bool = false
var _last_position: Vector2
var _finished: bool = false

@onready var _player: Player = $Player
@onready var _master: MasterInventor = $Props/Master
@onready var _bench: WorkshopStation = $Props/Bench
@onready var _steps: Array[Node] = $Steps.get_children()
@onready var _hud: Hud = $Hud
@onready var _prompt: Label = $UI/Panel/Prompt


func _ready() -> void:
	super()
	if GameState.practice == null:  # played on its own (F6)
		GameState.practice = PracticeSetup.new()
	GameState.start_game()
	TimeWarp.reset()
	_player.watch_slot.watch = lent_watch
	_hud.bind(_player)
	_hud.set_floor({Vector2i.ZERO: self})
	_hud.visit_room(Vector2i.ZERO)
	_hud.set_room_label("FLASHBACK")
	_update_keys()
	Pad.changed.connect(_update_keys)
	use_doors(0)
	set_active(true)
	_player.hit.connect(func() -> void: _player.health.heal(_player.health.max_hp))
	_player.gun.ammo_changed.connect(_on_ammo_changed)
	_player.watch_slot.wind_changed.connect(_on_wind_changed)
	_player.watch_slot.used.connect(func(_w: WatchData) -> void: _advance(TutorialStep.Goal.USE_WATCH))
	_bench.used.connect(_advance.bind(TutorialStep.Goal.INTERACT))
	for dummy: PracticeDummy in $Props/Dummies.get_children():
		dummy.struck.connect(_advance.bind(TutorialStep.Goal.SHOOT))
	_last_position = _player.global_position
	_start_step(0)


func _physics_process(_delta: float) -> void:
	_advance(TutorialStep.Goal.MOVE, _player.global_position.distance_to(_last_position))
	_last_position = _player.global_position
	var dashing := _player.is_dashing()
	if dashing and not _was_dashing and get_tree().get_node_count_in_group(&"enemy_bullets") > 0:
		_advance(TutorialStep.Goal.DODGE)
	_was_dashing = dashing


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"menu") and GameState.state == GameState.State.PLAYING:
		get_viewport().set_input_as_handled()
		_finish()


func _start_step(index: int) -> void:
	_index = index
	_progress = 0.0
	_waiting = false
	var step := _steps[index] as TutorialStep
	_master.say(step.master_line)
	_master.testing = step.test_shots
	_player.health.heal(_player.health.max_hp)
	match step.goal:
		TutorialStep.Goal.RELOAD:
			_reload_started = false
			_spend_ammo()
		TutorialStep.Goal.WIND:
			_set_wind(0.0)
		TutorialStep.Goal.USE_WATCH:
			_set_wind(1.0)
		TutorialStep.Goal.INTERACT:
			_bench.monitoring = true
	_update_prompt()


func _advance(goal: TutorialStep.Goal, by: float = 1.0) -> void:
	if _waiting or (_steps[_index] as TutorialStep).goal != goal:
		return
	_progress += by
	_update_prompt()
	if _progress < (_steps[_index] as TutorialStep).amount:
		return
	_waiting = true
	_master.testing = false
	AudioManager.play(&"pickup")
	await get_tree().create_timer(step_pause, false).timeout
	if _index + 1 < _steps.size():
		_start_step(_index + 1)
	else:
		_play_ending()


func _update_keys() -> void:
	$UI/Skip.text = Settings.fill_keys("{menu} Skip")
	if _index >= 0:
		_update_prompt()


func _update_prompt() -> void:
	var step := _steps[_index] as TutorialStep
	_prompt.text = step.prompt_text()
	if step.show_count:
		_prompt.text += "   %d / %d" % [mini(int(_progress), int(step.amount)), int(step.amount)]


## Only a reload started during its own lesson counts, not one still running.
func _on_ammo_changed(_ammo: int, _size: int, reloading: bool) -> void:
	if _waiting or (_steps[_index] as TutorialStep).goal != TutorialStep.Goal.RELOAD:
		return
	if reloading:
		_reload_started = true
	elif _reload_started:
		_advance(TutorialStep.Goal.RELOAD)
	else:
		_spend_ammo()


## A full magazine can't be reloaded: takes some rounds out.
func _spend_ammo() -> void:
	var gun := _player.gun
	if not gun.is_reloading() and gun.ammo >= gun.data.magazine_size:
		gun.ammo = ceili(gun.data.magazine_size / 3.0)
		gun.ammo_changed.emit(gun.ammo, gun.data.magazine_size, false)


func _on_wind_changed(wind: float) -> void:
	if wind >= 1.0:
		_advance(TutorialStep.Goal.WIND)


func _set_wind(wind: float) -> void:
	_player.watch_slot.wind = wind
	_player.watch_slot.wind_changed.emit(wind)


## The tower clock strikes three times; in the dark of the second the master is gone.
func _play_ending() -> void:
	_waiting = true
	_master.say("")
	_bench.monitoring = false
	$UI/Panel.hide()
	get_tree().call_group(&"enemy_bullets", &"queue_free")
	var dark: ColorRect = $End/Dark
	var caption: Label = $End/Caption
	var strike := AudioManager.play.bind(&"clock_strike")
	var tween := create_tween()
	tween.tween_callback(strike)
	tween.tween_property(dark, ^"color:a", 0.6, 1.4)
	tween.tween_callback(strike)
	tween.tween_property(dark, ^"color:a", 1.0, 0.4)
	tween.tween_callback(_master.queue_free)
	tween.tween_interval(1.0)
	tween.tween_callback(strike)
	tween.tween_property(dark, ^"color:a", 0.4, 0.8)
	tween.tween_property(caption, ^"modulate:a", 1.0, 0.5)
	tween.tween_interval(2.2)
	tween.tween_property(dark, ^"color:a", 1.0, 0.8)
	tween.tween_callback(_finish)


func _finish() -> void:
	if _finished:
		return
	_finished = true
	Unlocks.mark_seen(&"flashback")
	GameState.go_to_intro()
