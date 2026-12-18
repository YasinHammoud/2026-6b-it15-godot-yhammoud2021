@tool
class_name FloorTitleCard
extends CanvasLayer
## Placed in every stage: the floor's name and era line, faded in and out once when
## the floor is entered. The text is set on the placed instance and shows in the editor.

@export var floor_number: String = "FLOOR I":
	set(value):
		floor_number = value
		_update_text()
@export var floor_name: String = "THE MASTER'S WORKSHOP":
	set(value):
		floor_name = value
		_update_text()
@export_multiline var era_line: String = "":
	set(value):
		era_line = value
		_update_text()
## Opens this floor's page in the codex (a StoryEntry's `story_part`).
@export var story_part: StringName = &"floor_1"
## Seconds it stays fully shown.
@export var hold_time: float = 3.0


func _ready() -> void:
	_update_text()
	if Engine.is_editor_hint():
		return
	Unlocks.mark_seen(story_part)
	var card: Control = $Card
	card.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_interval(0.3)
	tween.tween_property(card, ^"modulate:a", 1.0, 0.5)
	tween.tween_interval(hold_time)
	tween.tween_property(card, ^"modulate:a", 0.0, 0.8)
	tween.tween_callback(hide)


func _update_text() -> void:
	if not has_node(^"Card"):
		return  # exports are set before the children exist
	$Card/Number.text = floor_number
	$Card/Name.text = floor_name
	$Card/Era.text = era_line
