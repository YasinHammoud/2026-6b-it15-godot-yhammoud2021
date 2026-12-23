class_name PlayerCourse
extends RefCounted
## How the player moves and steers. A stick that turns steadily keeps its course all the time;
## a jump (another key, a flick of the stick, starting or stopping) is over once they keep to
## the new way: nobody means to stand still in the few frames between left and right.

var velocity: Vector2 = Vector2.ZERO
var steer: Vector2 = Vector2.ZERO
## True in the frame in which a new course begins after a jump, `jump_time` seconds after the
## player left the old one. They were at `old_spot` then, moving with `old_velocity`.
var has_jumped: bool = false
var jump_time: float = 0.0
var old_spot: Vector2 = Vector2.ZERO
var old_velocity: Vector2 = Vector2.ZERO
## This jump is the next step of a rhythm: the same turn as the one before, after about the same
## time (going round in circles with keys, strafing left and right).
var is_in_rhythm: bool = false
var _rules: TrackingRules
## How they steered in the last `steady_time` seconds.
var _recent: Array[Vector2] = []
var _between: float = 0.0
var _is_steady: bool = false
var _spot: Vector2 = Vector2.ZERO
## How long they have been on this course, how long on the one before, and the turn between.
var _kept: float = 0.0
var _kept_before: float = INF
var _last_turn: float = INF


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
	# Starting and stopping are no turns, and never a rhythm.
	var turn: float = steer.angle_to(new_steer) if steer != Vector2.ZERO and new_steer != Vector2.ZERO else INF
	var same_turn: bool = (turn != INF and _last_turn != INF
		and absf(angle_difference(turn, _last_turn)) <= deg_to_rad(_rules.rhythm_degrees))
	is_in_rhythm = same_turn and absf(_kept - _between - _kept_before) <= _kept_before * _rules.rhythm_share
	_last_turn = turn
	_kept_before = _kept - _between
	_kept = _between
