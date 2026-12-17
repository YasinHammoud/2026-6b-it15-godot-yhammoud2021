extends WatchAbility
## Vitruvian Gyro: a mini ornithopter takes off from the watch and circles the
## player, shooting at the nearest enemy. WatchData: `duration` = seconds it
## flies (times `strength`, so fittings make it stay longer), `radius` = orbit
## radius, `charges` = shots per second, `homing` = how hard its shots curve
## (degrees/s). Its shots never wind the spring. Spawned from its scene.

const RANGE: float = 320.0
const ORBIT_SPEED: float = 2.6
const SHOT_SPEED: float = 280.0
const FADE: float = 0.4

@export var bullet_scene: PackedScene

var _user: Node2D
var _data: WatchData
var _life: float = 0.0
var _angle: float = 0.0
var _shot_left: float = 0.3
var _flap: float = 0.0

@onready var _body: Sprite2D = $Body


func activate(data: WatchData, user: Node2D) -> void:
	_data = data
	_user = user
	_life = data.duration * strength
	_angle = randf() * TAU


func _process(delta: float) -> void:
	if _data == null or not is_instance_valid(_user):
		queue_free()
		return
	_life -= delta
	_angle += ORBIT_SPEED * delta
	global_position = _user.global_position + Vector2.from_angle(_angle) * _data.radius
	_flap += delta * 14.0
	_body.frame = int(_flap) % 2
	_body.modulate.a = clampf(_life / FADE, 0.0, 1.0)
	_shot_left -= delta
	if _shot_left <= 0.0 and _data.charges > 0:
		_shot_left = 1.0 / _data.charges
		_shoot()
	if _life <= 0.0:
		queue_free()


func _shoot() -> void:
	var target: Node2D = null
	var best: float = RANGE
	for enemy: Node2D in get_tree().get_nodes_in_group(&"enemies"):
		var dist: float = global_position.distance_to(enemy.global_position)
		if dist < best and enemy.is_visible_in_tree():
			best = dist
			target = enemy
	if target == null:
		return
	var bullet: Bullet = bullet_scene.instantiate()
	var dir: Vector2 = global_position.direction_to(target.global_position)
	bullet.setup(global_position, dir * SHOT_SPEED, 1)
	bullet.winds_watch = false
	bullet.homing = deg_to_rad(_data.homing)
	get_tree().current_scene.add_child(bullet)
