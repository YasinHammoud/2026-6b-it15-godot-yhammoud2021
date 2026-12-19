class_name CloneAfterimage
extends Sprite2D
## Left behind where the clone dashed off: flickers, then fires one fan at the player.

var _stats: CloneStats
var _shots: int = 3
var _left: float = 0.5


func setup(body: Sprite2D, stats: CloneStats, shots: int) -> void:
	_stats = stats
	_shots = shots
	_left = stats.image_delay
	frame = body.frame
	flip_h = body.flip_h
	global_position = body.global_position


func _process(delta: float) -> void:
	_left -= delta * TimeWarp.enemy_scale()
	modulate.a = 0.35 + 0.45 * absf(sin(_left * 18.0))
	if _left > 0.0:
		return
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player and player.visible:
		var center: float = global_position.angle_to_point(player.global_position)
		var spread: float = deg_to_rad(_stats.image_spread_degrees)
		for i in _shots:
			var angle: float = center + spread * (float(i) / maxi(_shots - 1, 1) - 0.5)
			CloneGun.spawn(self, CloneGun.BULLET, global_position, Vector2.from_angle(angle) * _stats.image_speed)
	queue_free()
