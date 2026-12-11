extends WatchAbility
## Pocket Bellows: an expanding ring of steam that erases enemy bullets.
## The sprite is scaled so its width matches the current blast radius.

var _max_radius: float = 80.0
var _duration: float = 0.3
var _time: float = 0.0

@onready var _sprite: Sprite2D = $Sprite2D


func activate(data: WatchData, _user: Node2D) -> void:
	_max_radius = data.radius * strength
	_duration = maxf(data.duration, 0.05)


func _process(delta: float) -> void:
	_time += delta
	var t: float = clampf(_time / _duration, 0.0, 1.0)
	var radius: float = _max_radius * t
	_clear_bullets(radius)
	var width: float = maxf(_sprite.texture.get_width(), 1)
	_sprite.scale = Vector2.ONE * (radius * 2.0 / width)
	_sprite.modulate.a = 1.0 - t
	if _time >= _duration:
		queue_free()


func _clear_bullets(radius: float) -> void:
	for bullet: Node2D in get_tree().get_nodes_in_group("enemy_bullets"):
		if global_position.distance_to(bullet.global_position) <= radius:
			bullet.queue_free()
