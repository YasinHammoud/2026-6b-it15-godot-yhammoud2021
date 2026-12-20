class_name TimeWarp
extends RefCounted
## Enemy-side time scale for slow-time watches. Enemies, bosses, their emitters
## and enemy bullets multiply their delta by TimeWarp.enemy_scale(); the player
## is never affected. Uses wall-clock time so it can't get stuck.

static var _factor: float = 1.0
static var _until_msec: int = 0
static var _frozen_until_msec: int = 0


## Slow enemies to `factor` (e.g. 0.35) for `seconds` real seconds. A second
## slow while one runs (e.g. a Strike Hammer echo) adds its seconds on top.
static func slow(factor: float, seconds: float) -> void:
	if is_slowed():
		_factor = minf(_factor, clampf(factor, 0.0, 1.0))
		_until_msec += int(seconds * 1000.0)
		return
	_factor = clampf(factor, 0.0, 1.0)
	_until_msec = Time.get_ticks_msec() + int(seconds * 1000.0)


static func time_left() -> float:
	return maxf((_until_msec - Time.get_ticks_msec()) / 1000.0, 0.0)


static func enemy_scale() -> float:
	return _factor if is_slowed() else 1.0


## Enemy bullets stand still in the air for seconds (tuned Strike Hammer).
static func freeze_bullets(seconds: float) -> void:
	_frozen_until_msec = Time.get_ticks_msec() + int(seconds * 1000.0)


## The time scale of enemy bullets: enemy_scale(), or 0 while they are frozen.
static func bullet_scale() -> float:
	return 0.0 if Time.get_ticks_msec() < _frozen_until_msec else enemy_scale()


static func is_slowed() -> bool:
	return Time.get_ticks_msec() < _until_msec


static func reset() -> void:
	_until_msec = 0
	_frozen_until_msec = 0
