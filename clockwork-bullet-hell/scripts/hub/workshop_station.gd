class_name WorkshopStation
extends Area2D
## Something to use in the workshop (bench, watch rack, codex lectern).
## Stand next to it and press `interact` (E): emits `used`, the workshop opens
## the matching panel. The prompt label shows while the player is close.

signal used

## Shown over the station, after the interact key.
@export var prompt: String = "Use"

var _near: bool = false

@onready var _label: Label = $Prompt


func _ready() -> void:
	_label.hide()
	body_entered.connect(_on_body.bind(true))
	body_exited.connect(_on_body.bind(false))


func _unhandled_input(event: InputEvent) -> void:
	if _near and event.is_action_pressed(&"interact"):
		get_viewport().set_input_as_handled()
		used.emit()


func _on_body(body: Node2D, entered: bool) -> void:
	if not body is Player:
		return
	_near = entered
	_label.text = "[%s] %s" % [Settings.event_label(Settings.primary_event(&"interact")), prompt]
	_label.visible = entered
