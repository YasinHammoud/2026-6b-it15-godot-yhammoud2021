class_name ElephantClock
extends Boss
## The Elephant Clock, after al-Jazari. It walks slowly round the player. Every
## `chime_interval` s it stops and the falcon's ball rolls down the serpent (the warning);
## when it lands on the cymbal the phase's `attack` rings out from there, `chime_rings`
## times, each ring turned half a gap. From phase 2 the rider fires `extra_attack` all the
## while. In phase 3 every `thirteenth_every`th chime is the thirteenth: the whole clock
## glows while the ball rolls, then two rings of `thirteenth_count` bullets leave at once,
## one faster than the other. From phase 2 the ball doesn't stay: after a chime it is thrown at the
## player and keeps rolling (`ChimeBalls`), and from then on every ball in the room rings
## with the clock until it is broken. Numbers: BossPhase "Chime" and "Chime balls".

enum Mode { WALK, CHIME, RING }

## Distance it keeps from the player; inside the band around it, it circles.
@export var keep_distance: float = 130.0
@export var distance_band: float = 25.0
## Speed of the second, slower ring of the thirteenth chime, as a share of the first.
@export var slow_ring_share: float = 0.7
## Seconds it stands still after the thirteenth chime.
@export var rest_time: float = 0.8

const MALLET_REST: float = 0.5
const MALLET_UP: float = -0.9
const MALLET_DOWN: float = 1.7
const WALK_FPS: float = 5.0

var mode: Mode = Mode.WALK
var _timer: float = 0.0
var _chimes: int = 0
var _thirteenth: bool = false
var _rings_left: int = 0
var _ring_angle: float = 0.0
var _circle: float = 1.0
var _steps: float = 0.0
var _shake: float = 0.0

@onready var _sprite: Sprite2D = $Body/Sprite
@onready var _glow: Sprite2D = $Body/Glow
@onready var _ball: PathFollow2D = $Body/BallPath/Ball
@onready var _cymbal: Sprite2D = $Body/Cymbal
@onready var _mallet: Sprite2D = $Body/Mallet
@onready var _rider: BulletEmitter = $Body/RiderEmitter
@onready var _balls: ChimeBalls = $Balls


func _ready() -> void:
	phase_changed.connect(_on_phase_changed)
	super._ready()


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var alive: bool = player != null and player.visible
	var warp: float = TimeWarp.enemy_scale()
	delta *= warp
	velocity = Vector2.ZERO
	emitter.active = false  # the chime fires it
	_rider.active = alive and not (_thirteenth and mode != Mode.WALK)
	if alive:
		_timer -= delta
		match mode:
			Mode.WALK:
				velocity = _walk(player.global_position) * warp
				if _timer <= 0.0:
					_start_chime()
			Mode.CHIME:
				if _timer <= 0.0:
					_start_rings()
			Mode.RING:
				if _timer <= 0.0:
					_next_ring()
	move_and_slide()
	if get_slide_collision_count() > 0:
		_circle = -_circle
	_animate(delta)


## Towards the player, away when too close, round them in between.
func _walk(target: Vector2) -> Vector2:
	var to: Vector2 = target - global_position
	if absf(to.x) > 20.0:
		_body.scale.x = signf(to.x)
	var dir: Vector2 = to.normalized()
	if absf(to.length() - keep_distance) < distance_band:
		dir = dir.orthogonal() * _circle
	elif to.length() < keep_distance:
		dir = -dir
	return dir * current_phase().move_speed


func _start_chime() -> void:
	var phase := current_phase()
	_chimes += 1
	_thirteenth = phase.thirteenth_every > 0 and _chimes % phase.thirteenth_every == 0
	mode = Mode.CHIME
	_timer = phase.thirteenth_telegraph if _thirteenth else phase.chime_telegraph


func _start_rings() -> void:
	mode = Mode.RING
	_ring_angle = randf() * TAU
	var phase := current_phase()
	_rings_left = 1 if _thirteenth else phase.chime_rings
	_next_ring()
	_balls.ring(emitter, phase.ball_ring)
	if _thirteenth:
		_balls.ring(emitter, phase.ball_ring, slow_ring_share)
	# The new ball starts at the feet (always on free floor) and rings from the next chime on.
	var player := get_tree().get_first_node_in_group("player") as Node2D
	_balls.throw(global_position + Vector2(0.0, 30.0), player.global_position, phase)


