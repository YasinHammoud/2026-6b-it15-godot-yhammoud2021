class_name WaterBearer
extends TimedEnemy
## Water Bearer: after al-Jazari's serving figures. It tips its jar (wind-up), locks its aim
## and pours `fan_count` streams at once: `repeat_count` slow drops each, one behind the
## other, so the streams stand in the room as long lines you walk between.

## How far the jar tips over while it pours (radians).
const TIP: float = 1.9

var _aim: float = 0.0
var _drops_left: int = 0
var _drop_timer: float = 0.0
var _facing: float = 1.0
var _jar_x: float = 0.0

@onready var _jar: Sprite2D = $Jar


func _ready() -> void:
	super()
	_jar_x = _jar.position.x


func _process(delta: float) -> void:
	super(delta)
	(_body as Sprite2D).flip_h = _facing < 0.0
	_jar.modulate = _body.modulate


func _move(player: Node2D) -> Vector2:
	return _steer(player) if phase == Phase.WAIT else Vector2.ZERO


func _on_attack() -> void:
	_drops_left = data.attack.repeat_count
	_drop_timer = 0.0


func _update(delta: float, player: Node2D) -> void:
	if phase != Phase.RECOVER:
		_facing = 1.0 if player.global_position.x >= global_position.x else -1.0
		if not is_locked():
			_aim = emitter.aim_angle()
	var pouring: bool = _drops_left > 0
	var tip: float = TIP if pouring else TIP * windup_progress()
	_jar.position.x = _jar_x * _facing
	_jar.flip_h = _facing < 0.0
	_jar.rotation = rotate_toward(_jar.rotation, tip * _facing, 8.0 * delta)
	if not pouring:
		return
	_drop_timer -= delta
	while _drop_timer <= 0.0 and _drops_left > 0:
		_drop_timer += data.attack.repeat_interval
		_pour()
		_drops_left -= 1


func _pour() -> void:
	var count: int = maxi(data.attack.fan_count, 1)
	var spread: float = deg_to_rad(data.attack.fan_spread_degrees)
	for i in count:
		var share: float = float(i) / (count - 1) - 0.5 if count > 1 else 0.0
		emitter.fire(_aim + spread * share, _jar.global_position)