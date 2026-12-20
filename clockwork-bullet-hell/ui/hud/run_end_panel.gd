class_name RunEndPanel
extends Control
## The win and death screen: title, the run's stats and Retry / Workshop.
## Placed hidden in the HUD; opens by itself when GameState wins or loses.

## Seconds to wait so the last explosion can be seen first.
@export var delay: float = 0.9

## A watch the ending unlocked, named under the title (there is no Hud toast there).
var _gift: String = ""

@onready var _title: Label = $Box/Title
@onready var _subtitle: Label = $Box/Subtitle
@onready var _stats: Label = $Box/Stats
@onready var _retry: Button = $Box/Buttons/Retry


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	GameState.state_changed.connect(_on_state_changed)
	_retry.pressed.connect(GameState.restart)
	Unlocks.unlocked.connect(func(u: WatchUnlock) -> void: _gift = u.watch.display_name)
	$Box/Buttons/MainMenu.pressed.connect(GameState.go_to_workshop)
	Pad.changed.connect(_update_keys)


func _update_keys() -> void:
	_retry.text = Settings.fill_keys("Retry  {restart}")


func _on_state_changed(new_state: int) -> void:
	if new_state == GameState.State.WON:
		_open("YOU WIN", _ending_text() if GameState.ending else "The boss stops ticking.")
	elif new_state == GameState.State.GAME_OVER:
		_open("GAME OVER", "Your watch stopped.")


func _ending_text() -> String:
	var text: String = tr("The great clock stopped.")
	return text if _gift == "" else tr("%s\nThe %s waits on the watch rack.") % [text, tr(_gift)]


func _open(title: String, subtitle: String) -> void:
	_title.text = title
	_subtitle.text = subtitle
	await get_tree().create_timer(delay, true, false, true).timeout
	if GameState.state != GameState.State.WON and GameState.state != GameState.State.GAME_OVER:
		return  # restarted or left meanwhile
	var seconds: int = int(GameState.run_time)
	_stats.text = tr("Score  %d\nRooms cleared  %d / %d\nTime  %d:%02d\nCogs banked  %d") % [
		GameState.score, GameState.rooms_cleared, GameState.rooms_total, seconds / 60, seconds % 60, Unlocks.last_banked]
	# R (restart) works from the moment the run ends; the button names the key.
	_update_keys()
	show()
	_retry.grab_focus()
