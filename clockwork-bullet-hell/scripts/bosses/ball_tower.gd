class_name BallTower
extends MiniBoss
## Ball Tower (floor 1), after a rolling ball clock: a crystal ball runs down a track around
## it and fires outwards from where it is, so the side away from it is safe. A lift carries it
## back up without a shot; a bell rings before the next round. From phase 2 on a second ball
## runs on the opposite side.

## Where the balls run around the tower: heights of the track's ends, and its radius there.
const TOP: float = -25.0
const BOTTOM: float = 23.0
const TOP_RADIUS: float = 15.0
const BOTTOM_RADIUS: float = 25.0
## The track is seen from above at a slant: this much of a circle's height is left.
const SLANT: float = 0.45

var is_running: bool = false
var is_ringing: bool = false
## Turns done in this round.
var turns: float = 0.0

var _start_angle: float = 0.0
var _fire_left: float = 0.0
var _lift_left: float = 0.0

@onready var _balls: Array[Node] = [$Body/Ball1, $Body/Ball2]
@onready var _bell: Sprite2D = $Body/Bell


func _enter_phase(index: int, pause: float) -> void:
	super(index, pause)
	_start_lift()


func balls() -> int:
	return current_phase().tower_balls


## The direction ball `index` is in, seen from the tower.
func ball_angle(index: int) -> float:
	return _start_angle + TAU * (turns + float(index) / balls())


func _fight(delta: float, player: Node2D) -> void:
	if is_running:
		_run(delta)
	else:
		_lift(delta, player)


func _run(delta: float) -> void:
	var phase: BossPhase = current_phase()
	var share: float = floorf(turns) / maxf(phase.tower_turns - 1.0, 1.0)
	turns += delta / lerpf(phase.tower_first_turn, phase.tower_last_turn, minf(share, 1.0))
	if turns >= phase.tower_turns:
		_start_lift()
		return
	for i in balls():
		_place_on_track(_balls[i] as Sprite2D, ball_angle(i))
	_fire_left -= delta
	if _fire_left > 0.0:
		return
	_fire_left += phase.tower_fire_gap
	for i in balls():
		emitter.fire(ball_angle(i), (_balls[i] as Node2D).global_position)
	AudioManager.play(&"watch_tick", -8.0)


func _place_on_track(ball: Sprite2D, angle: float) -> void:
	var down: float = turns / current_phase().tower_turns
	var radius: float = lerpf(TOP_RADIUS, BOTTOM_RADIUS, down)
	ball.position = Vector2(cos(angle) * radius, lerpf(TOP, BOTTOM, down) + sin(angle) * radius * SLANT).round()
	ball.show_behind_parent = sin(angle) < 0.0
	ball.frame = int(turns * 16.0) % ball.hframes


func _start_lift() -> void:
	is_running = false
	is_ringing = false
	_lift_left = current_phase().tower_lift


## The cups rise in front of the tower; near the top the bell rings and the round begins.
func _lift(delta: float, player: Node2D) -> void:
	var phase: BossPhase = current_phase()
	_lift_left -= delta
	var up: float = 1.0 - maxf(_lift_left, 0.0) / phase.tower_lift
	for i in _balls.size():
		var ball := _balls[i] as Sprite2D
		ball.visible = i < balls()
		ball.show_behind_parent = false
		ball.position = Vector2((i - (balls() - 1) / 2.0) * 10.0, lerpf(BOTTOM + 8.0, TOP, up)).round()
	if not is_ringing and _lift_left <= phase.tower_bell:
		is_ringing = true
		AudioManager.play(&"chime")
	_bell.frame = 1 + int(_lift_left * 12.0) % 2 if is_ringing else 0
	if _lift_left <= 0.0:
		_bell.frame = 0
		is_running = true
		is_ringing = false
		turns = 0.0
		_fire_left = 0.0
		# Starts on the far side of the player: the first shots go away from them.
		_start_angle = global_position.angle_to_point(player.global_position) + PI
		if balls() > 1:
			_start_angle -= PI / 2.0
