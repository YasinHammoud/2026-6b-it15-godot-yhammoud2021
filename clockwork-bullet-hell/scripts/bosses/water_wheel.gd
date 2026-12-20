class_name WaterWheel
extends Boss
## The Water Wheel, after al-Jazari's water-raising machines. It stands in a channel at the
## top wall and slides along it. Its `River` carries the player: the water flows the way the
## wheel's paddles push it, and every `turn_interval` s the wheel stops and turns round. Its
## `Buckets` throw sweeping streams, and every `wave_interval` s it dips in and sends rows of
## drops with gaps down the room. Phase 2 splits the river, phase 3 lets it carry the bullets
## too and empties all buckets at once. Numbers: BossPhase "Water wheel".

## The wheel stands this far below the top wall, and slides this far to either side.
@export var top_offset: float = 36.0
@export var slide: float = 150.0

const SPIN: float = 1.0  # radians per second at 45 px/s of water
const DROP_SPACING: float = 20.0
const WAVE_GAP_TIME: float = 1.0
## The next gap is at most this many seconds of walking against the current away.
const GAP_REACH: float = 0.8
const GAP_NEAREST: float = 25.0
const SPLASH_FPS: float = 10.0

var _home: Vector2
var _floor: Rect2
var _slid: float = 0.0
var _angle: float = 0.0
var _turn_left: float = 6.0
## > 0: the wheel stands still before it turns the other way.
var _slack_left: float = 0.0
var _turns: int = 0
var _bucket_left: float = 1.5
var _wave_left: float = 4.0
var _wave_warning: float = 0.0
var _waves: int = 0
var _gap_x: float = 0.0
var _reach: float = 60.0
var _splash_time: float = 0.0

@onready var _wheel: Sprite2D = $Body/Wheel
@onready var _buckets: WheelBuckets = $Body/Buckets
@onready var _splash: Sprite2D = $Splash
@onready var _river: River = $River


func _ready() -> void:
	super()
	_buckets.emitter = emitter
	_settle.call_deferred()  # the room knows its walls once it is ready itself


func _settle() -> void:
	_floor = Room.around(self).floor_rect()
	_home = Vector2(_floor.get_center().x, _floor.position.y + top_offset)
	global_position = _home
	_river.fit(_floor)


func is_slack() -> bool:
	return _slack_left > 0.0


func _physics_process(delta: float) -> void:
	if not health.is_alive():
		return
	emitter.active = false  # the buckets fire through it
	var player := get_tree().get_first_node_in_group(&"player") as Player
	var phase := current_phase()
	var scaled: float = delta * TimeWarp.enemy_scale()
	_river.bullet_share = phase.bullet_drift
	_river.split = phase.split_river
	_river.splashes = _pause_left <= 0.0
	_river.tick(delta, phase.current_speed, player)
	_turn_wheel(scaled, phase)
	if player == null or not player.visible or _pause_left > 0.0:
		return
	if is_slack():
		_wait_for_turn(scaled, phase)
	else:
		_work(scaled, phase)
	_make_waves(scaled, phase, player)


func _process(delta: float) -> void:
	super(delta)
	_splash_time += delta * TimeWarp.enemy_scale() * SPLASH_FPS
	_splash.frame = int(_splash_time) % _splash.hframes


func _turn_wheel(delta: float, phase: BossPhase) -> void:
	var speed: float = _river.strength * phase.current_speed / 45.0 * SPIN
	_angle -= _river.way * speed * delta  # the paddles at the bottom push the water
	_wheel.rotation = _angle
	_buckets.turn(_angle, delta, phase)
	_slid += delta * phase.move_speed / slide
	global_position = _home + Vector2(sin(_slid) * slide, 0.0)
	_river.stay()


func _work(delta: float, phase: BossPhase) -> void:
	_turn_left -= delta
	if _turn_left <= 0.0:
		_turns += 1
		_slack_left = phase.turn_warning
		_river.stop()
		AudioManager.play(&"wheel_turn")
		if phase.flood_every > 0 and _turns % phase.flood_every == 0:
			_buckets.flood(phase)
		return
	_bucket_left -= delta
	if _bucket_left <= 0.0:
		_bucket_left = phase.bucket_interval
		# One bucket: to the side the water flows to. Two: to both sides at once.
		_buckets.tip(_river.way, phase)
		if phase.bucket_sides > 1:
			_buckets.tip(-_river.way, phase)


