extends Sprite2D
## One-shot effect: plays the frames of its sheet once, then frees itself.

@export var fps: float = 30.0

var _t: float = 0.0


func _process(delta: float) -> void:
	_t += delta * fps
	if int(_t) >= hframes:
		queue_free()
	else:
		frame = int(_t)
