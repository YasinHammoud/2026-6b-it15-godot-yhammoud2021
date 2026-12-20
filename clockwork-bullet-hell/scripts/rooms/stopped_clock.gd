class_name StoppedClock
extends Area2D
## The tall clock in every treasure room. It stands still; its hand moves on with every
## fight cleared on the floor (the Stage calls `set_progress`). After the last one it
## strikes, and `interact` offers to tune one worn fitting (TunePanel), once.

## The player wants to tune a fitting: the Hud opens its TunePanel.
signal tune_asked(clock: StoppedClock)

enum State { WAITING, STRUCK, USED }

const GROUP: StringName = &"stopped_clocks"
## Seconds per pendulum swing once it strikes.
const SWING: float = 0.5

## Shown on the map for the treasure room while the clock waits for you.
@export var map_icon: Texture2D

var state: State = State.WAITING
var _done: int = 0
var _total: int = 0
var _time: float = 0.0

@onready var _case: Sprite2D = $Case
@onready var _hand: Sprite2D = $Hand


func _ready() -> void:
	add_to_group(GROUP)
	add_to_group(Interactor.GROUP)


func _process(delta: float) -> void:
	if state != State.STRUCK:
		return
	_time += delta
	_case.frame = 1 + int(_time / SWING) % 2  # frame 0 hangs still


## `done` of `total` fights are cleared. True if the clock strikes now.
func set_progress(done: int, total: int) -> bool:
	_done = done
	_total = total
	_hand.rotation = TAU * done / maxf(total, 1.0)
	if state != State.WAITING or done < total or total == 0:
		return false
	state = State.STRUCK
	AudioManager.play(&"clock_strike")
	return true


## A fitting was tuned: it stands still for good.
func stop() -> void:
	state = State.USED
	_case.frame = 0
	AudioManager.play(&"watch_wind")
	Fx.spawn(self, Fx.PICKUP_FLASH, global_position + Vector2(0, -40))


func interact_prompt() -> String:
	match state:
		State.WAITING:
			return tr("%d of %d fights cleared") % [_done, _total]
		State.STRUCK:
			return "Tune a fitting" if _can_tune(get_tree().get_first_node_in_group(&"player")) else "You wear nothing it could tune"
	return ""


func interact_offset() -> Vector2:
	return Vector2(0, 36)  # under the player, so it doesn't cover the dial


func interact(player: Player) -> void:
	if state == State.STRUCK and _can_tune(player):
		tune_asked.emit(self)


func _can_tune(player: Player) -> bool:
	return player != null and not player.fittings.tunable().is_empty()
