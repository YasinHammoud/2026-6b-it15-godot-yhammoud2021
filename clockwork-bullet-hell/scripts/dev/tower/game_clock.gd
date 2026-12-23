extends RefCounted
## For dev tests that run faster than real time: slow time (TimeWarp) and the pause between two
## enemies' attacks (TimedEnemy) look at the real clock. In a fast test 4 s of slow time would
## last for minutes, and hardly any enemy would attack. This moves their marks so that they
## follow the game's clock; the game itself is not changed. Call tick() once per physics frame.

var _warp: GDScript = load("res://scripts/components/time_warp.gd")
var _timed: GDScript = load("res://scripts/enemies/timed_enemy.gd")
var _real: int = Time.get_ticks_msec()
var _rest: float = 0.0


func tick(delta: float) -> void:
	var now := Time.get_ticks_msec()
	_rest += now - _real - delta * 1000.0
	_real = now
	var move := int(_rest)
	_rest -= move
	_timed._last_windup_ms += move
	if _warp._until_msec > 0:
		_warp._until_msec += move
	if _warp._frozen_until_msec > 0:
		_warp._frozen_until_msec += move
