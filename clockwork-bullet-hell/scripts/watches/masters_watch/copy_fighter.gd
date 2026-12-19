class_name CopyFighter
extends CharacterBody2D
## The brass copy of the player that the Master's Watch runs: a lifeless figure that
## unfolds, moves and shoots while it has the watch (`wake`), and falls apart after it.
## The enemy it fights turns on it (`foe_of`, asked by Enemy and BulletEmitter); bosses don't.

signal hurt

const HIT_PAUSE: float = 0.3
## Frames of the Fold sheet: it rises out of its disc, stands without the watch, falls into gears.
const UNFOLD_FRAMES: int = 6
const LIFELESS: int = 5
const FALL: Array[int] = [6, 7, 8, 9, 10, 11]
const FALL_TIME: float = 0.08

static var _awake: CopyFighter

@export var stats: CopyStats
@export var ghost_scene: PackedScene

var brain: CopyBrain

var _player: Player
var _dash_dir: Vector2 = Vector2.ZERO
var _dash_left: float = 0.0
var _dash_wait: float = 0.0
var _iframes: float = 0.0
var _flash: float = 0.0
var _frame_time: float = 0.0
var _ghost_wait: float = 0.0

@onready var gun: CopyGun = $Gun
@onready var chest: Marker2D = $Chest
@onready var _body: Sprite2D = $Body
@onready var _fold: Sprite2D = $Fold


## Shield bearers (Pavise Automaton) keep facing the player, so the copy gets at their back.
static func has_shield(enemy: Node) -> bool:
	return enemy.has_method(&"blocks_bullet")


## The copy if it is fighting `enemy` right now, else null.
static func foe_of(enemy: Node) -> Node2D:
	if is_instance_valid(_awake) and is_instance_valid(_awake.brain.target) and _awake.brain.target == enemy \
			and not has_shield(enemy):
		return _awake
	return null


func _ready() -> void:
	gun.stats = stats
	brain = CopyBrain.new(self)
	set_physics_process(false)
	gun.hide()
	_body.hide()


func prepare(player: Player) -> void:
	_player = player
	gun.equip(player.gun.data)
	_fold.flip_h = absf(wrapf(player.gun.global_rotation, -PI, PI)) < PI / 2.0  # the art faces left


## `share` 0 to 1: from a flat heap of brass to a figure with an empty chest.
func unfold(share: float) -> void:
	_fold.frame = mini(int(share * UNFOLD_FRAMES), LIFELESS)


func wake() -> void:
	_awake = self
	_fold.hide()
	_body.show()
	gun.show()
	set_physics_process(true)


## The watch is gone: it stands still for good.
func stop() -> void:
	_awake = null
	set_physics_process(false)
	gun.release_notes(null)
	gun.hide()
	_fold.flip_h = _body.flip_h
	_fold.frame = LIFELESS
	_fold.show()
	_body.hide()


func fall_apart() -> Tween:
	var tween := create_tween()
	for i in FALL:
		tween.tween_callback(_fold.set_frame.bind(i))
		tween.tween_interval(FALL_TIME)
	tween.tween_property(_fold, ^"modulate:a", 0.0, 0.35)
	return tween


## Called by enemy bullets and blasts. A hit doesn't break it, it costs time.
func take_hit(_amount: int) -> bool:
	if _awake != self or _iframes > 0.0:
		return false
	_iframes = HIT_PAUSE
	_flash = 0.1
	AudioManager.play(&"hit_enemy", -4.0)
	hurt.emit()
	return true


func _physics_process(delta: float) -> void:
	_iframes -= delta
	_flash -= delta
	_dash_wait -= delta
	_dash_left -= delta
	var walk: Vector2 = brain.walk(delta, _player)
	if _dash_left > 0.0:
		velocity = _dash_dir * stats.dash_speed
		_leave_ghost(delta)
	else:
		velocity = velocity.limit_length(stats.move_speed).move_toward(walk * stats.move_speed, stats.acceleration * delta)
		if _dash_wait <= 0.0:
			_try_dash()
	move_and_slide()
	var target: Node2D = brain.target
	gun.aim_at(target.global_position if target else _player.get_global_mouse_position())
	gun.tick(delta, target, target != null and brain.sees_target and _dash_left <= 0.0)
	_animate(delta)


func _try_dash() -> void:
	_dash_dir = brain.dash()
	if _dash_dir == Vector2.ZERO:
		return
	_dash_left = stats.dash_time
	_dash_wait = stats.dash_time + stats.dash_cooldown
	_iframes = maxf(_iframes, stats.dash_time + 0.05)
	_ghost_wait = 0.0
	AudioManager.play(&"dash", -10.0)


func _leave_ghost(delta: float) -> void:
	_ghost_wait -= delta
	if _ghost_wait > 0.0:
		return
	_ghost_wait = 0.05
	var ghost := ghost_scene.instantiate() as DashGhost
	get_tree().current_scene.add_child(ghost)
	ghost.copy_pose(_body)


## The player's sheet: row 0 idle, row 1 walk, row 2 dash (sideways, then up or down).
func _animate(delta: float) -> void:
	_body.modulate = Fx.hit_flash_color() if _flash > 0.0 else Color.WHITE
	_body.flip_h = absf(wrapf(gun.rotation, -PI, PI)) < PI / 2.0
	if _dash_left > 0.0:
		var step: int = clampi(int((1.0 - _dash_left / stats.dash_time) * 3.0), 0, 2)
		_body.frame = (12 if absf(_dash_dir.x) > 0.5 else 15) + step
		return
	var walking: bool = velocity.length() > 20.0
	_frame_time += delta / (0.08 if walking else 0.3)
	_body.frame = (6 if walking else 0) + int(_frame_time) % 6


func _exit_tree() -> void:
	if _awake == self:
		_awake = null
