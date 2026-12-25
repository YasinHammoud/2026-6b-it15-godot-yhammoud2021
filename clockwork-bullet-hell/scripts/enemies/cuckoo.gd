class_name Cuckoo
extends TimedEnemy
## Cuckoo: a clock house. The bird pops out (wind-up), fires one fast aimed shot,
## then hides again. While hidden, bullets fly through it.
## Overwound: as the first bird fires, a second one pops out of the roof and aims again.

var _second_left: float = 0.0

@onready var _bird: Sprite2D = $Bird
@onready var _second_bird: Sprite2D = get_node_or_null(^"SecondBird")


## Hidden in its house: the hit is ignored and the bullet flies on.
func take_hit(amount: int) -> bool:
	if phase == Phase.WAIT and _second_left <= 0.0:
		return false
	return super(amount)


func _on_wait() -> void:
	_bird.visible = false


func _on_windup() -> void:
	_bird.visible = true


func _on_attack() -> void:
	emitter.perform(BulletEmitter.Pattern.FAN)  # fan_count 1 = one aimed shot
	if overwound:
		_second_left = OverwindData.shared().second_bird_time
		_second_bird.show()


func _update(delta: float, _player: Node2D) -> void:
	if _second_left <= 0.0:
		return
	_second_left -= delta
	if _second_left <= 0.0:
		emitter.perform(BulletEmitter.Pattern.FAN)
		_second_bird.hide()
