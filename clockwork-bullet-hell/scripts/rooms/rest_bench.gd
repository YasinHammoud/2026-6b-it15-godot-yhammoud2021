class_name RestBench
extends Area2D
## A watchmaker's bench placed in a rest room. `interact` (E) next to it once
## rewinds the wristwatch by `heal_ticks`. At full health it waits for later.

@export var heal_ticks: int = 4
@export var used_texture: Texture2D

var used: bool = false

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _label: Label = $Label


func _ready() -> void:
	add_to_group(Interactor.GROUP)


## The language was switched: texts put together in code are built again.
func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_show_used()


func interact_prompt() -> String:
	return "" if used else "Rest"


func interact_offset() -> Vector2:
	return Vector2(0, -42)  # above the bench's own label


func interact(player: Player) -> void:
	if used:
		return
	if player.health.hp >= player.health.max_hp:
		_label.text = "Your watch is fully wound"
		return
	used = true
	player.health.heal(heal_ticks)
	_sprite.texture = used_texture
	_show_used()
	AudioManager.play(&"pickup")
	Fx.spawn(self, Fx.PICKUP_FLASH, player.global_position)


func _show_used() -> void:
	if used:
		_label.text = tr("+%d ticks") % heal_ticks
