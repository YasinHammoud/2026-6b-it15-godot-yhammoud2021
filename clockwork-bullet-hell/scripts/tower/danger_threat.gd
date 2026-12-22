class_name DangerThreat
extends RefCounted
## One bullet of a dangerous moment. The course the player was on is remembered as a shadow
## that walks on that way. The bullet flies as it really does (it may slow down, turn or be
## swallowed): only if it hits the shadow and not the player did their change of course save them.

## Room for the steps between two physics frames, px.
const SLACK: float = 1.0

var bullet: Bullet
## The bullet hit the shadow.
var hit_shadow: bool = false
## The player steered another way since.
var turned: bool = false
## Nothing more can come of it: gone, or past the player and the shadow.
var is_over: bool = false
## Where it was last, and where it flies (kept after it is gone).
var spot: Vector2
var flight: Vector2
var _steer: Vector2
var _shadow: WalkPath
var _reach: float
var _time: float = 0.0
var _to_player: Vector2
var _rules: TrackingRules


## The shadow starts now, where the player is (`me`), and goes on as they `steer`.
func _init(threat: Bullet, reach: float, shadow: WalkPath, steer: Vector2, me: Vector2, rules: TrackingRules) -> void:
	bullet = threat
	spot = threat.global_position
	flight = threat.velocity
	_reach = reach
	_shadow = shadow
	_steer = steer
	_to_player = me - spot
	_rules = rules


func is_there() -> bool:
	return is_instance_valid(bullet) and not bullet.is_queued_for_deletion()


func tick(delta: float, me: Vector2, steer: Vector2) -> void:
	turned = turned or _rules.is_turn(_steer, steer)
	if is_over:
		return
	if not is_there() or _time >= _rules.longest:
		is_over = true
		return
	var was: Vector2 = _shadow.at(_time) - spot
	_time += delta
	spot = bullet.global_position
	flight = bullet.velocity
	var now: Vector2 = _shadow.at(_time) - spot
	var nearest: Vector2 = Geometry2D.get_closest_point_to_segment(Vector2.ZERO, was, now)
	hit_shadow = hit_shadow or nearest.length() <= _reach + SLACK
	var to_player: Vector2 = me - spot
	if hit_shadow:
		is_over = to_player.length() > _reach and to_player.dot(to_player - _to_player) >= 0.0
	else:  # a note that rests between two beats will fly on
		is_over = _is_leaving(was, now) and _is_leaving(_to_player, to_player)
	_to_player = to_player


## Will it, or did it, hit the shadow?
func dooms_shadow(warp: float) -> bool:
	return hit_shadow or (is_there()
		and _shadow.meets(spot, DangerForecast.flight_of(bullet, warp), _reach, _rules.longest, _time) >= 0.0)


## Does it come within `distance` of someone on `path` in the next seconds?
func comes_near(path: WalkPath, distance: float, seconds: float, warp: float) -> bool:
	return not is_over and is_there() and path.meets(bullet.global_position,
		DangerForecast.flight_of(bullet, warp), distance, seconds) >= 0.0


func touches(me: Vector2, slack: float) -> bool:
	return is_there() and bullet.global_position.distance_to(me) <= _reach + slack


func _is_leaving(was: Vector2, now: Vector2) -> bool:
	return now.length() > _reach and now.dot(now - was) > 0.0
