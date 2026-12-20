class_name GiantCrossbow
extends Boss
## The Giant Crossbow: a siege crossbow on a carriage at one end of its
## gallery. It slides along its track while the bow turns toward the player
## (slowly, so you can circle it). Every `bolt_interval` s it stops,
## locks the bow and draws its string back (creak, glow, then a rattle just
## before the shot), then looses giant bolts where the bow points. No aim lines:
## the bow itself is the only warning. While aiming, the bow fires the phase's
## `attack` and both arm tips fire its `extra_attack`. Later phases add bolts and faster arms; nothing is lost.

enum Mode { AIM, TELEGRAPH, RECOIL }

## The giant bolt (an enemy bullet scene).
@export var bolt_scene: PackedScene
## How far it slides left and right from where it was placed.
@export var track_extent: float = 340.0
## How fast the bow turns toward the player (radians per second).
@export var turn_speed: float = 1.4
## Share of the wind-up spent drawing the string; the rest it holds, fully drawn.
@export_range(0.1, 1.0) var draw_share: float = 0.6
## Seconds it rests after a volley of bolts.
@export var recoil_time: float = 0.6
## The bow never turns further than this from straight down (radians; PI = all
## the way round, so slipping behind it through a top door doesn't make you safe).
@export var max_aim: float = PI

var mode: Mode = Mode.AIM
var _mode_left: float = 0.0
var _mode_time: float = 1.0
var _bolt_timer: float = 0.0
var _home: Vector2
var _slide: float = 1.0

@onready var _bow: Node2D = $Bow
@onready var _muzzle: Marker2D = $Bow/Muzzle
@onready var _bow_sprite: Sprite2D = $Bow/Sprite
@onready var _glow: Sprite2D = $Bow/Glow
@onready var _arms: Array[BulletEmitter] = [$Bow/ArmLeft, $Bow/ArmRight]


func _ready() -> void:
	phase_changed.connect(_on_phase_changed)
	super._ready()
	_home = global_position
	_on_phase_changed(phase_index)
	_show_draw(0.0)


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var alive: bool = player != null and player.visible
	var scale_t: float = TimeWarp.enemy_scale()
	delta *= scale_t
	var phase := current_phase()
	velocity = Vector2.ZERO
	match mode:
		Mode.AIM:
			velocity.x = _slide * phase.move_speed * scale_t
			if alive:
				_turn_toward(player.global_position, delta)
			if phase.bolt_interval > 0.0 and alive:
				_bolt_timer -= delta
				if _bolt_timer <= 0.0:
					_set_mode(Mode.TELEGRAPH, phase.bolt_telegraph)
					AudioManager.play(&"bow_creak")
		Mode.TELEGRAPH:
			var done: bool = _tick(delta)
			_show_draw(1.0 - maxf(_mode_left, 0.0) / _mode_time)
			if done:
				_loose_bolts(phase)
				_set_mode(Mode.RECOIL, recoil_time)
		Mode.RECOIL:
			if _tick(delta):
				_set_mode(Mode.AIM, 0.0)
	move_and_slide()
	var off: float = global_position.x - _home.x
	if off > track_extent:
		_slide = -1.0
	elif off < -track_extent:
		_slide = 1.0
	elif get_slide_collision_count() > 0:
		_slide = -_slide
	var firing: bool = alive and mode == Mode.AIM
	emitter.active = firing
	for arm in _arms:
		arm.active = firing


func _turn_toward(target: Vector2, delta: float) -> void:
	var wanted: float = clampf(wrapf(global_position.angle_to_point(target) - PI / 2.0, -PI, PI), -max_aim, max_aim)
	var now: float = wrapf(_bow.rotation - PI / 2.0, -PI, PI)
	var step: float = wrapf(wanted - now, -PI, PI) if max_aim >= PI else wanted - now
	_bow.rotation = PI / 2.0 + now + clampf(step, -turn_speed * delta, turn_speed * delta)


func _loose_bolts(phase: BossPhase) -> void:
	_show_draw(0.0)
	var spread: float = deg_to_rad(phase.bolt_spread_degrees)
	for i in phase.bolt_count:
		var bolt: Bullet = bolt_scene.instantiate()
		var dir := Vector2.from_angle(_bow.global_rotation + (i - (phase.bolt_count - 1) / 2.0) * spread)
		bolt.setup(_muzzle.global_position, dir * phase.bolt_speed, phase.bolt_damage)
		get_tree().current_scene.add_child(bolt)
	AudioManager.play(&"ram")
	Fx.shake(self, &"volley")


## The wind-up tell, `progress` 0 (string slack) to 1 (about to shoot): the string
## comes back frame by frame while the glow rises, then the drawn bow rattles.
func _show_draw(progress: float) -> void:
	var last: int = _bow_sprite.hframes - 1
	var drawn: float = minf(progress / draw_share, 1.0)
	_bow_sprite.frame = int(drawn * last)
	_glow.frame = _bow_sprite.frame
	_glow.modulate.a = drawn
	var rattle: float = 0.0
	if drawn >= 1.0:
		rattle = 1.0 if fmod(_mode_left, 0.08) > 0.04 else -1.0
	_bow_sprite.position = Vector2(0.0, rattle)
	_glow.position = _bow_sprite.position


func _on_phase_changed(index: int) -> void:
	var phase: BossPhase = data.phases[index]
	for arm in _arms:
		arm.set_attack(phase.extra_attack, data.phase_change_pause if index > 0 else 2.0)
	_bolt_timer = phase.bolt_interval


func _tick(delta: float) -> bool:
	_mode_left -= delta
	return _mode_left <= 0.0


func _set_mode(new_mode: Mode, time: float) -> void:
	mode = new_mode
	_mode_left = time
	_mode_time = maxf(time, 0.01)
	if mode == Mode.AIM:
		_bolt_timer = current_phase().bolt_interval


## Entrance: the bow swings round to you and is drawn, rattles, and is let down again.
func play_intro(intro: BossIntro) -> void:
	var turn: float = wrapf(global_position.angle_to_point(intro.player.global_position) - _bow.rotation, -PI, PI)
	intro.sound(&"gear_click")
	intro.tween.tween_property(_bow, ^"rotation", _bow.rotation + turn, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	intro.sound(&"bow_creak")
	intro.tween.tween_method(_draw_in_intro, 0.0, 1.0, 1.0)
	intro.shake(&"volley")
	intro.sound(&"gear_click")
	intro.tween.tween_method(_draw_in_intro, 1.0, 0.0, 0.25)


func _draw_in_intro(progress: float) -> void:
	_mode_left = progress  # what the rattle of the drawn bow runs on
	_show_draw(progress)
