class_name EggSpark
extends Bullet
## What the Moving Egg leaves behind: a bullet that lies still and burns out. In its last
## moment it is only an ember and hurts nobody any more.

const FPS: float = 9.0
## Burning weaker, and then harmless, when this many seconds are left.
const WEAK: float = 0.45
const EMBER: float = 0.12

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _shape: CollisionShape2D = $CollisionShape2D


func _process(_delta: float) -> void:
	if lifetime <= EMBER:
		_sprite.frame = 3
		_shape.set_deferred(&"disabled", true)
	elif lifetime <= WEAK:
		_sprite.frame = 2
	else:
		_sprite.frame = int(lifetime * FPS) % 2
