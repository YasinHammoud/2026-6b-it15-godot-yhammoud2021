extends Sprite2D
## One-shot effect: grows and fades, then frees itself.

@export var time: float = 0.3
@export var start_scale: float = 0.6
@export var end_scale: float = 1.6

var _t: float = 0.0


func _ready() -> void:
	scale = Vector2.ONE * start_scale


func _process(delta: float) -> void:
	_t += delta
	var k: float = clampf(_t / time, 0.0, 1.0)
	scale = Vector2.ONE * lerpf(start_scale, end_scale, k)
	modulate.a = 1.0 - k
	if k >= 1.0:
		queue_free()