class_name OrganGun
extends TimedEnemy
## Organ Gun: a slow cart with a bank of barrels. The barrels follow the player, stop
## turning for the last `lock_time` of the wind-up, then fire `repeat_count` rows: each row
## is `row_bullets` parallel bullets `row_spacing` px apart, and the bank turns
## `row_turn_degrees` between rows, sweeping across the aim line (left or right at random).
## Overwound: after a pause the rows sweep back the other way.

## How fast the barrels turn towards the player (radians per second).
const BARREL_TURN: float = 3.0
## Rows start this far in front of the centre (the muzzles).
const MUZZLE: float = 14.0

var _rows_left: int = 0
var _row_timer: float = 0.0
var _row_angle: float = 0.0
var _sweep: float = 1.0
var _goes_back: bool = false

@onready var _barrels: Sprite2D = $Barrels


## Rolls between volleys, stands still to fire.
func _move(player: Node2D) -> Vector2:
	return _steer(player) if phase == Phase.WAIT and _rows_left <= 0 else Vector2.ZERO


func _on_windup() -> void:
	_sweep = 1.0 if randf() < 0.5 else -1.0


func _on_attack() -> void:
	var turn: float = deg_to_rad(data.attack.row_turn_degrees) * _sweep
	_rows_left = data.attack.repeat_count
	_goes_back = overwound
	_row_timer = 0.0
	_row_angle = _barrels.rotation - turn * (data.attack.repeat_count - 1) / 2.0


func _update(delta: float, player: Node2D) -> void:
	# The bank pulls back while it winds up.
	_barrels.scale = Vector2(1.0 - 0.2 * windup_progress(), 1.0)
	if _rows_left > 0:
		_row_timer -= delta
		while _row_timer <= 0.0 and _rows_left > 0:
			_row_timer += data.attack.repeat_interval
			_barrels.rotation = _row_angle
			_fire_row(_row_angle)
			_row_angle += deg_to_rad(data.attack.row_turn_degrees) * _sweep
			_rows_left -= 1
		if _rows_left <= 0 and _goes_back:
			_sweep_back()
	elif not is_locked() and phase != Phase.RECOVER:
		var target: float = global_position.angle_to_point(player.global_position)
		_barrels.rotation = rotate_toward(_barrels.rotation, target, BARREL_TURN * delta)


## Starts where the last row went and turns back.
func _sweep_back() -> void:
	_goes_back = false
	_row_angle -= deg_to_rad(data.attack.row_turn_degrees) * _sweep
	_sweep = -_sweep
	_rows_left = data.attack.repeat_count
	_row_timer = OverwindData.shared().sweep_back_pause
	AudioManager.play(&"gear_click")


func _fire_row(angle: float) -> void:
	var forward: Vector2 = Vector2.RIGHT.rotated(angle)
	var side: Vector2 = forward.orthogonal()
	var count: int = maxi(data.attack.row_bullets, 1)
	for i in count:
		var offset: float = (i - (count - 1) / 2.0) * data.attack.row_spacing
		emitter.fire(angle, global_position + forward * MUZZLE + side * offset)
