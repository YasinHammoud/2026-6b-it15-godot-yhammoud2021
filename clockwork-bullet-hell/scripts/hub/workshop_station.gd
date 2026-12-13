class_name WorkshopStation
extends Area2D
## Something to use in the workshop (bench, watch rack, codex lectern).
## Stand next to it and press `interact` (E): emits `used`, the workshop opens
## the matching panel. The player's `Interactor` shows the prompt.

signal used

## Shown over the station, after the interact key.
@export var prompt: String = "Use"


func _ready() -> void:
	add_to_group(Interactor.GROUP)


func interact_prompt() -> String:
	return prompt


func interact(_player: Player) -> void:
	used.emit()
