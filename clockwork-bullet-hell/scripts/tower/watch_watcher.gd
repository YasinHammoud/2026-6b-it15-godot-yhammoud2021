class_name WatchWatcher
extends Node
## What the player does with a wound watch (child `Watch` of the HabitTracker, which runs it):
## one note per wound spring. Its clock only runs while they could use it. Using it before it is
## wound, paid with ticks, is a note of its own.

const NEED: StringName = &"need"
const ONCE: StringName = &"once"
const SAVED: StringName = &"saved"
const BETWEEN: StringName = &"between"

var _tracker: HabitTracker
var _slot: WatchSlot
var _rules: TrackingRules
## Seconds this spring has been wound and could be used in this fight.
var _clock: float = 0.0
## This spring has its note already.
var _answered: bool = false


func setup(tracker: HabitTracker) -> void:
	_tracker = tracker
	_slot = tracker.player.watch_slot
	_rules = tracker.rules


## The fight is over: a spring that is still wound starts anew in the next one.
func drop() -> void:
	_clock = 0.0
	_answered = false


func tick(delta: float) -> void:
	if _slot.is_lent():
		return
	if _slot.cost() > 0:  # not wound (cost() also calls it wound when only a rounding error is missing)
		drop()
		return
	if _answered or not _tracker.is_recording() or not _slot.can_use():
		return
	_clock += delta
	if _clock >= _rules.saved_time:
		_answered = true
		_note(&"watch", SAVED, [NEED, ONCE, SAVED, BETWEEN])


## The player uses the watch now. HabitTracker calls this before the use changes anything: the
## spring, the ticks, the bullets and the danger are still what the player saw.
func used() -> void:
	if _tracker.is_recording():
		if _slot.cost() > 0:
			_note(&"early", &"ticks", [&"ticks"])
		elif not _answered:
			_note(&"watch", _answer(), [NEED, ONCE, SAVED, BETWEEN])
	drop()  # what a Fusee has stored is a new spring


func _answer() -> StringName:
	if _tracker.danger.is_watch_needed() or _tracker.player.health.hp <= _rules.low_health:
		return NEED
	return ONCE if _clock <= _rules.once_time else BETWEEN


## Whether it was wound is the question here, so it is no part of the situation.
func _note(question: StringName, answer: StringName, possible: Array[StringName]) -> void:
	var at: Dictionary[StringName, StringName] = _tracker.situation()
	at.erase(&"wound")
	_tracker.note(question, answer, possible, at)
