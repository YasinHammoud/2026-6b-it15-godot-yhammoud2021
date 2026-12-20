extends WatchAbility
## Runaway Gear: a big gear thrown where the player aims. It bounces off walls and cover,
## slows down as it rolls, grinds up enemy bullets and hurts every enemy it rolls through.
## After `CATCH_AFTER` s the player can walk into it to catch it: it ends and gives back
## `CATCH_REFUND` of the spring. WatchData: `radius` = the gear's size, `duration` = seconds
## it rolls and `strength` = damage per touch (both times the fittings' power), `charges` =
## start speed (it slows to half).

const CATCH_AFTER: float = 0.75
const CATCH_REFUND: float = 0.4
## The same enemy is hurt at most this often.
const HIT_EVERY: float = 0.25
const FALL_TIME: float = 0.35
const SPIN: float = 0.09  # radians per px rolled

@export var enemy_reach: float = 10.0
@export var catch_reach: float = 8.0
@export var grind_effect: PackedScene

var _user: Player
var _radius: float = 14.0
var _life: float = 0.0
var _left: float = 0.0
var _speed: float = 240.0
var _damage: int = 4
var _velocity: Vector2
var _since: float = 0.0
var _fall: float = -1.0
var _last_hit: Dictionary = {}

@onready var _body: CharacterBody2D = $Body
@onready var _sprite: Sprite2D = $Body/Sprite


func activate(data: WatchData, user: Node2D) -> void:
	_user = user as Player
	_radius = data.radius
	_life = data.duration * strength
	_left = _life
	_speed = float(data.charges)
	_damage = maxi(roundi(data.strength * strength), 1)
	var dir := Vector2.RIGHT
	if _user:
		var to_aim: Vector2 = _user.aim.point() - _user.global_position
		if to_aim.length() > 1.0:
			dir = to_aim.normalized()
	_velocity = dir * _speed
	_body.position = dir * 12.0
	AudioManager.play(&"gear_click")


func _physics_process(delta: float) -> void:
	if _fall >= 0.0:
		_fall_over(delta)
		return
	_since += delta
	_left -= delta
	var speed: float = _speed * lerpf(0.5, 1.0, clampf(_left / _life, 0.0, 1.0))
	_velocity = _velocity.normalized() * speed
	var hit := _body.move_and_collide(_velocity * delta)
	if hit:
		_velocity = _velocity.bounce(hit.get_normal())
		_spark(hit.get_position())
		AudioManager.play(&"bench_hammer", -8.0)
	_sprite.rotation += speed * delta * SPIN * (1.0 if _velocity.x >= 0.0 else -1.0)
	_grind(delta)
	if _try_catch():
		return
	if _left <= 0.0:
		_fall = 0.0


func _grind(delta: float) -> void:
	var at: Vector2 = _body.global_position
	for bullet: Node2D in get_tree().get_nodes_in_group(&"enemy_bullets"):
		if not bullet.is_queued_for_deletion() and at.distance_to(bullet.global_position) <= _radius:
			bullet.queue_free()
			_spark(bullet.global_position)
	for key in _last_hit.keys():
		_last_hit[key] -= delta
	for enemy: Node in get_tree().get_nodes_in_group(&"enemies"):
		if not enemy.has_method(&"take_hit") or _last_hit.get(enemy, 0.0) > 0.0:
			continue
		if at.distance_to((enemy as Node2D).global_position) <= _radius + enemy_reach:
			_last_hit[enemy] = HIT_EVERY
			enemy.take_hit(_damage)


func _try_catch() -> bool:
	if _since < CATCH_AFTER or not is_instance_valid(_user) or not _user.visible:
		return false
	if _user.global_position.distance_to(_body.global_position) > _radius + catch_reach:
		return false
	_user.watch_slot.refund(CATCH_REFUND)
	Fx.spawn(self, Fx.PICKUP_FLASH, _body.global_position)
	AudioManager.play(&"watch_wind")
	queue_free()
	return true


## Out of speed: it wobbles and falls flat, then it is gone.
func _fall_over(delta: float) -> void:
	_fall += delta
	var share: float = clampf(_fall / FALL_TIME, 0.0, 1.0)
	_sprite.scale = Vector2(1.0, 1.0 - 0.5 * share)
	_sprite.modulate.a = 1.0 - share
	if _fall >= FALL_TIME:
		queue_free()


func _spark(at: Vector2) -> void:
	if grind_effect == null:
		return
	var effect: Node2D = grind_effect.instantiate()
	effect.global_position = at
	get_tree().current_scene.add_child.call_deferred(effect)
