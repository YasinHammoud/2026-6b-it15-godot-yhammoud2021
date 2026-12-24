class_name DangerSeeker
extends RefCounted
## Looks for danger every few frames and keeps the open moment up to date: when it begins,
## which bullets belong to it and what the player could do about them. What they did is for
## DangerWatcher to say. It does one thing per frame, so that no frame takes too long.

var forecast: DangerForecast
var course: PlayerCourse
## The open moment and how the player walks out of it, or null.
var moment: DangerMoment
var escape: DangerEscape
var _tracker: HabitTracker
var _player: Player
var _rules: TrackingRules
var _check_left: float = 0.0
var _rest_left: float = 0.0
## How long a danger found by the next _seek() has been there already, on average.
var _unseen: float = 0.0
## What is left to do in the next frames.
var _is_scan_due: bool = false
var _is_seek_due: bool = false
var _is_walk_due: bool = false


func _init(tracker: HabitTracker) -> void:
	_tracker = tracker
	_player = tracker.player
	_rules = tracker.rules
	forecast = DangerForecast.new(_player, _rules)
	course = PlayerCourse.new(_rules)


## Every frame, before the moment is judged.
func follow(delta: float) -> void:
	_rest_left -= delta
	_check_left -= delta
	_unseen += delta
	course.tick(delta, _player)


## Every frame, after that. `is_answered`: a dash has answered it already.
func look(is_answered: bool) -> void:
	if is_answered:
		return
	if _is_walk_due:
		ask_for_walk()
	elif _is_seek_due:
		_seek()
	elif _is_scan_due:
		_scan()
	elif course.has_jumped or (_check_left < 0.001 and course.is_steady()):
		_review()
		if moment:
			_is_scan_due = true
		else:
			_scan()


## Everything at once: the player answers right now. The danger may have come up since the
## last look.
func look_now() -> void:
	_review()
	_scan()
	_seek()
	ask_for_walk()
	if moment:
		moment.allow(_ready_answers())


func close() -> void:
	moment = null
	escape = null
	_is_scan_due = false
	_is_seek_due = false
	_is_walk_due = false
	_rest_left = _rules.rest_time


## Could walking have saved them? Asked one frame after the moment began, or when it ends.
func ask_for_walk() -> void:
	if _is_walk_due and moment and forecast.safe_walk_exists():
		moment.allow([DangerWatcher.WALK])
	_is_walk_due = false


## Is the player still in danger, and what has got ready since? That is a choice too.
func _review() -> void:
	if moment:
		escape.look(course, _player, TimeWarp.bullet_scale(), moment.age)
		if escape.is_doomed():
			moment.allow(_ready_answers())


## Looks at every bullet, one frame before _seek() needs it: that alone takes half the time.
func _scan() -> void:
	# A new danger began with the last jump, or somewhere between the last scan and this one.
	if not _is_seek_due:
		_unseen = (_rules.check_every - _check_left) / 2.0
	_check_left = _rules.check_every
	_is_scan_due = false
	_is_seek_due = _can_seek()
	if _is_seek_due:
		forecast.scan()


func _can_seek() -> bool:
	return moment.age <= _rules.join_time if moment else (_rest_left <= 0.0 and _tracker.is_recording())


## Looks ahead along the player's course: opens a moment, or adds bullets to the open one.
func _seek() -> void:
	_is_seek_due = false
	if not _can_seek():
		return
	var hits: Array[Bullet] = forecast.hits_within(course.velocity, _rules.look_ahead)
	if hits.is_empty():
		return
	if moment == null:
		moment = DangerMoment.new(_rules, _ready_answers(), _tracker.situation())
		moment.age = minf(_unseen, course.age())
		escape = DangerEscape.new(moment, course.steer, _rules)
		_is_walk_due = true
	var shadow := WalkPath.new(_player, course.velocity, _rules.longest)
	for bullet in hits:
		if not moment.has(bullet):
			moment.add(DangerThreat.new(bullet, forecast.reach_of(bullet), shadow, _player.global_position, _rules))


## The answers that need something to be ready.
func _ready_answers() -> Array[StringName]:
	var could: Array[StringName] = []
	if _player.is_dash_ready():
		could.append_array([DangerWatcher.THROUGH, DangerWatcher.AWAY])
	if _player.watch_slot.can_use() and _player.watch_slot.protects():
		could.append(DangerWatcher.WATCH)
	return could
