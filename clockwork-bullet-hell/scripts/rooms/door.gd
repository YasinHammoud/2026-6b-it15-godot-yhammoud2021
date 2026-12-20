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


## `animate`: squash and glow (a room just cleared), not for rooms that start open.
func open(animate: bool = false) -> void:
	if is_open:
		return
	is_open = true
	_sprite.texture = open_texture
	_blocker.set_deferred("disabled", true)
	AudioManager.play(&"door_open", -2.0)
	if animate and is_visible_in_tree():
		_show_opening()


## Shuts it again (the bell room's waves).
func close() -> void:
	if not is_open:
		return
	is_open = false
	_sprite.texture = locked_texture
	_blocker.set_deferred("disabled", false)


## A short squash and glow so an opening door is easy to spot.
func _show_opening() -> void:
	Fx.spawn(self, Fx.PICKUP_FLASH, global_position)
	_sprite.scale = Vector2(1.3, 0.6)
	_sprite.modulate = Fx.hit_flash_color()
	var tween := create_tween().set_parallel()
	tween.tween_property(_sprite, ^"scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(_sprite, ^"modulate", Color.WHITE, 0.4)


func _on_trigger_body_entered(body: Node2D) -> void:
	if is_open and body.is_in_group("player"):
		entered.emit.call_deferred()  # listeners may change scene or free bodies; not inside a physics callback
