class_name Pickup
extends Area2D
## Something lying on the floor. With `press_to_take` the player stands on it and
## presses `interact` (E, through the player's `Interactor`); without it (cogs)
## touching it collects it. It bobs, blinks before it vanishes, and stays if the
## player can't use it (e.g. a tick refill at full health).

@export var data: PickupData
## Taken with the interact key instead of by touch.
@export var press_to_take: bool = true
## Seconds before it disappears (0 = never).
@export var lifetime: float = 12.0
## Flies to the player once it is this close (0 = never). Used by cogs.
@export var magnet_range: float = 0.0
@export var magnet_speed: float = 220.0

var _time: float = 0.0

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	add_to_group(&"pickups")
	if press_to_take:
		add_to_group(Interactor.GROUP)


## Flies to the player from anywhere and no longer vanishes (cogs after a room clear).
func fly_to_player() -> void:
	magnet_range = INF
	magnet_speed = maxf(magnet_speed, 360.0)
	lifetime = 0.0
	_sprite.visible = true


func interact_prompt() -> String:
	return tr("Take %s") % tr(data.display_name) if data else ""


func interact(player: Player) -> void:
	if player.apply_pickup(data):
		queue_free()
	else:
		AudioManager.play(&"menu_click")  # no use right now (e.g. full health)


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
	if press_to_take:
		return
	for body in get_overlapping_bodies():
		if body.has_method("apply_pickup") and body.apply_pickup(data):
			queue_free()
			return