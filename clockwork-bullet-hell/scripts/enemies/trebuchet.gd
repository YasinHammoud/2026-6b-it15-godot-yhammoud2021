class_name Trebuchet
extends TimedEnemy
## Trebuchet: slow, ignores cover. It winches its weight up in CLICKS visible steps, and with
## each click it marks the spot where the player stands; for the last `lock_time` s the mark
## stays. The stone (TrebuchetStone) flies over everything, lands on the mark and breaks, and
## the rubble flies onwards, away from the thrower. So the way out is sideways or towards it.

const CLICKS: int = 3
## The stone leaves the sling this high above its middle.
const SLING: Vector2 = Vector2(0, -18)
## The arm swings through for this long after a throw.
const SWING_TIME: float = 0.35

@export var stone_scene: PackedScene

var _clicks: int = 0
var _stone: TrebuchetStone


func _on_windup() -> void:
	_clicks = 0
	_stone = stone_scene.instantiate()
	get_tree().current_scene.add_child(_stone)


func _update(_delta: float, player: Node2D) -> void:
	if phase != Phase.WINDUP or _clicks >= CLICKS or windup_progress() < float(_clicks) / CLICKS:
		return
	_clicks += 1
	AudioManager.play(&"gear_click")
	if _clicks == 1 or not is_locked():
		_stone.global_position = player.global_position
	_stone.show_click(_clicks)


func _on_attack() -> void:
	_stone.throw_from(global_position + SLING, data)
	_stone = null
	AudioManager.play(&"sword_swing")


## A stone that is already in the air still comes down; a mark without a stone goes.
func _on_died() -> void:
	if is_instance_valid(_stone):
		_stone.queue_free()
	super()


func _move(player: Node2D) -> Vector2:
	return _steer(player) if phase == Phase.WAIT else Vector2.ZERO


func _animation() -> StringName:
	if phase == Phase.WINDUP:
		return [&"click1", &"click2", &"click3"][maxi(_clicks, 1) - 1]
	if phase == Phase.RECOVER and _timer > data.recover_time - SWING_TIME:
		return &"throw"
	return super()


## It is drawn from the front.
func _faces_left(_now: bool) -> bool:
	return false
