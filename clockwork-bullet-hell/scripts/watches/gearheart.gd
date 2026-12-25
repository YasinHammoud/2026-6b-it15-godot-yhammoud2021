extends WatchAbility
## Gearheart: the user's next `charges` magazines of shots pierce and deal `strength` times
## damage, but don't wind the watch. Shows a short burst sprite on the player, then frees itself.

var _time: float = 0.0
var _user: Node2D

@onready var _burst: Sprite2D = $Burst


func activate(data: WatchData, user: Node2D) -> void:
	_user = user
	var gun := user.get("gun") as Gun
	if gun:
		var most: int = data.charges * gun.data.magazine_size
		gun.charge_shots(maxi(roundi(most * strength), 1), data.strength, most)


func _process(delta: float) -> void:
	_time += delta
	if is_instance_valid(_user):
		global_position = _user.global_position
	_burst.scale = Vector2.ONE * (0.6 + _time * 2.0)
	_burst.modulate.a = 1.0 - _time / 0.4
	if _time >= 0.4:
		queue_free()
