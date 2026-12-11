@tool
class_name FittingPickup
extends Area2D
## A watch fitting on the floor: placed in a room (set `fitting` in the Inspector,
## the icon follows live) or dropped by a swap. Touching it fits it to the worn
## watch; if that slot was full, the old fitting stays here instead. It never
## vanishes, and after a swap it waits until the player has stepped off it.

## Emitted when the player fits it (treasure offers remove the other choice).
signal taken(pickup: FittingPickup)

@export var fitting: FittingData:
	set(value):
		fitting = value
		_refresh()

var _time: float = 0.0
var _wait: bool = false

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _name: Label = $Name


func _ready() -> void:
	_refresh()


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_time += delta
	_sprite.position.y = sin(_time * 4.0) * 2.0
	if fitting == null or _time < 0.2:
		return
	var player: Player = null
	for body in get_overlapping_bodies():
		if body is Player:
			player = body
	_name.visible = player != null
	if player == null:
		_wait = false
	elif not _wait:
		_take(player)


func _take(player: Player) -> void:
	_wait = true
	if not player.fittings.can_fit(fitting):
		player.fittings.fit(fitting)  # refused: the HUD says why
		return
	var old: FittingData = player.fittings.fit(fitting)
	AudioManager.play(&"pickup")
	Fx.spawn(self, Fx.PICKUP_FLASH, global_position)
	taken.emit(self)
	if old:
		fitting = old  # the swapped-out fitting stays on this spot
	else:
		queue_free()


func _refresh() -> void:
	if not is_node_ready():
		return
	_sprite.texture = fitting.icon if fitting else null
	_name.text = fitting.display_name if fitting else "?"
