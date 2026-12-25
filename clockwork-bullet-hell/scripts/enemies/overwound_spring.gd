class_name OverwoundSpring
extends Sprite2D
## The broken spring that sticks out of an overwound enemy: it wobbles, and the enemy trembles.

const SHAKES: float = 22.0

var _time: float = 0.0

@onready var _body := get_node_or_null(^"../../Body") as Sprite2D


func _ready() -> void:
	AudioManager.play(&"watch_wind")


func _process(delta: float) -> void:
	_time += delta * TimeWarp.enemy_scale()
	rotation = sin(_time * 9.0) * 0.12
	if _body:
		_body.offset.x = 0.5 if int(_time * SHAKES) % 2 == 0 else -0.5
