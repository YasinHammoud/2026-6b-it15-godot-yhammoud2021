class_name BenchHammer
extends BenchArm
## The Toolmaker's hammer: marks a spot near the player, swings up over it and slams down.
## Whoever stands there is hit, and a ring of bullets with gaps spreads from the spot.

enum Step { REST, WARN, DOWN }

## The hammer's face is this far below the tool's middle.
const FACE: Vector2 = Vector2(0, 14)
const LIFT: Vector2 = Vector2(0, -34)
const SLAM_TIME: float = 0.1
const DOWN_TIME: float = 0.22
## Extra distance to the player's middle that still counts as standing on the mark.
const BLAST_RADIUS: float = 24.0

## Fires the ring (set by the Toolmaker).
var emitter: BulletEmitter
var step: Step = Step.REST
var _left: float = 0.0
var _hits: int = 0
var _from: Vector2 = Vector2.ZERO
var _spot: Vector2 = Vector2.ZERO
var _player: Player
var _phase: BossPhase

@onready var _mark: Sprite2D = $Mark


func _ready() -> void:
	super()
	_mark.hide()


func is_free() -> bool:
	return step == Step.REST


func strike(player: Player, phase: BossPhase) -> void:
	_player = player
	_phase = phase
	_hits = phase.hammer_hits
	_aim()


func tick(delta: float) -> void:
	_left -= delta
	match step:
		Step.REST:
			_go_back(delta)
		Step.WARN:
			_mark.modulate.a = 1.0 if fmod(_left, 0.16) > 0.06 else 0.45
			_swing()
			if _left <= 0.0:
				_slam()
		Step.DOWN:
			reach(to_local(_spot - FACE))
			if _left <= 0.0:
				if _hits > 0 and _player.visible:
					_aim()
				else:
					step = Step.REST


## Entrance: lifts the resting hammer by `share`.
func lift(share: float) -> void:
	reach(rest + LIFT * share)


func _aim() -> void:
	_hits -= 1
	step = Step.WARN
	_left = _phase.hammer_warning
	_from = _tool.global_position
	var way: Vector2 = _player.global_position - global_position
	_spot = global_position + way.limit_length(_phase.hammer_reach)
	_mark.global_position = _spot
	_mark.show()
	AudioManager.play(&"gear_click")


## Up over the spot for most of the warning, then straight down.
func _swing() -> void:
	var over: Vector2 = _spot - FACE + LIFT
	if _left > SLAM_TIME:
		var share: float = 1.0 - (_left - SLAM_TIME) / (_phase.hammer_warning - SLAM_TIME)
		reach(to_local(_from.lerp(over, ease(minf(share * 1.3, 1.0), 0.4))))
	else:
		reach(to_local(over.lerp(_spot - FACE, 1.0 - maxf(_left, 0.0) / SLAM_TIME)))


func _slam() -> void:
	step = Step.DOWN
	_left = DOWN_TIME
	_mark.hide()
	reach(to_local(_spot - FACE))
	if _player.visible and _player.global_position.distance_to(_spot) < BLAST_RADIUS:
		_player.take_hit(_phase.contact_damage)
	var side: int = _phase.hammer_ring / _phase.hammer_gaps  # places from one gap to the next
	var offset: float = randf() * TAU
	for i in side * _phase.hammer_gaps:
		if i % side >= _phase.hammer_gap_size:
			emitter.fire(offset + TAU * i / (side * _phase.hammer_gaps), _spot)
	AudioManager.play(&"bench_hammer")
	Fx.spawn(self, Fx.DASH_DUST, _spot)
	Fx.shake(self, &"volley")
