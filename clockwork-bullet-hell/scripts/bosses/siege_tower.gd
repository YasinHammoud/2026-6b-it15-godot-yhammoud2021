class_name SiegeTower
extends MiniBoss
## Siege Tower (floor 2): rolls slowly towards the player. While its flaps are shut the armour
## takes every shot and it fires rows from its slits. Then the flaps rattle and fall, helpers
## jump out, and only now it can be hurt: shoot them first, or use the opening. From phase 2 on
## it also fires while it is open. The helpers are no part of the room's count, give nothing
## and fall apart with the tower.

enum Mode { SHUT, RATTLE, OPEN }

## Rows leave from here, and it stops this close to the player.
const SLITS := Vector2(0, -18)
const NEAR: float = 55.0
## Where helpers land, beside its feet.
const DOOR := Vector2(24, 40)

@export var helper: PackedScene

var mode: Mode = Mode.SHUT

var _left: float = 0.0
var _row_left: float = 0.0
var _rolled: float = 0.0
var _block_flash: float = 0.0
var _helpers: Array[Node] = []

@onready var _flap: Sprite2D = $Body/Flap
@onready var _slits: Sprite2D = $Body/Slits


func _ready() -> void:
	super()
	_set_mode(Mode.SHUT)


## Helpers that are still alive.
func helpers() -> Array[Node]:
	_helpers = _helpers.filter(func(node: Variant) -> bool:
		return is_instance_valid(node) and not (node as Node).is_queued_for_deletion())
	return _helpers


func is_open() -> bool:
	return mode == Mode.OPEN


## The slits glow: a row comes.
func is_warning() -> bool:
	return _fires() and _row_left <= current_phase().siege_row_warning


func blocks_bullet(_bullet: Bullet) -> bool:
	if is_open() or is_waking():
		return false
	_clang()
	return true


func take_hit(amount: int) -> bool:
	if is_open():
		return super(amount)
	if not is_waking():
		_clang()
	return false


## A new phase never costs you the opening: it stays open that much longer.
func _enter_phase(index: int, pause: float) -> void:
	super(index, pause)
	if index > 0 and is_open():
		_left += pause
		_row_left = maxf(_row_left, pause + current_phase().siege_row_warning)


func _on_died() -> void:
	for node in helpers():
		Fx.spawn(self, Fx.DEATH_PUFF, (node as Node2D).global_position)
		node.queue_free()
	super()


func _fight(delta: float, player: Node2D) -> void:
	_left -= delta
	_block_flash = maxf(_block_flash - delta, 0.0)
	if _left <= 0.0:
		_set_mode((mode + 1) % Mode.size() as Mode)
	_roll(delta, player)
	_fire_rows(delta)
	_flap.position.x = roundf(sin(_left * 70.0)) if mode == Mode.RATTLE else 0.0
	_slits.frame = int(is_warning())
	_slits.modulate = Color(1.5, 1.4, 1.2) if _block_flash > 0.0 else Color.WHITE


func _set_mode(next: Mode) -> void:
	var phase: BossPhase = current_phase()
	mode = next
	_flap.frame = mode
	match mode:
		Mode.SHUT:
			_left = phase.siege_shut_time
			_row_left = phase.siege_row_gap
			if not is_waking():
				AudioManager.play(&"door_open")
		Mode.RATTLE:
			_left = phase.siege_rattle
			AudioManager.play(&"bow_creak")
		Mode.OPEN:
			_left = phase.siege_open_time
			_row_left = phase.siege_open_row_gap
			AudioManager.play(&"cart_break", -4.0)
			Fx.shake(self, &"boss_hit")
			_send_helpers.call_deferred()


func _roll(delta: float, player: Node2D) -> void:
	var way: Vector2 = player.global_position - global_position
	var rolls: bool = mode == Mode.SHUT and way.length() > NEAR
	velocity = way.normalized() * current_phase().move_speed * TimeWarp.enemy_scale() if rolls else Vector2.ZERO
	move_and_slide()
	if rolls:
		_rolled += current_phase().move_speed * delta
		(_body as Sprite2D).frame = int(_rolled / 3.0) % (_body as Sprite2D).hframes


func _fires() -> bool:
	return mode == Mode.SHUT or (is_open() and current_phase().siege_open_row_gap > 0.0)


## Rows of bullets side by side, straight at the player.
func _fire_rows(delta: float) -> void:
	if not _fires():
		return
	_row_left -= delta
	if _row_left > 0.0:
		return
	_row_left += current_phase().siege_open_row_gap if is_open() else current_phase().siege_row_gap
	var attack: AttackData = current_phase().attack
	var from: Vector2 = global_position + SLITS
	var aim: float = from.angle_to_point((get_tree().get_first_node_in_group(&"player") as Node2D).global_position)
	for i in attack.row_bullets:
		var side: float = (i - (attack.row_bullets - 1) / 2.0) * attack.row_spacing
		emitter.fire(aim, from + Vector2.DOWN.rotated(aim) * side)
	AudioManager.play(&"shoot", -6.0)


func _send_helpers() -> void:
	var room := Room.around(self)
	for i in current_phase().siege_helpers:
		if helpers().size() >= current_phase().siege_helper_limit:
			return
		var node := helper.instantiate() as Node2D
		var at: Vector2 = global_position + Vector2(DOOR.x * (1.0 if i % 2 == 0 else -1.0), DOOR.y)
		if room:
			at = room.free_drop_point(at)
		get_parent().add_child(node)  # beside the tower, so it pauses with the room
		node.global_position = at
		_helpers.append(node)
		Fx.spawn(self, Fx.DASH_DUST, at)


func _clang() -> void:
	_block_flash = 0.08
	AudioManager.play(&"shield_block", -6.0)
