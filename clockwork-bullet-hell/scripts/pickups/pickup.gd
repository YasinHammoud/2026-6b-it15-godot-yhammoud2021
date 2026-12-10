class_name Pickup
extends Area2D
## Something lying on the floor that the player collects by touching it.
## It bobs, blinks before it vanishes, and stays if the player can't use it
## (e.g. a tick refill at full health).

@export var data: PickupData
## Seconds before it disappears (0 = never).
@export var lifetime: float = 12.0
## Flies to the player once it is this close (0 = never). Used by cogs.
@export var magnet_range: float = 0.0
@export var magnet_speed: float = 220.0

var _time: float = 0.0

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	add_to_group(&"pickups")


func _physics_process(delta: float) -> void:
	_time += delta
	_sprite.position.y = sin(_time * 4.0) * 2.0
	if lifetime > 0.0:
		var left: float = lifetime - _time
		_sprite.visible = left > 3.0 or int(_time * 8.0) % 2 == 0
		if left <= 0.0:
			queue_free()
			return
	if magnet_range > 0.0:
		var player := get_tree().get_first_node_in_group(&"player") as Node2D
		if player and player.visible and global_position.distance_to(player.global_position) < magnet_range:
			global_position = global_position.move_toward(player.global_position, magnet_speed * delta)
	for body in get_overlapping_bodies():
		if body.has_method("apply_pickup") and body.apply_pickup(data):
			queue_free()
			return