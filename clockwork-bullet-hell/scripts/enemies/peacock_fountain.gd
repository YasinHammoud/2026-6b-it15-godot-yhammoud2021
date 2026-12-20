class_name PeacockFountain
extends TimedEnemy
## Peacock Fountain, after al-Jazari's peacock basin. It opens its tail (wind-up) and sends
## `repeat_count` wide fans of `fan_count` places, all the same way. Every fan has a gap of
## GAP places on each side of the middle, and the next fan has them somewhere else.
## The Body sheet's rows are the tail: closed, half open, open; its columns are the idle bob.

const GAP: int = 2
## Places at the fan's edges and around its middle that are never part of a gap.
const EDGE: int = 1
const BOB: float = 3.5

var _aim: float = 0.0
var _fans_left: int = 0
var _fan_timer: float = 0.0
var _time: float = 0.0
## First place of the left and the right gap (-1 = none yet).
var _gaps: Vector2i = Vector2i(-1, -1)


func _move(player: Node2D) -> Vector2:
	return _steer(player) if phase == Phase.WAIT else Vector2.ZERO


func _on_attack() -> void:
	_aim = emitter.aim_angle()
	_fans_left = data.attack.repeat_count
	_fan_timer = 0.0


func _update(delta: float, _player: Node2D) -> void:
	var sprite := _body as Sprite2D
	var open: float = 1.0 if phase == Phase.RECOVER else windup_progress()
	_time += delta
	sprite.frame_coords = Vector2i(int(_time * BOB) % sprite.hframes, mini(int(open * sprite.vframes), sprite.vframes - 1))
	if _fans_left <= 0:
		return
	_fan_timer -= delta
	while _fan_timer <= 0.0 and _fans_left > 0:
		_fan_timer += data.attack.repeat_interval
		_fans_left -= 1
		_fire_fan()


func _fire_fan() -> void:
	var count: int = data.attack.fan_count
	var middle: int = count / 2
	_gaps = Vector2i(_new_gap(EDGE, middle - GAP, _gaps.x), _new_gap(middle + 1, count - EDGE - GAP, _gaps.y))
	var spread: float = deg_to_rad(data.attack.fan_spread_degrees)
	for i in count:
		if not _in_gap(i, _gaps.x) and not _in_gap(i, _gaps.y):
			emitter.fire(_aim - spread / 2.0 + spread * i / (count - 1))


func _in_gap(place: int, gap: int) -> bool:
	return place >= gap and place < gap + GAP


## A first place from `low` to `high` whose gap doesn't touch the one before.
func _new_gap(low: int, high: int, before: int) -> int:
	var free: Array[int] = []
	for place in range(low, high + 1):
		if before < 0 or absi(place - before) >= GAP:
			free.append(place)
	return free.pick_random() if not free.is_empty() else low
