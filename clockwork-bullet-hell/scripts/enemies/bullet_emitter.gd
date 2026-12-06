class_name BulletEmitter
extends Node2D
## Spawns bullet patterns: ring, aimed fan, and a timed two-armed spiral.

var bullet_scene: PackedScene
var speed: float = 90.0
var damage: int = 1

var _spiral_left: int = 0
var _spiral_angle: float = 0.0
var _spiral_step: float = 0.0
var _spiral_interval: float = 0.07
var _spiral_timer: float = 0.0


func configure(data: EnemyData) -> void:
	bullet_scene = data.bullet_scene
	speed = data.bullet_speed
	damage = data.bullet_damage


func fire(angle: float) -> void:
	var bullet: Bullet = bullet_scene.instantiate()
	bullet.setup(global_position, Vector2.RIGHT.rotated(angle) * speed, damage)
	get_tree().current_scene.add_child(bullet)


func ring(count: int, offset: float = 0.0) -> void:
	for i in count:
		fire(offset + TAU * i / count)


func fan(center: float, count: int, spread_degrees: float) -> void:
	if count <= 1:
		fire(center)
		return
	var spread: float = deg_to_rad(spread_degrees)
	for i in count:
		fire(center - spread / 2.0 + spread * i / (count - 1))


func start_spiral(shots: int, step_degrees: float, interval: float) -> void:
	_spiral_left = shots
	_spiral_angle = randf() * TAU
	_spiral_step = deg_to_rad(step_degrees)
	_spiral_interval = interval
	_spiral_timer = 0.0


func _process(delta: float) -> void:
	if _spiral_left <= 0:
		return
	_spiral_timer -= delta
	while _spiral_timer <= 0.0 and _spiral_left > 0:
		_spiral_timer += _spiral_interval
		fire(_spiral_angle)
		fire(_spiral_angle + PI)
		_spiral_angle += _spiral_step
		_spiral_left -= 1
