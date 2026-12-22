class_name DangerWatcher
extends Node
## What the player does when a bullet is about to hit them (child `Danger` of the
## HabitTracker, which runs it). A moment opens when a bullet they could see will hit if they go
## on as they do, and ends with their first real answer: a dash, a watch that protects, a change
## of course that saved them, or a hit. Bullets that would have missed anyway are false alarms.

const THROUGH: StringName = &"through"
const AWAY: StringName = &"away"
const WALK: StringName = &"walk"
const WATCH: StringName = &"watch"
const NONE: StringName = &"none"
## How far a bullet and the player move between a hit and the news of it, px.
const HIT_SLACK: float = 6.0

var forecast: DangerForecast
var _tracker: HabitTracker
var _player: Player
var _rules: TrackingRules
var _moment: DangerMoment
var _check_left: float = 0.0
var _rest_left: float = 0.0
## A dash that answers the moment, until it is clear what it did.
var _dashing: bool = false
var _dash_from: Vector2
var _dash_way: Vector2
var _course: PlayerCourse


func setup(tracker: HabitTracker) -> void:
	_tracker = tracker
	_player = tracker.player
	_rules = tracker.rules
	forecast = DangerForecast.new(_player, _rules)
	_course = PlayerCourse.new(_rules)
	_player.own_dash.connect(_on_own_dash)
	_player.dodged_bullet.connect(_on_dodged_bullet)
	_player.hit.connect(_on_hit)
	# The last hit ends the climb inside GameState.set_health(), before `hit`. This signal
	# comes just before that, so the note is still in time.
	GameState.health_changed.connect(_on_health_changed)


## A bullet is about to hit, and the player has not answered it yet.
func in_danger() -> bool:
	return _moment != null


## Forgets the open moment: it can't be judged any more.
func drop() -> void:
	_moment = null
	_dashing = false
	_rest_left = _rules.rest_time


func tick(delta: float) -> void:
	_rest_left -= delta
	_check_left -= delta
	_course.tick(delta, _player)
	if _moment and not _tracker.is_in_control():
		drop()
	elif _moment and not _dashing and not _tracker.is_recording():
		drop()  # untouchable, and not by an answer
	if _moment:
		_judge(delta)
	var may_join: bool = _moment != null and not _dashing and _moment.age <= _rules.join_time
	if _check_left <= 0.0 and _course.is_steady() and (may_join or _may_start()):
		_check()


## The watch was used. HabitTracker calls this.
func watch_used() -> void:
	if _moment == null or _dashing or not _player.watch_slot.protects():
		return
	_finish(WALK if _is_walked_clear() else WATCH)


func _may_start() -> bool:
	return _moment == null and _rest_left <= 0.0 and _tracker.is_recording()


## Looks ahead along the player's course: opens a moment, or adds bullets to the open one.
func _check() -> void:
	_check_left = _rules.check_every
	var hits: Array[Bullet] = forecast.hits_within(_course.velocity, _rules.look_ahead)
	if hits.is_empty():
		return
	if _moment == null:
		var could: Array[StringName] = _ready_answers()
		if forecast.safe_walk_exists():
			could.append(WALK)
		_moment = DangerMoment.new(_rules, could, _tracker.situation())
	var shadow := WalkPath.new(_player, _course.velocity, _rules.longest)
	for bullet in hits:
		if not _moment.has(bullet):
			_moment.threats.append(DangerThreat.new(bullet, forecast.reach_of(bullet), shadow,
				_course.steer, _player.global_position, _rules))


func _judge(delta: float) -> void:
	var had_turned: bool = _moment.has_turned()
	_moment.tick(delta, _player.global_position, _course.steer)
	if _dashing:
		if not _player.is_dodging():
			_finish_dash()
		return
	if not had_turned and _moment.has_turned():
		_moment.allow(_ready_answers())  # what got ready since was a choice too
	if not _moment.is_over():
		return
	if _moment.walked_out():
		_finish(WALK)
	else:
		drop()
		_tracker.discard(&"false_alarm")


## Nothing touched them while they dashed: the way they went decides.
func _finish_dash() -> void:
	_finish(THROUGH if _moment.dashed_past(_dash_from, _dash_way, _player.global_position) else AWAY)


func _finish(answer: StringName) -> void:
	var moment: DangerMoment = _moment
	drop()
	if answer in [THROUGH, AWAY]:
		moment.allow([THROUGH, AWAY])
	elif answer != NONE:
		moment.allow([answer])
	if moment.possible.size() < 2:
		_tracker.discard(&"forced")
	else:
		_tracker.note(&"danger", answer, moment.possible, moment.situation)


## The answers that need something to be ready.
func _ready_answers() -> Array[StringName]:
	var could: Array[StringName] = []
	if _player.is_dash_ready():
		could.append_array([THROUGH, AWAY])
	if _player.watch_slot.can_use() and _player.watch_slot.protects():
		could.append(WATCH)
	return could


## Going on or stopping here, both have to be safe: who only backs off, or just turned, is
## still in the line of fire.
func _is_walked_clear() -> bool:
	var paths: Array[WalkPath] = [WalkPath.new(_player, _course.velocity, _rules.look_ahead),
		WalkPath.new(_player, Vector2.ZERO, _rules.look_ahead)]
	return _moment.is_walked_clear(paths, TimeWarp.bullet_scale())


func _on_own_dash(way: Vector2) -> void:
	if _may_start():
		_check()  # the danger may have come up since the last look
	if _moment == null:
		return
	if _is_walked_clear():
		_finish(WALK)
		return
	_dashing = true
	_dash_from = _player.global_position
	_dash_way = way


## Only while the dash carries them: one that flies into the safe moment after landing was
## not dashed through.
func _on_dodged_bullet() -> void:
	if _dashing and _player.is_dashing():
		_finish(THROUGH)


func _on_health_changed(health: int) -> void:
	if health <= 0:
		_on_hit()


func _on_hit() -> void:
	if _moment == null:
		return
	if _dashing:
		_finish_dash()  # the hit came as the safe time ended; the dash was still the answer
	elif _moment.touches(_player.global_position, HIT_SLACK):
		_finish(NONE)
	else:
		drop()  # something else hit them
