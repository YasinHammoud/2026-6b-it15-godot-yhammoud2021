class_name MiniBossCard
extends Control
## A miniboss's short entrance on the HUD: the lamps dim and its name flashes up. The
## player can already move; the miniboss itself waits (MiniBoss.wake_time).

@onready var _dark: ColorRect = $Dark
@onready var _name: Label = $Name


func play(title: String, seconds: float) -> void:
	_name.text = title
	_dark.modulate.a = 0.0
	_name.modulate.a = 0.0
	show()
	var tween := create_tween()
	tween.tween_property(_dark, ^"modulate:a", 1.0, seconds * 0.15)
	tween.parallel().tween_property(_name, ^"modulate:a", 1.0, seconds * 0.1).set_delay(seconds * 0.15)
	tween.tween_interval(seconds * 0.45)
	tween.tween_property(_dark, ^"modulate:a", 0.0, seconds * 0.3)
	tween.parallel().tween_property(_name, ^"modulate:a", 0.0, seconds * 0.3)
	tween.tween_callback(hide)