func _next_ring() -> void:
	var phase := current_phase()
	if _rings_left <= 0:
		_walk_on(phase.chime_interval)
		return
	_rings_left -= 1
	_shake = 0.4
	_mallet.rotation = MALLET_DOWN
	AudioManager.play(&"chime")
	Fx.shake(self, &"volley")
	if _thirteenth:
		_ring(phase.thirteenth_count, 1.0)
		_ring(phase.thirteenth_count, slow_ring_share)
		_timer = rest_time
	else:
		_ring(phase.attack.ring_count, 1.0)
		_timer = phase.chime_ring_gap


## One ring from the cymbal; the next one is turned half a gap.
func _ring(count: int, speed: float) -> void:
	for i in count:
		emitter.fire(_ring_angle + TAU * i / count, emitter.global_position, speed)
	_ring_angle += PI / maxi(count, 1)


func _walk_on(time: float) -> void:
	mode = Mode.WALK
	_thirteenth = false
	_rings_left = 0
	_timer = time


func _on_phase_changed(index: int) -> void:
	_rider.set_attack(data.phases[index].extra_attack, data.phase_change_pause + 0.5)
	_chimes = 0
	_walk_on(data.phases[index].chime_interval)


func _animate(delta: float) -> void:
	_steps += delta * WALK_FPS if velocity != Vector2.ZERO else 0.0
	_sprite.frame = int(_steps) % _sprite.hframes if mode == Mode.WALK else 0
	_glow.frame = _sprite.frame
	var rolled: float = 0.0
	if mode == Mode.CHIME:
		var phase := current_phase()
		var full: float = phase.thirteenth_telegraph if _thirteenth else phase.chime_telegraph
		rolled = clampf(1.0 - _timer / maxf(full, 0.01), 0.0, 1.0)
		_mallet.rotation = lerpf(MALLET_REST, MALLET_UP, rolled)
	else:
		_mallet.rotation = move_toward(_mallet.rotation, MALLET_REST, 4.0 * delta)
	_ball.progress_ratio = minf(pow(rolled, 1.5), 0.999)
	_ball.visible = mode != Mode.RING  # back in the falcon's beak for the next hour
	_glow.modulate.a = rolled if _thirteenth else 0.0
	_shake = maxf(_shake - delta, 0.0)
	_cymbal.rotation = sin(_shake * 60.0) * _shake
	_balls.warn(rolled)
	_cymbal.scale = Vector2.ONE * (1.0 + 0.35 * rolled)  # swells as the ball comes closer


func _on_died() -> void:
	_balls.burst()
	super._on_died()


## Entrance: one chime without bullets, the ball rolls down and the cymbal rings.
func play_intro(intro: BossIntro) -> void:
	intro.sound(&"gear_click")
	intro.tween.tween_method(_roll_in_intro, 0.0, 1.0, 1.0)
	intro.sound(&"chime", 0.0)
	intro.shake(&"ram_stun")
	intro.tween.tween_callback(_ball.hide)
	intro.tween.tween_method(_swing_in_intro, 1.0, 0.0, 0.6)
	intro.tween.tween_method(_roll_in_intro, 0.0, 0.0, 0.0)
	intro.tween.tween_callback(_ball.show)


func _roll_in_intro(rolled: float) -> void:
	_ball.progress_ratio = minf(pow(rolled, 1.5), 0.999)
	_mallet.rotation = lerpf(MALLET_REST, MALLET_UP, rolled)
	_cymbal.scale = Vector2.ONE * (1.0 + 0.35 * rolled)
	_glow.modulate.a = rolled * 0.6


func _swing_in_intro(left: float) -> void:
	_mallet.rotation = lerpf(MALLET_REST, MALLET_DOWN, left)
	_cymbal.rotation = sin(left * 25.0) * 0.4 * left
	_cymbal.scale = Vector2.ONE * (1.0 + 0.35 * left)
	_glow.modulate.a = left * 0.6
