class_name GearSpot
extends Area2D
## A spot of the missing gear, used once with `interact` (E): the open chest of the beaten
## copy, and the unfinished watch behind the dial.

signal taken(player: Player)

@export var prompt: String = "Take the gear"
@export var prompt_offset: Vector2 = Vector2(0, -26)

var _used: bool = false


func _ready() -> void:
	monitoring = false
	add_to_group(Interactor.GROUP)


func interact_prompt() -> String:
	return "" if _used else prompt


## Below the words in the watch's lid.
func interact_offset() -> Vector2:
	return prompt_offset


func interact(player: Player) -> void:
	_used = true
	taken.emit(player)
