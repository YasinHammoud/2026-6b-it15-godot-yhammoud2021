class_name DaVinciTank
extends Boss
## The Da Vinci Tank: a slow round war machine. It rolls towards the player,
## its turret of cannons turns and fires (see the phases' AttackData), and
## every `ram_interval` seconds it stops, shows where it will charge
## (RamWarning), and rams in a straight line. Hitting a wall stuns it, and from phase 2
## a ring of `ram_ring` bullets bursts from the crash.

enum Mode { ROLL, TELEGRAPH, RAM, STUNNED }

## The tank keeps about this distance while rolling.
@export var keep_distance: float = 130.0
@export var stun_time: float = 1.2

var mode: Mode = Mode.ROLL
var _mode_left: float = 0.0
var _ram_timer: float = 0.0
var _ram_dir: Vector2 = Vector2.DOWN

@onready var _warning: Sprite2D = $RamWarning


func _ready() -> void:
	super._ready()
	_warning.hide()
	_ram_timer = current_phase().ram_interval


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var alive: bool = player != null and player.visible
	var scale_t: float = TimeWarp.enemy_scale()
	delta *= scale_t
	var phase := current_phase()
	match mode:
		Mode.ROLL:
			velocity = _roll_velocity(player) * scale_t if alive else Vector2.ZERO
			if phase.ram_interval > 0.0 and alive:
				_ram_timer -= delta
				if _ram_timer <= 0.0:
					_start_telegraph(player)
		Mode.TELEGRAPH:
			velocity = Vector2.ZERO
			_tick_mode(delta, Mode.RAM, phase.ram_time)
		Mode.RAM:
			velocity = _ram_dir * phase.ram_speed * scale_t
			if alive and global_position.distance_to(player.global_position) < 34.0:
				player.take_hit(phase.contact_damage)
			_tick_mode(delta, Mode.ROLL, 0.0)
		Mode.STUNNED:
			velocity = Vector2.ZERO
			_tick_mode(delta, Mode.ROLL, 0.0)
	move_and_slide()
	if mode == Mode.RAM and get_slide_collision_count() > 0:
		_set_mode(Mode.STUNNED, stun_time)
		Fx.shake(self, &"ram_stun")
		_crash(phase.ram_ring)
	emitter.active = alive and mode == Mode.ROLL


## The wall it rammed throws a ring of bullets back.
func _crash(count: int) -> void:
	var offset: float = randf() * TAU
	for i in count:
		emitter.fire(offset + TAU * i / count)


func _process(delta: float) -> void:
	super._process(delta)
	if mode == Mode.TELEGRAPH:
		_body.modulate = Color(1.6, 0.6, 0.5) if fmod(_mode_left, 0.2) > 0.1 else Color.WHITE
	elif mode == Mode.STUNNED:
		_body.modulate = Color(0.6, 0.6, 0.6)


func _roll_velocity(player: Node2D) -> Vector2:
	var offset: Vector2 = player.global_position - global_position
	if offset.length() > keep_distance + 15.0:
		return offset.normalized() * current_phase().move_speed
	if offset.length() < keep_distance - 15.0:
		return -offset.normalized() * current_phase().move_speed
	return Vector2.ZERO


func _start_telegraph(player: Node2D) -> void:
	_ram_dir = global_position.direction_to(player.global_position)
	_warning.rotation = _ram_dir.angle()
	_warning.show()
	_set_mode(Mode.TELEGRAPH, current_phase().ram_telegraph)


func _tick_mode(delta: float, next: Mode, next_time: float) -> void:
	_mode_left -= delta
	if _mode_left <= 0.0:
		_set_mode(next, next_time)


func _set_mode(new_mode: Mode, time: float) -> void:
	mode = new_mode
	_mode_left = time
	_warning.visible = mode == Mode.TELEGRAPH
	if mode == Mode.RAM:
		AudioManager.play(&"ram")
	if mode == Mode.ROLL:
		_ram_timer = current_phase().ram_interval


## Entrance: the turret turns once all the way round, cannon by cannon, and stops on you.
func play_intro(intro: BossIntro) -> void:
	var from: float = _spinner.rotation
	var to: float = from + TAU + wrapf(global_position.angle_to_point(intro.player.global_position) - from, 0.0, TAU)
	var rest: Vector2 = _body.position
	for i in 10:
		intro.sound(&"gear_click", -6.0)
		intro.tween.tween_property(_spinner, ^"rotation", lerpf(from, to, (i + 1) / 10.0), 0.08)
		intro.tween.parallel().tween_property(_body, ^"position", rest + Vector2(0, i % 2), 0.0)
		intro.tween.tween_interval(0.02 + i * 0.007)
	intro.tween.tween_property(_body, ^"position", rest, 0.0)
	intro.sound(&"ram")
	intro.shake(&"ram_stun")
	for side: float in [-1.0, 1.0]:
		intro.puff(Vector2(38.0 * side, 20.0))
	intro.tween.tween_interval(0.3)
