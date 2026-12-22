class_name RunEndPanel
extends Control
## The win and death screen. A death slows the game while the ticking dies down; then the worn
## watch makes its last tick and the results come in one by one (any button shows them all).
## After a win the watch ticks on. Placed hidden in the HUD and in the ending's scenes; opens
## by itself when GameState wins or loses. R (restart) works from the moment the run ends.

## Seconds to wait so the last explosion can be seen first.
@export var delay: float = 0.9
## Game speed during that wait after a death.
@export var death_speed: float = 0.25
## Seconds between two results.
@export var row_gap: float = 0.28

## The ticks heard during `delay`, further and further apart.
const LAST_TICKS: Array[float] = [0.0, 0.22, 0.52]
## Shown before Retry takes the focus, so mashing buttons doesn't start a run.
const FOCUS_WAIT: float = 0.35

## A watch the ending unlocked, named under the title (there is no Hud toast there).
var _gift: String = ""
var _reveal: Tween

@onready var _watch: Wristwatch = $Watch
@onready var _rows: RunEndRows = $Rows
@onready var _tower: RunEndTower = $Tower
@onready var _retry: Button = $Buttons/Retry


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	GameState.state_changed.connect(_on_state_changed)
	_retry.pressed.connect(GameState.restart)
	Unlocks.unlocked.connect(func(u: WatchUnlock) -> void: _gift = u.watch.display_name)
	$Buttons/MainMenu.pressed.connect(GameState.go_to_workshop)
	Pad.changed.connect(_update_keys)


## Restarted or left during the slow moment.
func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _update_keys() -> void:
	_retry.text = Settings.fill_keys("Retry  {restart}")


func _on_state_changed(new_state: int) -> void:
	if new_state == GameState.State.WON:
		_open(true, "YOU WIN", _ending_text() if GameState.ending else "The boss stops ticking.")
	elif new_state == GameState.State.GAME_OVER:
		_open(false, "GAME OVER", "Your watch stopped.")


func _ending_text() -> String:
	var text: String = tr("The great clock stopped.")
	return text if _gift == "" else tr("%s\nThe %s waits on the watch rack.") % [text, tr(_gift)]


func _open(won: bool, title: String, subtitle: String) -> void:
	$Title.text = title
	$Subtitle.text = subtitle
	var player := get_tree().get_first_node_in_group(&"player") as Player
	_watch.apply_watch(player.watch_slot.watch if player else Unlocks.selected_watch())
	_watch.show_ticks(GameState.health, player.health.max_hp if player else GameState.START_HEALTH)
	if not won:
		Engine.time_scale = death_speed
		_play_last_ticks()
	await get_tree().create_timer(delay, true, false, true).timeout
	Engine.time_scale = 1.0
	if GameState.state != GameState.State.WON and GameState.state != GameState.State.GAME_OVER:
		return  # restarted or left meanwhile
	_rows.fill(won, player)
	_tower.show_floor(GameState.stage_number, won)
	_update_keys()
	show()
	_start_reveal(won)


func _play_last_ticks() -> void:
	var ticks := create_tween().set_ignore_time_scale()
	for i in LAST_TICKS.size():
		ticks.tween_callback(AudioManager.play.bind(&"watch_tick")).set_delay(LAST_TICKS[i] - LAST_TICKS[maxi(i - 1, 0)])


func _start_reveal(won: bool) -> void:
	modulate.a = 0.0
	_reveal = create_tween()
	_reveal.tween_property(self, ^"modulate:a", 1.0, 0.3)
	if not won:
		_reveal.tween_callback(_watch.stop)
		_reveal.tween_interval(0.5)
	for row: Control in _rows.used():
		_reveal.tween_callback(_show_row.bind(row))
		_reveal.tween_interval(row_gap)
	_reveal.tween_callback(_finish)


func _show_row(row: Control) -> void:
	row.modulate.a = 1.0
	AudioManager.play(&"gear_click", -6.0)


## Any button while the results come in shows the rest at once. R, M and pause keep their use.
func _input(event: InputEvent) -> void:
	if _reveal == null or not event.is_pressed() or event.is_echo() or event is InputEventJoypadMotion:
		return
	for action: StringName in [&"restart", &"menu", &"pause"]:
		if event.is_action(action):
			return
	get_viewport().set_input_as_handled()
	_finish()


func _finish() -> void:
	_reveal.kill()
	_reveal = null
	modulate.a = 1.0
	if GameState.state == GameState.State.GAME_OVER:
		_watch.stop()
	for row: Control in _rows.used():
		row.modulate.a = 1.0
	await get_tree().create_timer(FOCUS_WAIT).timeout
	_retry.grab_focus()
