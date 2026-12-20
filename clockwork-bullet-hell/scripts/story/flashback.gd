class_name Flashback
extends Room
## The tutorial: the master trains you in his workshop, before he vanished.
## Goes through the TutorialSteps placed under `Steps`; after the last one the
## tower clock strikes, he is gone, and the intro follows. The menu key (M) skips.
## The last lesson is a real fight: the room's own spawning with `fight`.
## Runs as a practice game (GameState.practice): no stats, cogs or unlocks. Ticks are really
## lost, but at `refill_at` the master winds you up again, so it can't be lost.

## The watch the master lends you, whatever is picked at the rack.
@export var lent_watch: WatchData
## Pause after a finished lesson.
@export var step_pause: float = 0.8
## The same when the master has something to say about it (`done_line`).
@export var line_pause: float = 3.0
## The machines of the last lesson, from the placed SpawnAreas.
@export var fight: RoomSpawns
## Ticks left when the master steps in and fills them up.
@export var refill_at: int = 3

const REFILL_LINE: String = "Careful. When your ticks run out, so do you."

var _index: int = -1
var _progress: float = 0.0
## Between two lessons, or in the ending: nothing counts.
var _waiting: bool = true
var _finished: bool = false

@onready var _player: Player = $Player
@onready var _master: MasterInventor = $Props/Master
@onready var _dummies: Node2D = $Props/Dummies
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
	_player.health.changed.connect(_on_health_changed)
	_player.dodged_bullet.connect(_advance.bind(TutorialStep.Goal.DODGE))
	_player.watch_slot.wind_changed.connect(_on_wind_changed)
	_player.watch_slot.used.connect(_on_watch_used)
	for dummy: PracticeDummy in _dummies.get_children():
		dummy.struck.connect(_advance.bind(TutorialStep.Goal.SHOOT))
	cleared.connect(_advance.bind(TutorialStep.Goal.FIGHT))
	_start_step(0)


## The language was switched: texts put together in code are built again.
func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_update_keys()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"menu") and GameState.state == GameState.State.PLAYING:
		get_viewport().set_input_as_handled()
		_leave()


func _start_step(index: int) -> void:
	_index = index
	_progress = 0.0
	_waiting = false
	var step := _steps[index] as TutorialStep
	_master.say(step.master_line)
	_master.testing = step.test_shots
	_player.health.heal(_player.health.max_hp)
	match step.goal:
		TutorialStep.Goal.WIND, TutorialStep.Goal.USE_EARLY:
			_set_wind(0.0)
		TutorialStep.Goal.USE_WATCH:
			_set_wind(1.0)
		TutorialStep.Goal.FIGHT:
			_start_fight()
	_update_prompt()


func _is_at(goal: TutorialStep.Goal) -> bool:
	return not _waiting and (_steps[_index] as TutorialStep).goal == goal


func _advance(goal: TutorialStep.Goal) -> void:
	if not _is_at(goal):
		return
	var step := _steps[_index] as TutorialStep
	_progress += 1.0
	_update_prompt()
	if _progress < step.amount:
		return
	_waiting = true
	_master.testing = false
	AudioManager.play(&"pickup")
	if step.done_line != "":
		_master.say(step.done_line)
	await get_tree().create_timer(step_pause if step.done_line == "" else line_pause, false).timeout
	if _finished:
		return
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


## The practice automata are put away and real machines come.
func _start_fight() -> void:
	for dummy: Node2D in _dummies.get_children():
		Fx.spawn(self, Fx.DEATH_PUFF, dummy.global_position)
		dummy.queue_free()
	spawns = fight
	wave = 0
	is_cleared = false
	entry = _player.global_position  # nothing appears right beside you
	_next_wave()


func _on_health_changed(hp: int, _max_hp: int) -> void:
	if hp <= refill_at:
		_refill.call_deferred()


func _refill() -> void:
	_player.health.heal(_player.health.max_hp)
	if not _waiting:
		_master.say(REFILL_LINE)
		AudioManager.play(&"watch_wind")


func _on_watch_used(_watch: WatchData) -> void:
	_advance(TutorialStep.Goal.USE_WATCH if _is_at(TutorialStep.Goal.USE_WATCH) else TutorialStep.Goal.USE_EARLY)


func _on_wind_changed(wind: float) -> void:
	if wind < 1.0:
		return
	if _is_at(TutorialStep.Goal.USE_EARLY):
		_set_wind(0.0)  # in this lesson it always costs something
	else:
		_advance(TutorialStep.Goal.WIND)


func _set_wind(wind: float) -> void:
	_player.watch_slot.wind = wind
	_player.watch_slot.wind_changed.emit(wind)


## The tower clock strikes three times; in the dark of the second the master is gone.
func _play_ending() -> void:
	_waiting = true
	_master.say("")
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
	tween.tween_callback(_leave)


## On to the intro. (Not `_finish`: that is Room's, for a room without enemies left.)
func _leave() -> void:
	if _finished:
		return
	_finished = true
	Unlocks.mark_seen(&"flashback")
	GameState.go_to_intro()
