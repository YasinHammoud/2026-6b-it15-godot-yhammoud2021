class_name PinRows
extends MechanismAttack
## The barrel plays its pins: straight rows of bullets roll out to both sides, each with a
## gap that moves a few pins from row to row. `Line` shows where the rows start; it turns
## slowly after the player, so there is no safe side.

const PINS: int = 27
const SPACING: float = 18.0
const TURN_PER_ROW: float = 0.16
## The gap stays this many pins away from the middle at most.
const GAP_REACH: int = 8
## No pin starts this close to the player.
const CLEARANCE: float = 44.0

var _rows_left: int = 0
var _wait: float = 0.0
var _direction: float = 0.0
## First pin of the gap, counted from the middle pin.
var _gap: int = 0
var _gap_way: int = 1
var _blink: float = 0.0

@onready var _line: Sprite2D = $Line


func start(new_phase: MechanismPhase, player: Player) -> void:
	super(new_phase, player)
	_rows_left = phase.pin_rows
	_wait = phase.pin_warning
	_direction = global_position.angle_to_point(player.global_position)
	_gap = randi_range(-3, 1)
	_gap_way = 1 if randf() < 0.5 else -1
	_line.show()
	_turn_line()


func is_busy() -> bool:
	return _rows_left > 0


func tick(delta: float, player: Player) -> void:
	if not is_busy():
		return
	_blink += delta
	_line.modulate.a = 0.55 + 0.45 * sin(_blink * 14.0)
	_wait -= delta
	if _wait > 0.0:
		return
	_wait += phase.pin_every
	_roll_row(player)
	_rows_left -= 1
	_move_gap()
	var turn: float = angle_difference(_direction, global_position.angle_to_point(player.global_position))
	_direction += clampf(turn, -TURN_PER_ROW, TURN_PER_ROW)
	_turn_line()
	if _rows_left <= 0:
		_line.hide()


func stop() -> void:
	_rows_left = 0
	_line.hide()


func _turn_line() -> void:
	_line.rotation = _direction + PI / 2.0


func _move_gap() -> void:
	if randf() < 0.3:
		_gap_way = -_gap_way
	if absi(_gap + _gap_way * phase.pin_gap_step) > GAP_REACH:
		_gap_way = -_gap_way
	_gap += _gap_way * phase.pin_gap_step


func _roll_row(player: Player) -> void:
	var ahead := Vector2.from_angle(_direction)
	var across: Vector2 = ahead.orthogonal()
	for i in PINS:
		var pin: int = i - PINS / 2
		if pin >= _gap and pin < _gap + phase.pin_gap:
			continue
		var from: Vector2 = global_position + across * pin * SPACING
		if from.distance_to(player.global_position) < CLEARANCE:
			continue
		shoot(from, ahead * phase.pin_speed)
		shoot(from, -ahead * phase.pin_speed)
	AudioManager.play(&"mechanism_pins", -5.0)
