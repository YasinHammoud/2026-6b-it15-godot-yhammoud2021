class_name DangerEscape
extends RefCounted
## Did the player walk out of a dangerous moment on purpose, or did they just move on? On
## purpose is one jump of their course, at a time a person can react, away from a way that
## would have been hit, onto one that stays safe until the danger is over. Everything else
## that saved them is drift: a circle, a step too early or too late, or one that may have been
## an answer but came in the rhythm in which they always move.

const WALK: StringName = &"walk"
## Moved on, though there was time to react.
const DRIFT: StringName = &"drift"
## Moved on before anybody could react: there was no choice yet.
const TOO_EARLY: StringName = &"too_early"
const NOTHING: StringName = &""

var _moment: DangerMoment
var _rules: TrackingRules
var _first_steer: Vector2
## They steer another way than at first: without that, moving on didn't save them.
var _has_steered: bool = false
## Going on as they do now, a bullet hits.
var _is_doomed: bool = true
## The age of the moment at which going on became safe.
var _safe_since: float = 0.0
## The last jump was an answer, if it stays safe: a walk, or drift if it came in a rhythm.
var _has_answered: bool = false
var _answer: StringName = WALK
## Going on and stopping are both safe: what they do now is no part of the answer any more.
var _is_settled: bool = false
## The answer saved them: the bullet has passed where they would have been. What they do while
## the rest of the bullets pass doesn't change that, unless one hits them.
var _saved_by: StringName = NOTHING


func _init(moment: DangerMoment, steer: Vector2, rules: TrackingRules) -> void:
	_moment = moment
	_first_steer = steer
	_rules = rules


func is_doomed() -> bool:
	return _is_doomed


## Every frame: a jump is judged at once.
func tick(course: PlayerCourse, player: Player, warp: float) -> void:
	_has_steered = _has_steered or not _rules.is_same_way(_first_steer, course.steer)
	if _has_answered and _saved_by != WALK and _moment.hit_jump_shadow():
		_saved_by = _answer
	if not course.has_jumped:
		return
	var before := WalkPath.new(player, course.old_velocity, _rules.longest, course.old_spot)
	var left: float = _moment.age - course.jump_time
	var was_doomed: bool = _moment.comes_near(before, 0.0, warp, course.jump_time)
	if not _is_settled:
		_has_answered = false  # they didn't keep to it
	# Who goes round in circles moves on, that is all. Any other rhythm may hide an answer.
	if was_doomed and not course.repeats_last and left >= _rules.react_after and left <= _rules.react_until:
		_has_answered = true
		_answer = DRIFT if course.is_in_rhythm else WALK
		_is_settled = false
		_moment.start_jump_shadow(before, course.jump_time)
	look(course, player, warp, left)


## Is their way safe now? `since`: if so, the age of the moment at which it became safe.
func look(course: PlayerCourse, player: Player, warp: float, since: float) -> void:
	var was_doomed: bool = _is_doomed
	_is_doomed = _moment.comes_near(WalkPath.new(player, course.velocity, _rules.look_ahead), 0.0, warp)
	if _is_doomed:
		_has_answered = false
		_is_settled = false
		return
	if was_doomed:
		_safe_since = since
	if _has_answered and not _is_settled:
		_is_settled = not _moment.comes_near(_standing(player), _rules.walk_margin, warp)


## What moving was, once all bullets are past or gone. Nothing if it didn't save them.
func outcome() -> StringName:
	if not _has_steered or not (_saved_by or _moment.hit_shadow()):
		return NOTHING
	if _saved_by:
		return _saved_by
	return _answer if _has_answered else _drift()


## The same while the bullets still fly: only if the player is well clear of all of them,
## going on as well as stopping. Who only backs off is still in the line of fire.
func outcome_if_clear(course: PlayerCourse, player: Player, warp: float) -> StringName:
	if (_moment.comes_near(WalkPath.new(player, course.velocity, _rules.look_ahead), _rules.clear_room, warp)
			or _moment.comes_near(_standing(player), _rules.clear_room, warp)):
		return NOTHING
	if _saved_by:
		return _saved_by
	if _has_answered and _moment.dooms_jump_shadow(warp):
		return _answer
	return _drift() if _has_steered and _moment.dooms_shadow(warp) else NOTHING


func _drift() -> StringName:
	return TOO_EARLY if _safe_since <= _rules.drift_until else DRIFT


func _standing(player: Player) -> WalkPath:
	return WalkPath.new(player, Vector2.ZERO, _rules.look_ahead)