func _wait_for_turn(delta: float, phase: BossPhase) -> void:
	_slack_left -= delta
	if _slack_left <= 0.0:
		_turn_left = phase.turn_interval
		_river.start()
		AudioManager.play(&"gear_click")


func _make_waves(delta: float, phase: BossPhase, player: Player) -> void:
	_wave_left -= delta
	if _wave_left > 0.0:
		return
	if _waves == 0:
		_waves = phase.wave_count
		_wave_warning = phase.wave_warning
		_reach = maxf((player.stats.move_speed - phase.current_speed * River.SLANT.x) * GAP_REACH, GAP_NEAREST * 1.5)
		_gap_x = player.global_position.x
		AudioManager.play(&"bow_creak", -3.0)
	if _wave_warning > 0.0:
		_wave_warning -= delta
		if _waves == phase.wave_count:
			_gap_x = player.global_position.x
		_body.position.y = 8.0 * (1.0 - maxf(_wave_warning, 0.0) / phase.wave_warning)
		if _wave_warning > 0.0:
			return
	_send_wave(phase)
	_waves -= 1
	_wave_left = WAVE_GAP_TIME if _waves > 0 else phase.wave_interval
	_wave_warning = 0.0
	create_tween().tween_property(_body, ^"position:y", 0.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## A row of drops over the whole room with two gaps: one the player can always walk to, one
## far from it. The next wave's near gap is close to this one's.
func _send_wave(phase: BossPhase) -> void:
	var left: float = _floor.position.x + 60.0
	var right: float = _floor.end.x - 60.0
	var side: float = 1.0 if randf() < 0.5 else -1.0
	var near: float = _gap_x + side * randf_range(GAP_NEAREST, _reach)
	if near < left or near > right:
		near = _gap_x - side * randf_range(GAP_NEAREST, _reach)
	_gap_x = clampf(near, left, right)
	var far: float = wrapf(_gap_x + randf_range(0.35, 0.65) * (right - left), left, right)
	var x: float = _floor.position.x + DROP_SPACING / 2.0
	while x < _floor.end.x:
		if minf(absf(x - _gap_x), absf(x - far)) > phase.wave_gap / 2.0:
			var drop := emitter.fire(PI / 2.0, Vector2(x, _floor.position.y + 10.0), phase.wave_speed)
			drop.add_to_group(River.STRAIGHT)
		x += DROP_SPACING
	AudioManager.play(&"wheel_wave")
	Fx.shake(self, &"volley")


## Entrance: dry and still. Water fills the buckets, the first one tips, the wheel starts to
## turn and the river comes in.
func play_intro(intro: BossIntro) -> void:
	_river.reveal(0.0)
	_buckets.fill(0.0)
	_splash.modulate.a = 0.0
	intro.sound(&"gear_click")
	intro.tween.tween_method(_buckets.fill, 0.0, 1.0, 0.55)
	intro.tween.parallel().tween_property(_splash, ^"modulate:a", 1.0, 0.55)
	intro.sound(&"bow_creak")
	intro.tween.tween_method(_buckets.show_tip, 0.0, 1.0, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	intro.sound(&"bucket_pour")
	intro.puff(Vector2(44, 40))
	intro.tween.tween_method(_buckets.show_tip, 1.0, 0.0, 0.25)
	intro.sound(&"wheel_turn")
	intro.shake(&"volley")
	intro.tween.tween_method(_show_angle, 0.0, -PI / 2.0, 0.95).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	intro.tween.parallel().tween_method(_river.reveal, 0.0, 1.0, 0.95)
	intro.tween.tween_callback(_show_angle.bind(0.0))  # a quarter turn looks the same


func _show_angle(angle: float) -> void:
	_wheel.rotation = angle
	_buckets.place(angle)
