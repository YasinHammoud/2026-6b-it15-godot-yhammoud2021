class_name WalkPath
extends RefCounted
## Where a body would get to if it kept moving with one velocity for a while: straight on, along
## the wall it meets and past its end, or to a stop in a corner. Used for the player as they move
## now, and for every way they could have walked instead (DangerForecast, DangerThreat).

## Lets go of a wall, so that sliding along it isn't stopped by the same wall again.
const OFF_WALL: float = 0.1
## While sliding, looks this often, in px, whether the wall ends.
const SLIDE_STEP: float = 10.0

## One entry per straight part: when it starts, where, and how fast.
var _times: Array[float] = []
var _spots: Array[Vector2] = []
var _ways: Array[Vector2] = []


## Slides as CharacterBody2D does in its floating mode: along a wall it keeps its full speed,
## and straight against one it stops. It starts where the body is, or at `from`.
func _init(body: CharacterBody2D, velocity: Vector2, seconds: float, from: Vector2 = Vector2.INF) -> void:
	var at := Transform2D(0.0, body.global_position if from == Vector2.INF else from)
	var bump := KinematicCollision2D.new()
	var speed: float = velocity.length()
	if speed < 1.0 or not body.test_move(at, velocity * seconds, bump):
		_add(0.0, at.origin, velocity if speed >= 1.0 else Vector2.ZERO)
		return
	_add(0.0, at.origin, velocity)
	var time: float = bump.get_travel().length() / speed
	at.origin += bump.get_travel()
	var step: float = SLIDE_STEP / speed
	while time < seconds:
		var normal: Vector2 = bump.get_normal()
		var along: Vector2 = velocity.slide(normal)
		at.origin += normal * OFF_WALL
		if absf(velocity.angle_to(-normal)) < body.wall_min_slide_angle:
			_add(time, at.origin, Vector2.ZERO)
			return
		along = along.normalized() * speed
		if not _ways[-1].is_equal_approx(along):
			_add(time, at.origin, along)
		if body.test_move(at, along * step, bump):  # a corner
			_add(time + bump.get_travel().length() / speed, at.origin + bump.get_travel(), Vector2.ZERO)
			return
		at.origin += along * step
		time += step
		if not body.test_move(at, velocity * step, bump):  # the wall ends here
			_add(time, at.origin, velocity)
			return


func at(time: float) -> Vector2:
	var part: int = _times.size() - 1
	while part > 0 and _times[part] > time:
		part -= 1
	return _spots[part] + _ways[part] * (time - _times[part])


## When a bullet that is at `spot` at time `from` and flies with `flight` comes within `reach`
## of this path, or -1 if it doesn't until `until`.
func meets(spot: Vector2, flight: Vector2, reach: float, until: float, from: float = 0.0) -> float:
	for part in _times.size():
		var start: float = maxf(_times[part], from)
		var end: float = minf(_times[part + 1], until) if part + 1 < _times.size() else until
		if end <= start:
			continue
		var apart: Vector2 = spot + flight * (start - from) - _spots[part] - _ways[part] * (start - _times[part])
		var speed: Vector2 = flight - _ways[part]
		var closing: float = apart.dot(speed)
		if closing >= 0.0:
			continue  # it moves away
		var inside: float = apart.length_squared() - reach * reach
		if inside <= 0.0:
			return start
		var square: float = speed.length_squared()
		var root: float = closing * closing - square * inside
		if root < 0.0:
			continue
		var time: float = start + (-closing - sqrt(root)) / square
		if time <= end:
			return time
	return -1.0


func _add(time: float, spot: Vector2, way: Vector2) -> void:
	_times.append(time)
	_spots.append(spot)
	_ways.append(way)
