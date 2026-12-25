class_name GovernorGauge
extends Node2D
## Beside the boss bar: the boss's governor (BossGovernor). Its wheel turns faster the closer
## your damage comes to the limit; while it brakes it glows and throws sparks.

## Frames per second of the wheel, idle and at the limit.
@export var idle_speed: float = 4.0
@export var full_speed: float = 40.0
## Seconds the sparks stay after a braked hit.
@export var spark_time: float = 0.35
## The wheel's colour while it brakes.
@export var hot: Color = Color(1.7, 1.25, 0.9)

var _governor: BossGovernor
var _turned: float = 0.0
var _spark_left: float = 0.0

@onready var _wheel: Sprite2D = $Wheel
@onready var _sparks: AnimatedSprite2D = $Sparks


func follow(governor: BossGovernor) -> void:
	_governor = governor
	_spark_left = 0.0
	visible = governor.limit > 0.0
	governor.braked.connect(func() -> void: _spark_left = spark_time)


func _process(delta: float) -> void:
	if not is_instance_valid(_governor) or get_tree().paused:  # the HUD runs on in the pause
		return
	_turned += delta * lerpf(idle_speed, full_speed, _governor.strain())
	_wheel.frame = int(_turned) % _wheel.hframes
	_spark_left -= delta
	_sparks.visible = _spark_left > 0.0
	_wheel.modulate = hot if _sparks.visible else Color.WHITE
