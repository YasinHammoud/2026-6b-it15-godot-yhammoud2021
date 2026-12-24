class_name DangerWatcher
extends Node
## What the player does when a bullet is about to hit them (child `Danger` of the
## HabitTracker, which runs it). A moment opens when a bullet they could see will hit if they go
## on as they do (DangerSeeker), and ends with their first real answer: a dash, a watch that
## protects, walking out of it (DangerEscape), or a hit. Bullets that would have missed anyway
## are false alarms.

const THROUGH: StringName = &"through"
const AWAY: StringName = &"away"
const WALK: StringName = &"walk"
const WATCH: StringName = &"watch"
const NONE: StringName = &"none"
## How far a bullet and the player move between a hit and the news of it, px.
const HIT_SLACK: float = 6.0

var seeker: DangerSeeker
var _tracker: HabitTracker
var _player: Player
## A dash that answers the moment, until it is clear what it did.
var _dashing: bool = false
var _dash_from: Vector2
var _dash_way: Vector2
## What the watch use that comes next will mean, or nothing (see before_watch).
var _watch_answer: StringName = &""
var _is_watch_needed: bool = false


func setup(tracker: HabitTracker) -> void:
	_tracker = tracker
	_player = tracker.player
	seeker = DangerSeeker.new(tracker)
	_player.own_dash.connect(_on_own_dash)
	_player.dodged_bullet.connect(_on_dodged_bullet)
	_player.hit.connect(_on_hit)
	# The last hit ends the climb inside GameState.set_health(), before `hit`. This signal
	# comes just before that, so the note is still in time.
	GameState.health_changed.connect(_on_health_changed)


## A bullet is about to hit, and the player has not answered it yet.
func in_danger() -> bool:
	return seeker.moment != null


## In before_watch(), a bullet was still about to hit them: they had not walked clear of it.
## Any watch may be used then, also one that doesn't protect.
func is_watch_needed() -> bool:
	return _is_watch_needed


## Forgets the open moment: it can't be judged any more.
func drop() -> void:
	seeker.close()
	_dashing = false
	_watch_answer = &""


func tick(delta: float) -> void:
	seeker.follow(delta)
	if in_danger():
		_judge(delta)
	seeker.look(_dashing)


## Right before the watch does anything. HabitTracker calls this, and watch_used() after it:
## a use may stop the bullets, start a dash or make the watch rest, so it is judged now.
func before_watch() -> void:
	_watch_answer = &""
	_is_watch_needed = false
	if _dashing:
		return
	seeker.look_now()
	if not in_danger():
		return
	var moved: StringName = _moved_clear()
	_is_watch_needed = moved == DangerEscape.NOTHING
	if _player.watch_slot.protects():
		_watch_answer = WATCH if _is_watch_needed else moved


func watch_used() -> void:
	if in_danger() and _watch_answer != &"":
		_finish(_watch_answer)


func _judge(delta: float) -> void:
	if not _tracker.is_in_control() or not (_dashing or _tracker.is_recording()):
		drop()  # held, or untouchable and not by an answer
		return
	var moment: DangerMoment = seeker.moment
	moment.tick(delta, _player.global_position)
	if _dashing:
		if not _player.is_dodging():
			_finish_dash()
		return
	seeker.escape.tick(seeker.course, _player, TimeWarp.bullet_scale())
	if moment.is_over():
		_finish(seeker.escape.outcome())


## Not in danger any more, because they moved: then this dash or watch use is about something
## else. Nothing if they are still in danger.
func _moved_clear() -> StringName:
	return seeker.escape.outcome_if_clear(seeker.course, _player, TimeWarp.bullet_scale())


## Nothing touched them while they dashed: the way they went decides.
func _finish_dash() -> void:
	_finish(THROUGH if seeker.moment.dashed_past(_dash_from, _dash_way, _player.global_position) else AWAY)


## Writes the note, or throws the moment away. What the player did was possible, even if
## nobody believed it.
func _finish(answer: StringName) -> void:
	seeker.ask_for_walk()
	var moment: DangerMoment = seeker.moment
	drop()
	if answer in [THROUGH, AWAY]:
		moment.allow([THROUGH, AWAY])
	elif answer in [WALK, WATCH]:
		moment.allow([answer])
	if answer == DangerEscape.NOTHING:
		_tracker.discard(&"false_alarm")
	elif answer == DangerEscape.TOO_EARLY:
		_tracker.discard(&"drift")
	elif moment.possible.size() < 2:
		_tracker.discard(&"forced")
	else:
		_tracker.note(&"danger", answer, moment.possible, moment.situation)


func _on_own_dash(way: Vector2) -> void:
	seeker.look_now()
	if not in_danger():
		return
	var moved: StringName = _moved_clear()
	if moved != DangerEscape.NOTHING:
		_finish(moved)
		return
	_dashing = true
	_dash_from = _player.global_position
	_dash_way = way


## Only a bullet of this moment, and only while the dash carries them: one that flies into the
## safe moment after landing was not dashed through.
func _on_dodged_bullet() -> void:
	if _dashing and _player.is_dashing() and seeker.moment.has(_player.last_dodged):
		_finish(THROUGH)


func _on_health_changed(health: int) -> void:
	if health <= 0:
		_on_hit()


func _on_hit() -> void:
	if not in_danger():
		return
	if _dashing:
		_finish_dash()  # the hit came as the safe time ended; the dash was still the answer
	elif seeker.moment.touches(_player.global_position, HIT_SLACK):
		_finish(NONE)
	else:
		drop()  # something else hit them
