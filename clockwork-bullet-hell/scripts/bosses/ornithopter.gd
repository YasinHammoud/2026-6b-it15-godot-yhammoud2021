class_name Ornithopter
extends Boss
## The Ornithopter: Da Vinci's flying machine. It takes off and, dropping bombs
## (each bursts into a ring), takes turns loosely following the player and
## circling them. Its nose points where it flies, or at the player on the
## ground. Then its shadow
## marks where it will land: landing hurts anyone under it and fires a ring.
## On the ground it fires the phase's attack, and with `gust_strength` it beats
## its wings: a gust that bends the player's bullets sideways. It can't be hit
## in the air (no collision), only on the ground. Numbers: BossPhase "Flight".

enum Mode { GROUND, TAKE_OFF, FLY, DESCEND }

const FLY_HEIGHT: float = 56.0
## Distance from the landing spot that counts as "under it".
const LAND_RADIUS: float = 40.0
const GUST_TIME: float = 1.4
const GUST_FPS: float = 14.0
const GUST_PAUSE: float = 2.2
## Random miss around the player while following, so bombs don't always land on them.
const FOLLOW_MISS: float = 45.0
const SHADOW_WARN: Color = Color(1.6, 0.5, 0.4, 0.6)

@export var bomb_scene: PackedScene
## Stays this far inside the room's walls while flying.
@export var wall_margin: float = 40.0
@export var lift_time: float = 0.5
## How fast the nose turns (higher = snappier).
@export var face_speed: float = 6.0

var mode: Mode = Mode.GROUND
var _mode_left: float = 0.0
var _home: Vector2
var _bounds: Rect2 = Rect2()
var _target: Vector2
var _circling: bool = false
var _move_left: float = 0.0
var _orbit_side: float = 1.0
var _miss: Vector2 = Vector2.ZERO
var _bomb_left: float = 0.0
var _gust_dir: Vector2 = Vector2.ZERO
var _gust_left: float = 0.0
var _gust_wait: float = 1.0
var _flap: float = 0.0
var _height: float = 0.0
var _shadow_color: Color

@onready var _shadow: Sprite2D = $Shadow
## Placed wind sprites (animated sheet), children of Gust, one behind the other.
@onready var _gust: Node2D = $Gust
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
				velocity = Vector2.ZERO
				_find_bounds()
				_circling = randf() < 0.5
				_move_left = 0.0
				_set_mode(Mode.FLY, phase.fly_time)
		Mode.FLY:
			_fly(delta, phase, player.global_position if alive else _home)
			if _tick(delta):
				_target = _clamp_to_box(player.global_position if alive else _home)
				_set_mode(Mode.DESCEND, phase.land_telegraph)
		Mode.DESCEND:
			global_position = global_position.move_toward(_target, phase.fly_speed * 2.0 * delta)
			_height = FLY_HEIGHT * clampf(_mode_left / phase.land_telegraph, 0.0, 1.0)
			if _tick(delta):
				_land(player, alive)
	_face(delta, player if alive else null)
	emitter.active = alive and mode == Mode.GROUND


func _process(delta: float) -> void:
	super._process(delta)
	_flap += delta * TimeWarp.enemy_scale() * (12.0 if mode != Mode.GROUND or _gust_left > 0.0 else 3.0)
	_body_sprite.frame = int(_flap) % 2
	_body_sprite.position.y = -_height
	_body_sprite.scale = Vector2.ONE * (1.0 + 0.15 * _height / FLY_HEIGHT)
	var warn: bool = mode == Mode.DESCEND and fmod(_mode_left, 0.2) > 0.1
	_shadow.self_modulate = SHADOW_WARN if warn else _shadow_color
	_animate_gust()


