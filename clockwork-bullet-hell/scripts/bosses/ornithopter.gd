class_name Ornithopter
extends Boss
## The Ornithopter: Da Vinci's flying machine. It takes off and flies over the
## room dropping bombs in lines (each bursts into a ring), then its shadow
## marks where it will land: landing hurts anyone under it and fires a ring.
## On the ground it fires the phase's attack, and with `gust_strength` it beats
## its wings: a gust that bends the player's bullets sideways. It can't be hit
## in the air (no collision), only on the ground. Numbers: BossPhase "Flight".

enum Mode { GROUND, TAKE_OFF, FLY, DESCEND }

const FLY_HEIGHT: float = 56.0
## Distance from the landing spot that counts as "under it".
const LAND_RADIUS: float = 40.0
const GUST_TIME: float = 1.4
const GUST_PAUSE: float = 2.2
const SHADOW_WARN: Color = Color(1.6, 0.5, 0.4, 0.6)

@export var bomb_scene: PackedScene
## Flies inside this box around where it was placed (half width, half height).
@export var fly_extent: Vector2 = Vector2(380, 200)
@export var lift_time: float = 0.5

var mode: Mode = Mode.GROUND
var _mode_left: float = 0.0
var _home: Vector2
var _target: Vector2
var _bomb_left: float = 0.0
var _gust_dir: Vector2 = Vector2.ZERO
var _gust_left: float = 0.0
var _gust_wait: float = 1.0
var _flap: float = 0.0
var _height: float = 0.0
var _shadow_color: Color

@onready var _shadow: Sprite2D = $Shadow
@onready var _gust: Sprite2D = $Gust
@onready var _body_sprite: Sprite2D = $Body


func _ready() -> void:
	super._ready()
	_home = global_position
	_shadow_color = _shadow.self_modulate
	_gust.hide()
	_set_mode(Mode.GROUND, current_phase().ground_time)


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var alive: bool = player != null and player.visible
	delta *= TimeWarp.enemy_scale()
	var phase := current_phase()
	match mode:
		Mode.GROUND:
			_update_gust(delta, phase, player)
			if phase.fly_time > 0.0 and _tick(delta):
				_set_mode(Mode.TAKE_OFF, lift_time)
		Mode.TAKE_OFF:
			_height = FLY_HEIGHT * (1.0 - _mode_left / lift_time)
			if _tick(delta):
				_target = _random_point()
				_set_mode(Mode.FLY, phase.fly_time)
		Mode.FLY:
			_fly(delta, phase)
			if _tick(delta):
				_target = _clamp_to_box(player.global_position if alive else _home)
				_set_mode(Mode.DESCEND, phase.land_telegraph)
		Mode.DESCEND:
			global_position = global_position.move_toward(_target, phase.fly_speed * 2.0 * delta)
			_height = FLY_HEIGHT * clampf(_mode_left / phase.land_telegraph, 0.0, 1.0)
			if _tick(delta):
				_land(player, alive)
	emitter.active = alive and mode == Mode.GROUND


func _process(delta: float) -> void:
	super._process(delta)
	_flap += delta * TimeWarp.enemy_scale() * (12.0 if mode != Mode.GROUND else 3.0)
	_body_sprite.frame = int(_flap) % 2
	_body_sprite.position.y = -_height
	_body_sprite.scale = Vector2.ONE * (1.0 + 0.15 * _height / FLY_HEIGHT)
	var warn: bool = mode == Mode.DESCEND and fmod(_mode_left, 0.2) > 0.1
	_shadow.self_modulate = SHADOW_WARN if warn else _shadow_color
	_gust.visible = _gust_left > 0.0


func _fly(delta: float, phase: BossPhase) -> void:
	global_position = global_position.move_toward(_target, phase.fly_speed * delta)
	if global_position.distance_to(_target) < 4.0:
		_target = _random_point()
	_bomb_left -= delta
	if _bomb_left <= 0.0 and bomb_scene:
		_bomb_left = phase.bomb_interval
		var bomb: BossBomb = bomb_scene.instantiate()
		bomb.ring = phase.bomb_ring
		bomb.global_position = global_position
		get_tree().current_scene.add_child(bomb)


func _land(player: Node2D, alive: bool) -> void:
	_height = 0.0
	_set_mode(Mode.GROUND, current_phase().ground_time)
	if alive and global_position.distance_to(player.global_position) < LAND_RADIUS:
		player.take_hit(current_phase().contact_damage)
	emitter.perform(BulletEmitter.Pattern.RING)
	AudioManager.play(&"ram")
	Fx.shake(self, &"ram_stun")


## Wing gusts while landed: every GUST_PAUSE s, GUST_TIME s of wind across the
## line to the player that bends every player bullet toward `_gust_dir`.
func _update_gust(delta: float, phase: BossPhase, player: Node2D) -> void:
	if phase.gust_strength <= 0.0:
		return
	if _gust_left > 0.0:
		_gust_left -= delta
		for bullet: Bullet in get_tree().get_nodes_in_group(&"player_bullets"):
			var speed: float = bullet.velocity.length()
			bullet.velocity = (bullet.velocity + _gust_dir * phase.gust_strength * delta).normalized() * speed
			bullet.rotation = bullet.velocity.angle()
		return
	_gust_wait -= delta
	if _gust_wait <= 0.0 and player != null:
		_gust_wait = GUST_PAUSE
		_gust_left = GUST_TIME
		var to_player: Vector2 = global_position.direction_to(player.global_position)
		_gust_dir = to_player.orthogonal() * (1.0 if randf() < 0.5 else -1.0)
		_gust.global_position = global_position + to_player * 60.0
		_gust.rotation = _gust_dir.angle()
		AudioManager.play(&"dash")


func _tick(delta: float) -> bool:
	_mode_left -= delta
	return _mode_left <= 0.0


func _set_mode(new_mode: Mode, time: float) -> void:
	mode = new_mode
	_mode_left = time
	# In the air nothing hits it and it flies over cover.
	collision_layer = 4 if mode == Mode.GROUND else 0
	if mode != Mode.GROUND:
		_gust_left = 0.0
	if mode == Mode.TAKE_OFF:
		AudioManager.play(&"dash")


func _random_point() -> Vector2:
	return _home + Vector2(randf_range(-fly_extent.x, fly_extent.x), randf_range(-fly_extent.y, fly_extent.y))


func _clamp_to_box(point: Vector2) -> Vector2:
	return point.clamp(_home - fly_extent, _home + fly_extent)
