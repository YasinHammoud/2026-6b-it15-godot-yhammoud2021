extends WatchAbility
## Tempo Regulator: slows enemies, bosses and enemy bullets to `strength`
## (e.g. 0.35 = 35 % speed) for `duration` seconds. The player keeps full speed.
## While it runs, a tint and a ticking clock pulse are shown.

var _duration: float = 4.0
var _time: float = 0.0
var _user: Node2D

@onready var _pulse: Sprite2D = $Pulse
@onready var _tint: CanvasItem = $Tint/ColorRect


func activate(data: WatchData, user: Node2D) -> void:
	_duration = maxf(data.duration * strength, 0.1)
	_user = user
	var running: bool = TimeWarp.is_slowed()
	TimeWarp.slow(data.strength, _duration)
	if running:
		queue_free()  # it only lengthens the running slow, whose effect is already shown


func _process(delta: float) -> void:
	_time += delta
	if is_instance_valid(_user):
		global_position = _user.global_position
	var beat: float = fmod(_time, 1.0)  # one pulse per second, like a clock tick
	_pulse.scale = Vector2.ONE * (0.5 + beat)
	_pulse.modulate.a = (1.0 - beat) * 0.8
	var fade: float = clampf(TimeWarp.time_left() / 0.4, 0.0, 1.0)
	_tint.modulate.a = fade
	if not TimeWarp.is_slowed():
		queue_free()
