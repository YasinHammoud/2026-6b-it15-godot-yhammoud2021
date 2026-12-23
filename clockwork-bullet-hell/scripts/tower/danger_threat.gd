class_name DangerThreat
extends RefCounted
## One bullet of a dangerous moment. The course the player was on is remembered as a shadow
## that walks on that way. The bullet flies as it really does (it may slow down, turn or be
## swallowed): only if it hits the shadow and not the player did moving on save them. After a
## jump out of danger, a second shadow walks on as they did right before it.

## Room for the steps between two physics frames, px.
const SLACK: float = 1.0

var bullet: Bullet
## The bullet hit the shadow of the first course.
var hit_shadow: bool = false
## It hit the shadow from right before the last jump: that jump saved them.
var hit_jump_shadow: bool = false
## Nothing more can come of it: gone, or past the player and the shadows.
var is_over: bool = false
## Where it was last, and where it flies (kept after it is gone).
var spot: Vector2
var flight: Vector2
var _shadow: WalkPath
var _time: float = 0.0
var _jump_shadow: WalkPath
var _jump_time: float = 0.0
var _reach: float
var _to_player: Vector2
var _rules: TrackingRules


## The shadow starts now, where the player is (`me`).
func _init(threat: Bullet, reach: float, shadow: WalkPath, me: Vector2, rules: TrackingRules) -> void:
	bullet = threat
	spot = threat.global_position
	flight = threat.velocity
	_reach = reach
	_shadow = shadow
	_to_player = me - spot
	_rules = rules


## `ago`: the seconds since `shadow` left the player.
func start_jump_shadow(shadow: WalkPath, ago: float) -> void:
	_jump_shadow = shadow
	_jump_time = ago
	hit_jump_shadow = false


func is_there() -> bool:
	return is_instance_valid(bullet) and not bullet.is_queued_for_deletion()


func tick(delta: float, me: Vector2) -> void:
	if is_over:
		return
	if not is_there() or _time >= _rules.longest:
		is_over = true
		return
	var from: Vector2 = spot
	spot = bullet.global_position
	flight = bullet.velocity
	var is_past: bool = true
	if not hit_shadow:
		hit_shadow = _touches(_shadow.at(_time) - from, _shadow.at(_time + delta) - spot)
		is_past = hit_shadow or _is_leaving(_shadow.at(_time) - from, _shadow.at(_time + delta) - spot)
	if _jump_shadow and not hit_jump_shadow:
		var was: Vector2 = _jump_shadow.at(_jump_time) - from
		var now: Vector2 = _jump_shadow.at(_jump_time + delta) - spot
		hit_jump_shadow = _touches(was, now)
		is_past = is_past and (hit_jump_shadow or _is_leaving(was, now))
	_time += delta
	_jump_time += delta
	var to_player: Vector2 = me - spot
	# Beside a player who walks along with it, it stays as near as it is. But a note that
	# rests between two beats has not hit any shadow yet, and will fly on.
	is_over = is_past and to_player.length() > _reach and (to_player.dot(to_player - _to_player) >= 0.0
		if hit_shadow or hit_jump_shadow else _is_leaving(_to_player, to_player))
	_to_player = to_player


## Will it, or did it, hit the shadow of the first course?
func dooms_shadow(warp: float) -> bool:
	return hit_shadow or _will_hit(_shadow, _time, warp)


## The same for the shadow from before the last jump.
func dooms_jump_shadow(warp: float) -> bool:
	return hit_jump_shadow or (_jump_shadow != null and _will_hit(_jump_shadow, _jump_time, warp))


## Does it come within `room` px of someone who is on `path` since `ago` seconds, in the next
## `look_ahead` seconds?
func comes_near(path: WalkPath, room: float, warp: float, ago: float = 0.0) -> bool:
	return not is_over and is_there() and path.meets(bullet.global_position,
		DangerForecast.flight_of(bullet, warp), _reach + room, ago + _rules.look_ahead, ago) >= 0.0


func touches(me: Vector2, slack: float) -> bool:
	return is_there() and bullet.global_position.distance_to(me) <= _reach + slack


func _will_hit(shadow: WalkPath, time: float, warp: float) -> bool:
	return is_there() and shadow.meets(spot, DangerForecast.flight_of(bullet, warp), _reach, _rules.longest, time) >= 0.0


func _touches(was: Vector2, now: Vector2) -> bool:
	return Geometry2D.get_closest_point_to_segment(Vector2.ZERO, was, now).length() <= _reach + SLACK


func _is_leaving(was: Vector2, now: Vector2) -> bool:
	return now.length() > _reach and now.dot(now - was) > 0.0