## Swaps between following and circling `center` every `fly_switch_time` s.
func _fly(delta: float, phase: BossPhase, center: Vector2) -> void:
	_move_left -= delta
	if _move_left <= 0.0:
		_move_left = phase.fly_switch_time
		_circling = not _circling
		_orbit_side = 1.0 if randf() < 0.5 else -1.0
		_miss = Vector2.from_angle(randf() * TAU) * FOLLOW_MISS
	_target = center + _miss
	if _circling:
		# Aim a bit ahead on the circle around the player.
		var angle: float = center.angle_to_point(global_position) + _orbit_side * 0.7
		_target = center + Vector2.from_angle(angle) * phase.circle_radius
	_target = _clamp_to_box(_target)
	var wanted: Vector2 = global_position.direction_to(_target) * phase.fly_speed
	velocity = velocity.move_toward(wanted, phase.fly_turn * delta)
	global_position = _clamp_to_box(global_position + velocity * delta)
	_bomb_left -= delta
	if _bomb_left <= 0.0 and bomb_scene:
		_bomb_left = phase.bomb_interval
		var bomb: BossBomb = bomb_scene.instantiate()
		bomb.ring = phase.bomb_ring
		bomb.global_position = global_position
		get_tree().current_scene.add_child(bomb)


## Turns the sprite (drawn nose up) to the player on the ground, else to where it flies.
func _face(delta: float, player: Node2D) -> void:
	var look: Vector2 = velocity
	if mode == Mode.DESCEND:
		look = _target - global_position
	elif mode != Mode.FLY:
		look = player.global_position - global_position if player else Vector2.ZERO
	if look.length() > 4.0:
		var angle: float = look.angle() + PI / 2.0
		_body_sprite.rotation = lerp_angle(_body_sprite.rotation, angle, 1.0 - exp(-face_speed * delta))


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
		_gust.global_position = global_position + to_player * 100.0
		_gust.rotation = _gust_dir.angle()
		AudioManager.play(&"dash")


## Plays the wind sheet on every placed streak, each a few frames apart, fading in and out.
func _animate_gust() -> void:
	_gust.visible = _gust_left > 0.0
	if not _gust.visible:
		return
	var time: float = GUST_TIME - _gust_left
	_gust.modulate.a = clampf(minf(time, _gust_left) / 0.2, 0.0, 1.0)
	for i in _gust.get_child_count():
		var streak := _gust.get_child(i) as Sprite2D
		streak.frame = (int(time * GUST_FPS) + i * 3) % streak.hframes
		streak.flip_v = _gust_dir.x < 0.0  # keeps the curls upright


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


## The room's floor, looked up at take-off because the room is ready after its boss.
func _find_bounds() -> void:
	var node: Node = get_parent()
	while node != null and not node is Room:
		node = node.get_parent()
	if node is Room:
		_bounds = (node as Room).floor_rect().grow(-wall_margin)


func _clamp_to_box(point: Vector2) -> Vector2:
	return point.clamp(_bounds.position, _bounds.end) if _bounds.has_area() else point


## Entrance: it looks at you, beats its wings three times and a gust blows your way.
func play_intro(intro: BossIntro) -> void:
	var dir: Vector2 = global_position.direction_to(intro.player.global_position)
	var turn: float = wrapf(dir.angle() + PI / 2.0 - _body_sprite.rotation, -PI, PI)
	intro.tween.tween_property(_body_sprite, ^"rotation", _body_sprite.rotation + turn, 0.25)
	for i in 3:
		intro.tween.tween_property(_body_sprite, ^"frame", 1, 0.0)
		intro.sound(&"dash", -4.0 + i * 2.0)
		intro.puff(Vector2(-34, 26))
		intro.puff(Vector2(34, 26))
		intro.tween.tween_property(_body_sprite, ^"position:y", -8.0 - i * 4.0, 0.12).set_ease(Tween.EASE_OUT)
		intro.tween.tween_property(_body_sprite, ^"frame", 0, 0.0)
		intro.tween.tween_property(_body_sprite, ^"position:y", 0.0, 0.14).set_ease(Tween.EASE_IN)
	intro.shake(&"volley")
	intro.tween.tween_callback(_aim_intro_gust.bind(dir))
	intro.tween.tween_method(_blow_intro_gust, 0.0, GUST_TIME, 0.8)


func _aim_intro_gust(dir: Vector2) -> void:
	_gust_dir = dir
	_gust.global_position = global_position + dir * 70.0
	_gust.rotation = dir.angle()


func _blow_intro_gust(time: float) -> void:
	_gust_left = GUST_TIME - time
	_animate_gust()
