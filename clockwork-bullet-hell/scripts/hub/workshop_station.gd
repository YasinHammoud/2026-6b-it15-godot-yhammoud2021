class_name WorkshopStation
extends Area2D
## Something to use in the workshop (bench, watch rack, codex lectern).
## Stand next to it and press `interact` (E): emits `used`, the workshop opens
## the matching panel. The player's `Interactor` shows the prompt.

signal used

## Shown over the station, after the interact key.
@export var prompt: String = "Use"
## Where the prompt sits, from the middle of the station.
@export var prompt_offset: Vector2 = Vector2(0, -35)


func _ready() -> void:
	add_to_group(Interactor.GROUP)


func interact_prompt() -> String:
	return prompt


func interact_offset() -> Vector2:
	return prompt_offset


func interact(_player: Player) -> void:
	used.emit()
