class_name BrassPin
extends Sprite2D
## What is left of a bullet when the copy is beaten: it drops, bounces once, rolls on a bit
## and fades. Spawned by DuelEnd where every bullet hung in the air.

const DROP: float = 9.0
const ROLL: Vector2 = Vector2(6, 26)
const LIE_TIME: float = 2.4


func drop(at: Vector2) -> void:
	global_position = at
	rotation = randf() * TAU
	var floor_y: float = position.y + DROP
	var way: float = randf_range(ROLL.x, ROLL.y) * (1.0 if randf() < 0.5 else -1.0)
	var fall: float = randf_range(0.22, 0.34)
	var tween := create_tween()
	tween.tween_property(self, ^"position:y", floor_y, fall).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(self, ^"position:y", floor_y - 5.0, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, ^"position:y", floor_y, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(self, ^"position:x", position.x + way, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, ^"rotation", rotation + way * 0.35, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_interval(LIE_TIME + randf())
	tween.tween_property(self, ^"modulate:a", 0.0, 0.6)
	tween.tween_callback(queue_free)
