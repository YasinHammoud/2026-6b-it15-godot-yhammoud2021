extends WatchAbility
## Mainspring Heart: the spring lets go and fires a ring of the player's own
## bullets. WatchData: `charges` = bullets in the ring, `strength` = damage
## per bullet, `radius` = bullet speed, `homing` = how hard each bullet curves
## toward the nearest enemy ahead of it. The Burst sprite grows and fades.

@export var bullet_scene: PackedScene
@export var burst_time: float = 0.35

var _time: float = 0.0

@onready var _burst: Sprite2D = $Burst


func activate(data: WatchData, _user: Node2D) -> void:
	var count: int = maxi(roundi(data.charges * strength), 1)
	var offset: float = randf() * TAU
	for i in count:
		var bullet: Bullet = bullet_scene.instantiate()
		var dir := Vector2.from_angle(offset + TAU * i / count)
		bullet.setup(global_position + dir * 8.0, dir * data.radius, roundi(data.strength))
		bullet.winds_watch = false  # the ring never winds its own spring
		bullet.homing = deg_to_rad(data.homing)
		get_tree().current_scene.add_child(bullet)


func _process(delta: float) -> void:
	_time += delta
	var t: float = clampf(_time / burst_time, 0.0, 1.0)
	_burst.scale = Vector2.ONE * (0.5 + t * 1.5)
	_burst.modulate.a = 1.0 - t
	if _time >= burst_time:
		queue_free()
