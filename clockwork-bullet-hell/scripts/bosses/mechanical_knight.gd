class_name MechanicalKnight
extends Boss
## The Mechanical Knight: its shield (`Shield`) blocks shots from the front and follows the
## player slower than they can run round it; its sword (`KnightSword`) hurts by itself and
## throws bullets. Phase 1 on foot: slashes up close, lunges from afar. Then it climbs on the
## cart (`KnightCart`) that stood in the room and rides lanes past the player, slashing on
## their side and thrusting at the end. In the last phase (`breaks_cart`) the cart falls apart
## under it: it jumps off, furious, and hunts the player on foot with combos and chains of
## lunges. Numbers: BossPhase "Sword and cart".

enum Mode { WALK, MOUNT, TURN, RIDE, STOP, JUMP_OFF }

const MOUNT_TIME: float = 0.8
const JUMP_OFF_DISTANCE: float = 60.0
## On foot it stops this close to the player.
const CLOSE: float = 56.0
## It starts to draw back this much before the player is beside it.
const SLASH_EARLY: float = 0.1
const FPS: float = 5.0

@export_range(10.0, 180.0) var shield_arc_degrees: float = 110.0
## The body stands this much higher on the cart.
@export var seat_height: float = 8.0

var mode: Mode = Mode.WALK
var _left: float = 0.0
var _slash_left: float = 1.6
var _from: Vector2 = Vector2.ZERO
var _way: Vector2 = Vector2.RIGHT
var _lane_left: float = 0.0
var _slashed: bool = false
var _thrusted: bool = false
var _block_flash: float = 0.0
var _frame_time: float = 0.0

@onready var _sprite: Sprite2D = $Body
@onready var _shield: Sprite2D = $Shield
@onready var _sword: KnightSword = $Sword
@onready var _cart: KnightCart = $Cart


func _ready() -> void:
	phase_changed.connect(_on_phase_changed)
	super()
	_sword.emitter = emitter


func _physics_process(delta: float) -> void:
	if not health.is_alive():
		return
	emitter.active = false  # the sword fires through it
	var scale_t: float = TimeWarp.enemy_scale()
	delta *= scale_t
	var player := get_tree().get_first_node_in_group(&"player") as Player
	var alive: bool = player != null and player.visible
	var phase := current_phase()
	_left -= delta
	_slash_left -= delta
	velocity = Vector2.ZERO
	if alive:
		var angle: float = global_position.angle_to_point(player.global_position)
		_shield.rotation = rotate_toward(_shield.rotation, angle, phase.shield_turn_speed * delta)
		_sword.rest_angle = _shield.rotation + 1.7
	_sword.tick(delta)
	match mode:
		Mode.WALK:
			if alive:
				_walk(player, phase)
		Mode.MOUNT:
			_mount()
		Mode.JUMP_OFF:
			_jump_off()
		Mode.TURN:
			_cart.turn_to(_way.angle(), delta / phase.ride_turn_time)
			if _left <= 0.0:
				_set_mode(Mode.RIDE)
		Mode.RIDE:
			_ride(player if alive else null, phase, delta)
		Mode.STOP:
			_stop(player if alive else null, phase)
	velocity *= scale_t
	move_and_slide()
	if mode == Mode.RIDE and _ran_into_something():
		_set_mode(Mode.STOP)


## Only what stands in the lane stops the cart, not what it brushes past.
func _ran_into_something() -> bool:
	for i in get_slide_collision_count():
		if get_slide_collision(i).get_normal().dot(_way) < -0.5:
			return true
	return false


func _process(delta: float) -> void:
	super(delta)
	_block_flash = maxf(_block_flash - delta, 0.0)
	_shield.modulate = Fx.hit_flash_color() if _block_flash > 0.0 else _body.modulate
	for arm: Node2D in [_shield, _sword]:
		arm.z_index = 1 if sin(arm.rotation) > -0.3 else -1
	var walking: bool = mode == Mode.WALK and velocity.length() > 5.0
	_frame_time += delta * TimeWarp.enemy_scale() * FPS
	var row: int = 3 if current_phase().breaks_cart else 1 if walking else 0
	_sprite.frame = int(_frame_time * (2.0 if row == 3 else 1.0)) % _sprite.hframes + _sprite.hframes * row


## Called by a player bullet before it hits: true when the shield takes it.
func blocks_bullet(bullet: Bullet) -> bool:
	if bullet.velocity == Vector2.ZERO:
		return false
	if absf(angle_difference(_shield.rotation, (-bullet.velocity).angle())) > deg_to_rad(shield_arc_degrees) / 2.0:
		return false
	_block_flash = 0.08
	AudioManager.play(&"shield_block", -4.0)
	return true


