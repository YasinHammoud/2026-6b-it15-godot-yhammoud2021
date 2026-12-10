class_name RestBench
extends Area2D
## A watchmaker's bench placed in a rest room. Touching it once rewinds the
## wristwatch by `heal_ticks`. At full health it waits for later.

@export var heal_ticks: int = 4
@export var used_texture: Texture2D

var used: bool = false

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _label: Label = $Label


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	var player := body as Player
	if player == null or used:
		return
	if player.health.hp >= player.health.max_hp:
		_label.text = "Your watch is fully wound"
		return
	used = true
	player.health.heal(heal_ticks)
	_sprite.texture = used_texture
	_label.text = "+%d ticks" % heal_ticks
	AudioManager.play(&"pickup")
	Fx.spawn(self, Fx.PICKUP_FLASH, player.global_position)
