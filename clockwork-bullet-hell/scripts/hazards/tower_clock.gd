extends Node
## Autoload `TowerClock`: the shared beat that every room hazard moves to.
## Runs on its own timer (no music sync yet), stops while the game is paused,
## and restarts with a short lead-in each time a room starts (`Room.set_active`).

signal beat(index: int)
signal bar(index: int)

## Beats per minute of the stage (100 = a beat every 0.6 s).
@export var bpm: float = 100.0
@export var beats_per_bar: int = 4
## Beats of calm after a restart before beat 0 lands (so nothing fires on entry).
@export var lead_in_beats: float = 2.0

## Seconds since beat 0 (negative during the lead-in).
var time: float = 0.0
var _last_beat: int = -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	restart()


func _process(delta: float) -> void:
	time += delta
	var index: int = floori(beats())
	while _last_beat < index:
		_last_beat += 1
		if _last_beat >= 0:
			beat.emit(_last_beat)
			if _last_beat % beats_per_bar == 0:
				bar.emit(_last_beat / beats_per_bar)


## Seconds per beat.
func beat_length() -> float:
	return 60.0 / maxf(bpm, 1.0)


## Beats since beat 0, with the fraction (negative during the lead-in).
func beats() -> float:
	return time / beat_length()


## Starts the count again: beat 0 lands after `lead_in_beats`.
func restart() -> void:
	time = -lead_in_beats * beat_length()
	_last_beat = floori(beats())
