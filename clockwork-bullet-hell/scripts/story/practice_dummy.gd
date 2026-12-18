class_name PracticeDummy
extends CharacterBody2D
## Practice automaton in the flashback: takes any number of hits and wobbles.
## A CharacterBody2D because bullets don't notice static bodies.

signal struck

## Winds the watch by this much more per hit, so the lesson goes quickly.
@export var extra_wind: int = 2

var _tween: Tween

@onready var _body: Sprite2D = $Body


## Called by player bullets.
func take_hit(_amount: int) -> bool:
	AudioManager.play(&"hit_enemy")
	GameState.report_damage(extra_wind)
	if _tween:
		_tween.kill()
	_body.modulate = Fx.hit_flash_color()
	_body.rotation = 0.25 * (1.0 if randf() < 0.5 else -1.0)
	_tween = create_tween()
	_tween.tween_property(_body, ^"modulate", Color.WHITE, 0.08)
	_tween.tween_property(_body, ^"rotation", 0.0, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	struck.emit()
	return true
