class_name WheelBuckets
extends Node2D
## The eight buckets of the Water Wheel (placed sprites). They hang upright while the wheel
## turns. A bucket shakes (the warning), then tips over and throws its drops one after
## another, sweeping from the far side towards the wall on its side.

const RADIUS: float = 43.0
const SHAKE: float = 0.22  # radians
const TIP: float = 1.9
const DROP_TIME: float = 0.06
## The stream sweeps between these angles, measured from straight down towards its side.
const SWEEP_FROM: float = -0.55
const SWEEP_TO: float = 1.2
const FLOOD_EDGE: float = 0.25

## One bucket that is about to pour or pouring.
class Pour:
	var bucket: int
	var side: float
	var warning: float
	var drops: int
	var total: int
	var wait: float = 0.0
	var shift: float = 0.0

var emitter: BulletEmitter
var _pours: Array[Pour] = []
## > 0: all buckets shake, then they empty at once.
var _flood_left: float = 0.0
var _angle: float = 0.0
var _time: float = 0.0

@onready var _sprites: Array[Node] = get_children()


func _ready() -> void:
	place(0.0)


func turn(angle: float, delta: float, phase: BossPhase) -> void:
	_time += delta
	place(angle)
	if _flood_left > 0.0:
		_flood_left -= delta
		for bucket: Sprite2D in _sprites:
			bucket.rotation = sin(_time * 45.0) * SHAKE
		if _flood_left <= 0.0:
			_pour_flood(phase)
	for pour in _pours.duplicate():
		_run(pour, delta)


func place(angle: float) -> void:
	_angle = angle
	for i in _sprites.size():
		(_sprites[i] as Sprite2D).position = (Vector2.from_angle(_angle_of(i)) * RADIUS).round()


## The bucket at `side` (1 right, -1 left) shakes, then pours.
func tip(side: float, phase: BossPhase) -> void:
	var pour := Pour.new()
	pour.side = side
	pour.bucket = _nearest(0.0 if side > 0.0 else PI)
	pour.warning = phase.bucket_warning
	pour.total = phase.bucket_drops
	pour.drops = phase.bucket_drops
	pour.shift = randf_range(-0.15, 0.15)
	_pours.append(pour)
	AudioManager.play(&"gear_click", -4.0)


## Every bucket at once, when the time the wheel stands still is over.
func flood(phase: BossPhase) -> void:
	_flood_left = phase.turn_warning - 0.05


func is_flooding() -> bool:
	return _flood_left > 0.0


func _run(pour: Pour, delta: float) -> void:
	var bucket := _sprites[pour.bucket] as Sprite2D
	if pour.warning > 0.0:
		pour.warning -= delta
		bucket.rotation = sin(_time * 45.0) * SHAKE
		if pour.warning <= 0.0:
			AudioManager.play(&"bucket_pour")
		return
	if pour.drops <= 0:
		bucket.frame = 1
		bucket.rotation = move_toward(bucket.rotation, 0.0, 7.0 * delta)
		if is_zero_approx(bucket.rotation):
			bucket.frame = 0
			_pours.erase(pour)
		return
	bucket.rotation = TIP * pour.side * (1.0 - float(pour.drops) / pour.total * 0.5)
	pour.wait -= delta
	while pour.wait <= 0.0 and pour.drops > 0:
		pour.wait += DROP_TIME
		var share: float = 1.0 - float(pour.drops - 1) / maxi(pour.total - 1, 1)
		var off: float = lerpf(SWEEP_FROM, SWEEP_TO, share) + pour.shift
		emitter.fire(PI / 2.0 - pour.side * off, bucket.global_position + Vector2(0, 10))
		pour.drops -= 1


## A fan over the whole room, every second drop slower.
func _pour_flood(phase: BossPhase) -> void:
	for bucket: Sprite2D in _sprites:
		bucket.rotation = 0.0
	for i in phase.flood_drops:
		var angle: float = lerpf(FLOOD_EDGE, PI - FLOOD_EDGE, float(i) / (phase.flood_drops - 1))
		emitter.fire(angle, global_position + Vector2(0, 40), 1.0 if i % 2 == 0 else 0.75)
	AudioManager.play(&"wheel_flood")
	Fx.shake(self, &"boss_phase")


func _angle_of(index: int) -> float:
	return _angle + TAU * (index + 0.5) / _sprites.size()


func _nearest(angle: float) -> int:
	var best: int = 0
	for i in _sprites.size():
		if absf(angle_difference(_angle_of(i), angle)) < absf(angle_difference(_angle_of(best), angle)):
			best = i
	return best


## Entrance: the first `share` of the buckets are full.
func fill(share: float) -> void:
	for i in _sprites.size():
		(_sprites[i] as Sprite2D).frame = 0 if share * _sprites.size() > i else 1


## Entrance: the bucket on the right tips over, 0 to 1.
func show_tip(share: float) -> void:
	(_sprites[_nearest(0.0)] as Sprite2D).rotation = TIP * share
