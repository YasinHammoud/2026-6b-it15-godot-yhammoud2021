class_name Door
extends StaticBody2D
## Exit door. Locked (solid) until open() is called; then the player can walk through.

signal entered

@export var open_texture: Texture2D
@export var locked_texture: Texture2D

var is_open: bool = false

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _blocker: CollisionShape2D = $CollisionShape2D
@onready var _trigger: Area2D = $Trigger


func _ready() -> void:
	_sprite.texture = locked_texture
	_trigger.body_entered.connect(_on_trigger_body_entered)


func open() -> void:
	if is_open:
		return
	is_open = true
	_sprite.texture = open_texture
	_blocker.set_deferred("disabled", true)
	AudioManager.play(&"door_open", -2.0)


func _on_trigger_body_entered(body: Node2D) -> void:
	if is_open and body.is_in_group("player"):
		entered.emit()
