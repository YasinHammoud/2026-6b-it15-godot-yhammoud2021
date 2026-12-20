class_name BenchGear
extends Node2D
## A gear the Toolmaker threw: it flies straight into a wall, sticks there, shakes, and flies
## back the same way. It hurts the player it touches; shots pass over it. Falls apart with the boss.

enum Step { OUT, STUCK, BACK }

const GROUP: StringName = &"bench_gears"
const TOUCH_DISTANCE: float = 17.0
## How deep it bites into the wall: its middle stops this far in front of it.
const BITE: float = 7.0
const SHAKE_TIME: float = 0.45
const SPIN_FPS: float = 0.14  # frames per px flown

var step: Step = Step.OUT
var _home: Vector2 = Vector2.ZERO
var _way: Vector2 = Vector2.RIGHT
var _speed: float = 0.0
var _stick_time: float = 0.0
var _left: float = 0.0
var _rolled: float = 0.0
var _damage: int = 1

@onready var _sprite: Sprite2D = $Sprite


func _ready() -> void:
	add_to_group(GROUP)


func launch(from: Vector2, way: Vector2, phase: BossPhase) -> void:
	global_position = from
	_home = from
	_way = way
	_speed = phase.gear_speed
	_stick_time = phase.gear_stick_time
	_damage = phase.contact_damage


func _physics_process(delta: float) -> void:
	delta *= TimeWarp.enemy_scale()
	match step:
		Step.OUT:
			_fly(delta)
		Step.STUCK:
			_left -= delta
			_sprite.position.x = (1.0 if fmod(_left, 0.08) > 0.04 else -1.0) if _left < SHAKE_TIME else 0.0
			if _left <= 0.0:
				_sprite.position.x = 0.0
				step = Step.BACK
				AudioManager.play(&"gear_click")
		Step.BACK:
			_roll(-_speed * delta)
			global_position = global_position.move_toward(_home, _speed * delta)
			if global_position.is_equal_approx(_home):
				AudioManager.play(&"gear_click")
				queue_free()
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player and player.visible and global_position.distance_to(player.global_position) < TOUCH_DISTANCE:
		player.take_hit(_damage)


func _fly(delta: float) -> void:
	var motion: Vector2 = _way * _speed * delta
	var query := PhysicsRayQueryParameters2D.create(global_position, global_position + motion + _way * BITE, Bullet.WORLD_LAYER)
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		global_position += motion
		_roll(motion.length())
		return
	global_position = (hit.position as Vector2) - _way * BITE
	step = Step.STUCK
	_left = _stick_time
	AudioManager.play(&"shield_block")
	Fx.spawn(self, Fx.DASH_DUST, global_position)


func _roll(distance: float) -> void:
	_rolled += distance * SPIN_FPS
	_sprite.frame = posmod(int(_rolled), _sprite.hframes)


func fall_apart() -> void:
	Fx.spawn(self, Fx.DEATH_PUFF, global_position)
	queue_free()
