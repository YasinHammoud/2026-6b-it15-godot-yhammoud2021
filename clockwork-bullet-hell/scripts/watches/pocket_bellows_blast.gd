extends WatchAbility
## Pocket Bellows: an expanding ring of steam that erases enemy bullets.

var _max_radius: float = 80.0
var _duration: float = 0.3
var _time: float = 0.0


func activate(data: WatchData) -> void:
	_max_radius = data.radius
	_duration = maxf(data.duration, 0.05)


func _process(delta: float) -> void:
	_time += delta
	_clear_bullets(_current_radius())
	queue_redraw()
	if _time >= _duration:
		queue_free()


func _current_radius() -> float:
	return _max_radius * clampf(_time / _duration, 0.0, 1.0)


func _clear_bullets(radius: float) -> void:
	for bullet: Node2D in get_tree().get_nodes_in_group("enemy_bullets"):
		if global_position.distance_to(bullet.global_position) <= radius:
			bullet.queue_free()


func _draw() -> void:
	var t: float = clampf(_time / _duration, 0.0, 1.0)
	var radius: float = _current_radius()
	draw_circle(Vector2.ZERO, radius, Color(0.92, 0.9, 0.85, 0.3 * (1.0 - t)))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, Color(0.95, 0.8, 0.5, 1.0 - t), 2.0)
