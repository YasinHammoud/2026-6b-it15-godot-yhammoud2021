class_name StageLift
extends Area2D
## The way out of a boss room, placed under the room's `Props` as `Lift`.
## Shown in the editor, hidden in game until the Stage calls `open()` after the
## boss dies. Stand on it and press `interact` (E): emits `used` once.

signal used

## Shown over the lift, after the interact key.
@export var prompt: String = "Ride the lift"
## Replaces the room's minimap icon once the lift is open.
@export var map_icon: Texture2D

var is_open: bool = false
var _used: bool = false


func _ready() -> void:
	hide()
	monitoring = false
	add_to_group(Interactor.GROUP)


func open() -> void:
	if is_open:
		return
	is_open = true
	show()
	set_deferred(&"monitoring", true)


func interact_prompt() -> String:
	return prompt if is_open and not _used else ""


func interact(_player: Player) -> void:
	_used = true
	used.emit()
