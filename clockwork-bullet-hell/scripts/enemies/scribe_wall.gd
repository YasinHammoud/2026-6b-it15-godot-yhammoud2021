class_name ScribeWall
extends RefCounted
## One line of bullets a Clock Scribe writes: it appears one by one around `centre`, hangs
## still for HOLD_TIME, then flies in direction `aim` as one wall with a gap.

## Bullets left out of the line: the way through.
const GAP: int = 2
## Pause between the last bullet and the launch.
const HOLD_TIME: float = 0.35

var centre: Vector2
var aim: float
## Which end it starts at (1 or -1) and the first bullet left out.
var side: float
var gap_at: int
## Bullets are never written closer than this to `avoid` (0 = anywhere).
var nearest: float = 0.0
var avoid: Node2D
var is_done: bool = false

var _emitter: BulletEmitter
var _attack: AttackData
var _wait: float
var _next: int = 0
var _line: Array[Bullet] = []


func _init(emitter: BulletEmitter, at: Vector2, direction: float, from_side: float, gap: int, delay: float = 0.0) -> void:
	_emitter = emitter
	_attack = emitter.attack
	centre = at
	aim = direction
	side = from_side
	gap_at = gap
	_wait = delay


## Any gap that leaves bullets at both ends.
static func roll_gap(attack: AttackData) -> int:
	return randi_range(2, maxi(attack.row_bullets - GAP - 2, 2))


func tick(delta: float) -> void:
	_wait -= delta
	while _wait <= 0.0 and not is_done:
		if _next >= _attack.row_bullets:
			_launch()
			return
		if _next < gap_at or _next >= gap_at + GAP:
			_write(point(_next))
		_next += 1
		_wait += _attack.repeat_interval if _next < _attack.row_bullets else HOLD_TIME


## Where bullet `i` of the line is written.
func point(i: int) -> Vector2:
	var offset: float = (i - (_attack.row_bullets - 1) / 2.0) * _attack.row_spacing * side
	return centre + Vector2.from_angle(aim).orthogonal() * offset


## Where the pen writes now.
func pen_point() -> Vector2:
	return point(clampi(_next, 0, _attack.row_bullets - 1))


## The unfinished line goes away.
func erase() -> void:
	is_done = true
	for bullet in _written():
		bullet.queue_free()
	_line.clear()


func _write(at: Vector2) -> void:
	if is_instance_valid(avoid) and avoid.global_position.distance_to(at) < nearest:
		return
	_line.append(_emitter.fire(aim, at, 0.0))


func _launch() -> void:
	is_done = true
	for bullet in _written():
		bullet.setup(bullet.global_position, Vector2.from_angle(aim) * _attack.bullet_speed, _attack.bullet_damage)
	_line.clear()


## The line's bullets that still exist (a watch may have cleared some).
func _written() -> Array[Bullet]:
	var left: Array[Bullet] = []
	for bullet: Variant in _line:
		if is_instance_valid(bullet):
			left.append(bullet)
	return left
