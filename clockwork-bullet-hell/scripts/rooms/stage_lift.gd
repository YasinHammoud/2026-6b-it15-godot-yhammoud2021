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
var _near: bool = false

@onready var _label: Label = $Prompt


func _ready() -> void:
	hide()
	monitoring = false
	_label.hide()
	body_entered.connect(_on_body.bind(true))
	body_exited.connect(_on_body.bind(false))


func open() -> void:
	if is_open:
		return
	is_open = true
	show()
	set_deferred(&"monitoring", true)


func _unhandled_input(event: InputEvent) -> void:
	if is_open and _near and event.is_action_pressed(&"interact"):
		get_viewport().set_input_as_handled()
		_near = false
		_label.hide()
		used.emit()


func _on_body(body: Node2D, entered: bool) -> void:
	if not body is Player:
		return
	_near = entered
	_label.text = "[%s] %s" % [Settings.event_label(Settings.primary_event(&"interact")), prompt]
	_label.visible = entered
