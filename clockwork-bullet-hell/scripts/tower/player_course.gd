class_name PlayerCourse
extends RefCounted
## How the player moves and steers, once they kept to it for a moment. Changing keys takes a
## few frames in between, which are no course: nobody means to stand still between left and right.

var velocity: Vector2 = Vector2.ZERO
var steer: Vector2 = Vector2.ZERO
var _rules: TrackingRules
var _newest: Vector2 = Vector2.ZERO
var _steady: float = 0.0


func _init(rules: TrackingRules) -> void:
	_rules = rules


## A dash or a lunge is no course either: the one before it stays.
func tick(delta: float, player: Player) -> void:
	if player.is_dashing() or player.is_lunging():
		_steady = 0.0
	elif not _rules.is_same_way(_newest, player.steer):
		_newest = player.steer
		_steady = 0.0
	else:
		_steady += delta
		if is_steady():
			velocity = player.velocity
			steer = _newest


func is_steady() -> bool:
	return _steady >= _rules.steady_time
