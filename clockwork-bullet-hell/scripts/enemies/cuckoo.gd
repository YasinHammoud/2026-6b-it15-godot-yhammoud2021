class_name Cuckoo
extends TimedEnemy
## Cuckoo: a clock house. The bird pops out (wind-up), fires one fast aimed shot,
## then hides again. While hidden, bullets fly through it.

@onready var _bird: Sprite2D = $Bird


## Hidden in its house: the hit is ignored and the bullet flies on.
func take_hit(amount: int) -> bool:
	if phase == Phase.WAIT:
		return false
	return super(amount)


func _on_wait() -> void:
	_bird.visible = false


func _on_windup() -> void:
	_bird.visible = true


func _on_attack() -> void:
	emitter.perform(BulletEmitter.Pattern.FAN)  # fan_count 1 = one aimed shot
