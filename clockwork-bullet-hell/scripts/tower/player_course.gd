class_name PlayerCourse
extends RefCounted
## How the player moves and steers. A stick that turns steadily keeps its course all the time;
## a jump (another key, a flick of the stick, starting or stopping) is over once they keep to
## the new way: nobody means to stand still in the few frames between left and right.

## Jumps that are no turn (a turn is at most PI).
const START: float = 10.0
const STOP: float = 20.0

var velocity: Vector2 = Vector2.ZERO
var steer: Vector2 = Vector2.ZERO
## True in the frame in which a new course begins after a jump, `jump_time` seconds after the
## player left the old one. They were at `old_spot` then, moving with `old_velocity`.
var has_jumped: bool = false
var jump_time: float = 0.0
var old_spot: Vector2 = Vector2.ZERO
var old_velocity: Vector2 = Vector2.ZERO
## They jump like this all the time, so this jump says nothing. Either it repeats one of the last
## two (circles with keys, zigzag, stop and go), after about the same time, or all three came so
## fast that one falls into every danger.
var is_in_rhythm: bool = false
## It repeats the very last one: going round in circles or from side to side.
var repeats_last: bool = false
var _rules: TrackingRules
## How they steered in the last `steady_time` seconds.
var _recent: Array[Vector2] = []
var _between: float = 0.0
var _is_steady: bool = false
var _spot: Vector2 = Vector2.ZERO
## How long they have been on this course.
var _kept: float = 0.0
## The last two jumps, the newest first: the turn, and how long the course before it was kept.
var _past: Array[Vector2] = []


func _init(rules: TrackingRules) -> void:
	_rules = rules


## A dash or a lunge is no course: the one before it stays.
func tick(delta: float, player: Player) -> void:
	has_jumped = false
	_is_steady = false
	_kept += delta
	if player.is_dashing() or player.is_lunging():
		_recent.clear()
		_between = 0.0
		return
	_recent.append(player.steer if player.steer.length() >= _rules.stand_share else Vector2.ZERO)
	var frames: int = ceili(_rules.steady_time / delta) + 1
	if _recent.size() > frames:
		_recent.pop_front()
	_is_steady = _recent.size() == frames and not _rules.is_jump(_recent[0], _recent[-1])
	if not _is_steady:
		_between += delta
		return
	if _between > 0.0 and _rules.is_turn(steer, _recent[-1]):
		has_jumped = true
		_follow_rhythm(_recent[-1])
		jump_time = _between
		old_spot = _spot
		old_velocity = velocity
	_between = 0.0
	velocity = player.velocity
	steer = _recent[-1]
	_spot = player.global_position


func is_steady() -> bool:
	return _is_steady


## Seconds since the last jump began.
func age() -> float:
	return _kept


func _follow_rhythm(new_steer: Vector2) -> void:
	var jump := Vector2(_turn_to(new_steer), _kept - _between)
	is_in_rhythm = (_past.any(_is_repeat.bind(jump)) or (_past.size() == 2
		and maxf(jump.y, maxf(_past[0].y, _past[1].y)) < _rules.restless_time))
	repeats_last = not _past.is_empty() and _is_repeat(_past[0], jump)
	_past.push_front(jump)
	_past.resize(mini(_past.size(), 2))
	_kept = _between


## In radians, or START and STOP.
func _turn_to(new_steer: Vector2) -> float:
	if steer == Vector2.ZERO:
		return START
	return steer.angle_to(new_steer) if new_steer != Vector2.ZERO else STOP


func _is_repeat(past: Vector2, jump: Vector2) -> bool:
	if absf(jump.y - past.y) > past.y * _rules.rhythm_share:
		return false
	if absf(jump.x) > PI or absf(past.x) > PI:
		return jump.x == past.x and jump.y <= _rules.rhythm_stand
	return absf(angle_difference(jump.x, past.x)) <= deg_to_rad(_rules.rhythm_degrees)
