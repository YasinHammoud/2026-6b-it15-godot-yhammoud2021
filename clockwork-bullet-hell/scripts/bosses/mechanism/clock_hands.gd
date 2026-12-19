class_name ClockHands
extends MechanismAttack
## The tower clock's hands sweep over the dial next to the other attacks: the long one all
## the time, the short one in jumps of half an hour with a rattle before each. Touching one
## costs a tick; a dash goes through. They fade in first, harmless, away from the player.

const JUMP: float = TAU / 26.0
const JUMP_TIME: float = 0.12
const RATTLE_TIME: float = 0.28
## Hands hurt from here outwards (the barrel covers the rest), to each side by this much.
const INNER: float = 40.0
const HALF_WIDTH: float = 9.0
const THIRTEEN: float = -PI / 2.0 - TAU / 26.0

var _running: bool = false
var _warning: float = 0.0
var _jump_wait: float = 0.0
var _jump_left: float = 0.0
var _short_angle: float = 0.0

@onready var _long: Sprite2D = $Long
@onready var _short: Sprite2D = $Short


func start(new_phase: MechanismPhase, player: Player) -> void:
	super(new_phase, player)
	_running = true
	_warning = phase.hands_warning
	_jump_wait = phase.short_hand_every
	_jump_left = 0.0
	var away: float = global_position.angle_to_point(player.global_position) + PI
	_long.rotation = away + 0.7
	_short_angle = away - 0.7
	_short.rotation = _short_angle
	modulate.a = 0.3
	show()


func tick(delta: float, player: Player) -> void:
	if not _running:
		return
	if _warning > 0.0:
		_warning -= delta
		modulate.a = 1.0 if _warning <= 0.0 else 0.3 + 0.25 * absf(sin(_warning * 9.0))
		return
	_long.rotation += phase.long_hand_speed * delta
	_jump(delta)
	if _touches(_long, player) or _touches(_short, player):
		player.take_hit(1)


## Both hands turn to the empty thirteenth place and stay there, harmless.
func stop() -> void:
	if not _running:
		return
	_running = false
	modulate.a = 0.6
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC)
	for hand: Sprite2D in [_long, _short]:
		tween.tween_property(hand, ^"rotation", hand.rotation + angle_difference(hand.rotation, THIRTEEN), 1.2)


func _jump(delta: float) -> void:
	if _jump_left > 0.0:
		_jump_left = maxf(_jump_left - delta, 0.0)
		_short.rotation = _short_angle - JUMP * _jump_left / JUMP_TIME
		return
	_jump_wait -= delta
	if _jump_wait < RATTLE_TIME:
		_short.rotation = _short_angle + sin(_jump_wait * 90.0) * 0.012
	if _jump_wait <= 0.0:
		_jump_wait = phase.short_hand_every
		_jump_left = JUMP_TIME
		_short_angle += JUMP
		AudioManager.play(&"mechanism_hand")


func _touches(hand: Sprite2D, player: Player) -> bool:
	var at: Vector2 = (player.global_position - global_position).rotated(-hand.rotation)
	return at.x > INNER and at.x < hand.texture.get_width() and absf(at.y) < HALF_WIDTH
