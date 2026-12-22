class_name MuzzleFlash
extends Sprite2D
## The short flash at the gun's muzzle; flash() plays its frames once. Off with "reduce flashes".

@export var fps: float = 40.0

var _t: float = 0.0


func _ready() -> void:
	set_process(false)


func flash() -> void:
	if Fx.reduce_flashes:
		return
	_t = 0.0
	frame = 0
	flip_v = randf() < 0.5
	show()
	set_process(true)


func _process(delta: float) -> void:
	_t += delta * fps
	if int(_t) >= hframes:
		hide()
		set_process(false)
	else:
		frame = int(_t)
