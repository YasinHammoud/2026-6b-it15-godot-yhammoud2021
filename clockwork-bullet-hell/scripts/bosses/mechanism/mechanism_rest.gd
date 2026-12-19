class_name MechanismRest
extends MechanismAttack
## The short rest between two attacks of the Master Mechanism (the clock hands go on).

var seconds: float = 1.0


func is_busy() -> bool:
	return seconds > 0.0


func tick(delta: float, _player: Player) -> void:
	seconds -= delta
