class_name RocketHare
extends TimedEnemy
## Rocket Hare: a tin hare on rollers, after Fontana's rocket-driven rabbit. It hurries closer,
## stops and turns its tail (the Rocket) towards the player: that is the warning. The rocket
## fires one fan of bullets and its push throws the hare the other way, tumbling, for
## `charge_time` s starting at `charge_speed`. Then it lies on its back, wheels up, until
## `recover_time` is over. It comes in twos.

## The tail turns this fast to the player (radians per second).
const TAIL_TURN: float = 14.0
## Where the rocket sits: this far behind the middle.
const TAIL: float = 8.0
## Height of the tumble, px.
const HOP: float = 12.0
## It turns round at most this often while it walks, so it never flickers.
const TURN_PAUSE: float = 0.4

var _aim: float = 0.0
var _facing: float = 1.0
var _flight_left: float = 0.0
var _turn_left: float = 0.0

@onready var _rocket: Sprite2D = $Rocket


## Thrown back by its own shot.
func is_flying() -> bool:
	return _flight_left > 0.0


## On its back after a throw.
func is_down() -> bool:
	return phase == Phase.RECOVER and not is_flying()


## The push fades out evenly, so it flies `charge_speed * charge_time / 2` px.
func _move(player: Node2D) -> Vector2:
	if is_flying():
		var push: Vector2 = Vector2.LEFT.rotated(_aim) * data.charge_speed * (_flight_left / data.charge_time)
		velocity = push * TimeWarp.enemy_scale()  # at once, not by its acceleration
		return push
	return _steer(player) if phase == Phase.WAIT else Vector2.ZERO


func _on_windup() -> void:
	AudioManager.play(&"gear_click")


func _on_attack() -> void:
	emitter.fire_fan(_aim)
	_flight_left = data.charge_time
	AudioManager.play(&"dash")


func _update(delta: float, player: Node2D) -> void:
	_flight_left = maxf(_flight_left - delta, 0.0)
	if phase == Phase.WINDUP and not is_locked():
		_aim = emitter.aim_angle()
		var away: float = global_position.x - player.global_position.x
		if absf(away) > 2.0:
			_facing = signf(away)
	elif phase == Phase.WAIT:
		_turn_left -= delta
		if absf(velocity.x) > 15.0 and signf(velocity.x) != _facing and _turn_left <= 0.0:
			_facing = signf(velocity.x)
			_turn_left = TURN_PAUSE
	_place_rocket(delta)
	_body.position.y = 2.0 if is_down() else -HOP * sin(PI * _flight_left / data.charge_time)


## The tube trails behind while it walks, and points at the player from the warning on.
func _place_rocket(delta: float) -> void:
	var rest: float = PI if _facing > 0.0 else 0.0
	var aiming: bool = phase == Phase.WINDUP or is_flying()
	_rocket.rotation = rotate_toward(_rocket.rotation, _aim if aiming else rest, TAIL_TURN * delta)
	var tail := Vector2(-TAIL * _facing, 1.0)
	_rocket.position = Vector2.RIGHT.rotated(_aim) * TAIL + _body.position if is_flying() else tail
	_rocket.frame = 2 if is_flying() else (1 if _fuse_burns() else 0)
	_rocket.modulate = _body.modulate


## The fuse is lit during the whole warning and flickers once the aim is locked.
func _fuse_burns() -> bool:
	return phase == Phase.WINDUP and not (is_locked() and fmod(_timer, 0.06) < 0.03)


func _animation() -> StringName:
	if is_flying():
		return &"tumble"
	if phase == Phase.RECOVER:
		return &"down"
	return &"windup" if phase == Phase.WINDUP else super()


func _faces_left(_now: bool) -> bool:
	return _facing < 0.0
