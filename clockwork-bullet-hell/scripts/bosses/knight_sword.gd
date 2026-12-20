class_name KnightSword
extends Node2D
## The Mechanical Knight's sword. Every move warns first (the blade is drawn back and lights
## up). The blade itself costs a tick, once per swing, and a dash goes through it; its
## bullets leave one after another along the swing. This node turns round the knight's middle.

enum Step { REST, WARN, SWING, POINT, STAB, BACK }

## From the knight's middle to the tip.
const REACH: float = 79.0
const INNER: float = 8.0
const HALF_WIDTH: float = 8.0
const HALF_TURN_TIME: float = 0.28
const FULL_TURN_TIME: float = 0.5
const STAB_TIME: float = 0.24
const STAB_OUT: float = 14.0
## The aim no longer follows the player this long before a move.
const LOCK_TIME: float = 0.12
const TRAIL_TIME: float = 0.1

var emitter: BulletEmitter
var step: Step = Step.REST
## Where it points when it has nothing to do (set by the knight).
var rest_angle: float = 1.2
var _left: float = 0.0
var _time: float = 1.0
var _from: float = 0.0
var _start: float = 0.0
var _arc: float = PI
var _side: float = 1.0
## Swings left in this combo, and swings done.
var _swings: int = 0
var _done: int = 0
var _fired: int = 0
var _landed: bool = false
var _player: Player
var _phase: BossPhase

@onready var _blade: Sprite2D = $Blade
@onready var _glow: Sprite2D = $Blade/Glow
@onready var _trail: Sprite2D = $Trail


func _ready() -> void:
	pose(rest_angle)


func is_free() -> bool:
	return step == Step.REST


func is_slashing() -> bool:
	return step == Step.WARN or step == Step.SWING


func is_stabbing() -> bool:
	return step == Step.STAB


## `combo_swings` swings in a row; the last of three goes all the way round.
func slash(player: Player, phase: BossPhase) -> void:
	_begin(player, phase)
	_swings = phase.combo_swings
	_side = 1.0 if randf() < 0.5 else -1.0
	_warn(phase.sword_warning)


## `thrust_count` thrusts in a row, each aimed anew.
func thrust(player: Player, phase: BossPhase) -> void:
	_begin(player, phase)
	_swings = phase.thrust_count
	_point(phase.sword_warning)


## Lets go of whatever it was doing.
func drop() -> void:
	pose(rotation)
	_set_step(Step.REST, 0.0)


func tick(delta: float) -> void:
	_left -= delta
	var share: float = 1.0 - maxf(_left, 0.0) / _time
	match step:
		Step.REST:
			rotation = rotate_toward(rotation, rest_angle, 5.0 * delta)
		Step.WARN, Step.POINT:
			_draw_back(share)
			if _left <= 0.0:
				_strike()
		Step.SWING:
			_swing(share)
			if _left <= 0.0:
				_after_swing()
		Step.STAB:
			_stab(share)
			if _left <= 0.0:
				_after_stab()
		Step.BACK:
			_glow.modulate.a = 0.0
			_blade.position.x = move_toward(_blade.position.x, 0.0, 80.0 * delta)
			_trail.visible = _time - _left < TRAIL_TIME and _arc > 0.0
			_trail.frame = 2
			if _left <= 0.0:
				drop()


## Entrance and idle: just points there.
func pose(angle: float) -> void:
	rotation = angle
	_blade.position.x = 0.0
	_glow.modulate.a = 0.0
	_trail.hide()


## Entrance: a harmless swing.
func show_swing(angle: float) -> void:
	pose(angle)
	_trail.show()
	_trail.scale.y = 1.0
	_trail.frame = 0


func _begin(player: Player, phase: BossPhase) -> void:
	_player = player
	_phase = phase
	_done = 0


func _warn(time: float) -> void:
	_arc = TAU if _swings == 1 and _done == 2 else PI
	_set_step(Step.WARN, time)
	AudioManager.play(&"sword_warn")


func _point(time: float) -> void:
	_set_step(Step.POINT, time)
	AudioManager.play(&"sword_warn")


func _draw_back(share: float) -> void:
	if _left > LOCK_TIME or share < 0.1:
		var aim: float = global_position.angle_to_point(_player.global_position)
		_start = aim if step == Step.POINT else aim - _side * PI / 2.0
	rotation = lerp_angle(_from, _start, minf(share * 1.8, 1.0))
	_glow.modulate.a = share
	if step == Step.POINT:
		_blade.position.x = lerpf(_blade.position.x, -8.0, share)


func _strike() -> void:
	_fired = 0
	_landed = false
	rotation = _start
	AudioManager.play(&"sword_thrust" if step == Step.POINT else &"sword_swing")
	if step == Step.POINT:
		_arc = 0.0
		_set_step(Step.STAB, STAB_TIME)
		return
	_set_step(Step.SWING, FULL_TURN_TIME if _arc > PI else HALF_TURN_TIME)
	_trail.show()
	_trail.scale.y = _side


func _swing(share: float) -> void:
	var before: float = rotation
	rotation = _start + _side * _arc * share
	_trail.frame = 0 if share > 0.25 else 1
	_hurt(before)
	var count: int = _phase.spin_bullets if _arc > PI else _phase.slash_bullets
	while _fired < count and share >= (_fired + 0.5) / count:
		var angle: float = _start + _side * _arc * (_fired + 0.5) / count
		emitter.fire(angle, global_position + Vector2.from_angle(angle) * (REACH - 8.0))
		_fired += 1


func _after_swing() -> void:
	_swings -= 1
	_done += 1
	if _swings > 0 and _player.visible:
		_side = -_side
		_trail.hide()
		_warn(_phase.combo_warning)
	else:
		_set_step(Step.BACK, _phase.sword_recover)


func _after_stab() -> void:
	_swings -= 1
	_done += 1
	if _swings > 0 and _player.visible:
		_point(_phase.combo_warning)
	else:
		_set_step(Step.BACK, _phase.sword_recover)


func _stab(share: float) -> void:
	_blade.position.x = lerpf(-8.0, STAB_OUT, minf(share * 3.0, 1.0))
	_hurt(rotation)
	while _fired < _phase.thrust_bullets and share >= float(_fired) / _phase.thrust_bullets:
		emitter.fire(rotation, global_position + Vector2.from_angle(rotation) * REACH, 1.35)
		_fired += 1


## Hits what the blade passed since the last frame, where it was at `before`.
func _hurt(before: float) -> void:
	if _landed or not _player.visible:
		return
	var to: Vector2 = _player.global_position - global_position
	var gap: float = to.length()
	if gap < INNER or gap > REACH + _blade.position.x + 3.0:
		return
	var passed: float = absf(rotation - before) / 2.0
	var off: float = absf(angle_difference((rotation + before) / 2.0, to.angle()))
	if off < passed + asin(minf(HALF_WIDTH / gap, 1.0)):
		_landed = _player.take_hit(_phase.contact_damage)


func _set_step(new_step: Step, time: float) -> void:
	step = new_step
	_left = time
	_time = maxf(time, 0.01)
	_from = rotation
