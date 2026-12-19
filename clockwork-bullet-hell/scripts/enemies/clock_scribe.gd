class_name ClockScribe
extends TimedEnemy
## Clock Scribe: the scribe of al-Jazari's elephant clock. Its pen writes a line of
## `row_bullets` bullets across the way to the player, one by one, leaving a gap of `GAP`
## bullets. The line hangs still for a moment, then flies at the player as one wall.

## The line is written this far in front of the scribe.
const LINE_DISTANCE: float = 46.0
## Bullets left out of the line: the way through.
const GAP: int = 2
## Pause between the last bullet and the launch.
const HOLD_TIME: float = 0.35
const PEN_TURN: float = 9.0

var _aim: float = 0.0
var _next: int = -1
var _gap_at: int = 0
var _side: float = 1.0
var _write_timer: float = 0.0
var _line: Array[Bullet] = []

@onready var _pen: Sprite2D = $Pen


## A scribe that falls (or leaves) before the launch takes its unfinished line with it.
func _exit_tree() -> void:
	for bullet in _written():
		bullet.queue_free()
	_line.clear()


func _move(player: Node2D) -> Vector2:
	return _steer(player) if phase == Phase.WAIT else Vector2.ZERO


func _on_windup() -> void:
	_side = 1.0 if randf() < 0.5 else -1.0


func _on_attack() -> void:
	_next = 0
	_write_timer = 0.0
	_gap_at = randi_range(2, maxi(data.attack.row_bullets - GAP - 2, 2))


func _update(delta: float, _player: Node2D) -> void:
	if phase != Phase.RECOVER and not is_locked():
		_aim = emitter.aim_angle()
	var spot: int = clampi(_next, 0, data.attack.row_bullets - 1)
	var pen_angle: float = global_position.angle_to_point(_point(spot)) if phase != Phase.WAIT else _aim
	_pen.rotation = rotate_toward(_pen.rotation, pen_angle, PEN_TURN * delta)
	if _next < 0:
		return
	_write_timer -= delta
	while _write_timer <= 0.0 and _next >= 0:
		if _next >= data.attack.row_bullets:
			_launch()
			return
		if _next < _gap_at or _next >= _gap_at + GAP:
			_line.append(emitter.fire(_aim, _point(_next), 0.0))
		_next += 1
		_write_timer += data.attack.repeat_interval if _next < data.attack.row_bullets else HOLD_TIME


## Where bullet `i` of the line is written.
func _point(i: int) -> Vector2:
	var forward: Vector2 = Vector2.RIGHT.rotated(_aim)
	var offset: float = (i - (data.attack.row_bullets - 1) / 2.0) * data.attack.row_spacing * _side
	return global_position + forward * LINE_DISTANCE + forward.orthogonal() * offset


func _launch() -> void:
	_next = -1
	for bullet in _written():
		bullet.setup(bullet.global_position, Vector2.RIGHT.rotated(_aim) * data.attack.bullet_speed, data.attack.bullet_damage)
	_line.clear()


## The line's bullets that still exist (a watch may have cleared some).
func _written() -> Array[Bullet]:
	var left: Array[Bullet] = []
	for bullet: Variant in _line:
		if is_instance_valid(bullet):
			left.append(bullet)
	return left