func _walk(player: Player, phase: BossPhase) -> void:
	if _sword.is_stabbing():
		velocity = Vector2.from_angle(_sword.rotation) * phase.lunge_speed
		return
	var gap: float = global_position.distance_to(player.global_position)
	if not _sword.is_free():
		if _sword.is_slashing() and gap > CLOSE:
			velocity = global_position.direction_to(player.global_position) * phase.slash_step
		return
	if _slash_left <= 0.0:
		_slash_left = phase.slash_interval
		if gap > phase.thrust_distance:
			_sword.thrust(player, phase)
		else:
			_sword.slash(player, phase)
	elif gap > CLOSE:
		velocity = global_position.direction_to(player.global_position) * phase.move_speed


func _mount() -> void:
	var share: float = 1.0 - maxf(_left, 0.0) / MOUNT_TIME
	global_position = _from.lerp(_cart.parked_at - _cart.seat, share)
	_sprite.position.y = -seat_height * share - 26.0 * sin(PI * share)
	if share >= 1.0:
		_cart.carry()
		AudioManager.play(&"cart_mount")
		Fx.spawn(self, Fx.DASH_DUST, _cart.global_position)
		_next_lane()


## The cart is gone: it jumps towards the middle of the room, where there is space to land.
func _jump_off() -> void:
	var share: float = 1.0 - maxf(_left, 0.0) / MOUNT_TIME
	velocity = _way * JUMP_OFF_DISTANCE / MOUNT_TIME
	_sprite.position.y = -seat_height * (1.0 - share) - 30.0 * sin(PI * share)
	if share >= 1.0:
		Fx.spawn(self, Fx.DASH_DUST, global_position + Vector2(0, 28))
		Fx.shake(self, &"ram_stun")
		_slash_left = 0.3
		_set_mode(Mode.WALK)


func _ride(player: Player, phase: BossPhase, delta: float) -> void:
	velocity = _way * phase.ride_speed
	_cart.roll(phase.ride_speed * delta)
	_lane_left -= phase.ride_speed * delta
	if player:
		if _cart.touches(player):
			player.take_hit(phase.contact_damage)
		var ahead: float = (player.global_position - global_position).dot(_way) / phase.ride_speed
		var aside: float = absf((player.global_position - global_position).cross(_way))
		if not _slashed and _sword.is_free() and aside < KnightSword.REACH + 20.0 and absf(ahead) < phase.sword_warning + SLASH_EARLY:
			_slashed = true
			_sword.slash(player, phase)
	if _lane_left <= 0.0:
		_set_mode(Mode.STOP)


## At the end of a lane: one thrust, then the wheels turn to the next.
func _stop(player: Player, phase: BossPhase) -> void:
	if not _sword.is_free():
		return
	if player and not _thrusted:
		_thrusted = true
		_sword.thrust(player, phase)
	elif player:
		_next_lane()


func _next_lane() -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	var target: Vector2 = KnightLanes.pick(self, player.global_position)
	_way = global_position.direction_to(target)
	_lane_left = global_position.distance_to(target)
	_slashed = false
	_thrusted = false
	_set_mode(Mode.TURN, current_phase().ride_turn_time)
	AudioManager.play(&"cart_turn")


func _set_mode(new_mode: Mode, time: float = 0.0) -> void:
	mode = new_mode
	_left = time


func _on_phase_changed(index: int) -> void:
	if data.phases[index].breaks_cart:
		_break_cart()
		return
	if index == 0 or mode != Mode.WALK:
		return
	_sword.drop()
	_cart.free_way()
	_from = global_position
	_set_mode(Mode.MOUNT, MOUNT_TIME)


func _break_cart() -> void:
	_sword.drop()
	_cart.break_apart()
	AudioManager.play(&"cart_break")
	_way = global_position.direction_to(KnightLanes.centre(self))
	_set_mode(Mode.JUMP_OFF, MOUNT_TIME)


## Entrance: it kneels on its sword, its visor lights up, it stands, swings once and salutes.
func play_intro(intro: BossIntro) -> void:
	var rest: float = _sword.rotation
	intro.tween.tween_callback(_sprite.set_frame.bind(8))
	intro.tween.tween_callback(_sword.pose.bind(PI / 2.0))
	intro.tween.tween_interval(0.3)
	intro.sound(&"gear_click")
	intro.tween.tween_callback(_sprite.set_frame.bind(9))
	intro.tween.tween_interval(0.35)
	intro.sound(&"sword_warn")
	for frame in [10, 11]:
		intro.tween.tween_callback(_sprite.set_frame.bind(frame))
		intro.tween.tween_interval(0.16)
	intro.sound(&"sword_swing")
	intro.tween.tween_method(_sword.show_swing, PI / 2.0, PI / 2.0 + TAU, 0.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	intro.shake(&"volley")
	intro.tween.tween_method(_sword.pose, PI / 2.0, -PI / 2.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	intro.sound(&"shield_block", -6.0)
	intro.tween.tween_interval(0.4)
	intro.tween.tween_callback(_sword.pose.bind(rest))
	intro.tween.tween_callback(_sprite.set_frame.bind(0))
