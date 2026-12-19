class_name GearSpot
extends Area2D
## The open chest of the beaten copy: `interact` (E) takes the missing gear, once.

signal taken(player: Player)

var _used: bool = false


func _ready() -> void:
	monitoring = false
	add_to_group(Interactor.GROUP)


func interact_prompt() -> String:
	return "" if _used else "Take the gear"


func interact(player: Player) -> void:
	_used = true
	taken.emit(player)
