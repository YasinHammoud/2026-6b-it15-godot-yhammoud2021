class_name CombinationChest
extends MiniBoss
## Combination Chest (floor 3), after al-Jazari's chest with four dials: each dial turns at its
## own speed and fires where its notch points. Then all four click into line, point at the
## player (the warning) and a block of rows flies off. After that the lid springs open and it
## takes extra damage: keep your magazine for it. From phase 2 on the dials turn faster and a
## second volley, aimed again, follows the first.

enum Mode { DIALS, AIM, OPEN }

## How much faster or slower each dial turns than `chest_dial_speed`; two run backwards.
const PACE: Array[float] = [1.0, -0.7, 1.35, -1.15]
## Bullets leave a dial this far from its middle.
const NOTCH: float = 9.0
## The dials swing into line this fast, radians per second.
const LINE_UP: float = 16.0

var mode: Mode = Mode.DIALS

var _left: float = 0.0
var _fire_left: float = 0.0
var _volleys_left: int = 0
var _aim: float = 0.0

@onready var _lid: Sprite2D = $Body/Lid
@onready var _dials: Array[Node] = $Body/Dials.get_children()


func _ready() -> void:
	super()
	_set_mode(Mode.DIALS)


func is_open() -> bool:
	return mode == Mode.OPEN


func take_hit(amount: int) -> bool:
	return super(ceili(amount * current_phase().chest_open_damage) if is_open() else amount)


## A new phase never costs you the open lid: it stays open that much longer.
func _enter_phase(index: int, pause: float) -> void:
	super(index, pause)
	if index > 0 and is_open():
		_left += pause


func _fight(delta: float, player: Node2D) -> void:
	_left -= delta
	match mode:
		Mode.DIALS:
			_turn_dials(delta)
		Mode.AIM:
			_line_up(delta, player)
		Mode.OPEN:
			_lid.position.y = roundf(sin(_left * 40.0) * 0.5) if _left < 0.4 else 0.0  # about to shut
			if _left <= 0.0:
				_set_mode(Mode.DIALS)


func _set_mode(next: Mode) -> void:
	var phase: BossPhase = current_phase()
	mode = next
	_lid.frame = 1 if is_open() else 0
	_lid.position.y = 0.0
	for dial: Sprite2D in _dials:
		dial.frame = 1 if mode == Mode.AIM else 0
	match mode:
		Mode.DIALS:
			_left = phase.chest_dial_time
			_fire_left = phase.chest_fire_gap
		Mode.AIM:
			_volleys_left = phase.chest_volleys
			_left = phase.chest_warning
			AudioManager.play(&"gear_click")
		Mode.OPEN:
			_left = phase.chest_open_time
			AudioManager.play(&"unlock", -4.0)
			Fx.shake(self, &"boss_hit")


func _turn_dials(delta: float) -> void:
	var phase: BossPhase = current_phase()
	for i in _dials.size():
		(_dials[i] as Node2D).rotation += PACE[i] * phase.chest_dial_speed * delta
	if _left <= 0.0:
		_set_mode(Mode.AIM)
		return
	_fire_left -= delta
	if _fire_left <= 0.0:
		_fire_left += phase.chest_fire_gap
		for dial: Node2D in _dials:
			emitter.fire(dial.rotation, dial.global_position + Vector2.from_angle(dial.rotation) * NOTCH)
		AudioManager.play(&"watch_tick", -8.0)


## The dials follow the player until shortly before the volley, so you can step aside.
func _line_up(delta: float, player: Node2D) -> void:
	var phase: BossPhase = current_phase()
	if _left > phase.chest_lock:
		_aim = global_position.angle_to_point(player.global_position)
	for dial: Node2D in _dials:
		dial.rotation = rotate_toward(dial.rotation, _aim, LINE_UP * delta)
	if _left > 0.0:
		return
	_fire_volley()
	_volleys_left -= 1
	if _volleys_left > 0:
		_left = phase.chest_next_warning
		AudioManager.play(&"gear_click")
	else:
		_set_mode(Mode.OPEN)


## A block of bullets: `repeat_count` rows of `row_bullets`, flying together.
func _fire_volley() -> void:
	var attack: AttackData = current_phase().chest_volley
	var forward := Vector2.from_angle(_aim)
	emitter.attack = attack
	for row in attack.repeat_count:
		for i in attack.row_bullets:
			var side: float = (i - (attack.row_bullets - 1) / 2.0) * attack.row_spacing
			emitter.fire(_aim, global_position + forward * (NOTCH + row * attack.row_spacing) + forward.orthogonal() * side)
	emitter.attack = current_phase().attack
	AudioManager.play(&"ram", -4.0)
	Fx.shake(self, &"volley")
