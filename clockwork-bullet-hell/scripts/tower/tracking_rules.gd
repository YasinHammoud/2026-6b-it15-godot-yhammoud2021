class_name TrackingRules
extends Resource
## What the tower notices while you fight (data/tower/tracking_rules.tres, HabitTracker).

@export_group("Danger")
## A bullet that will hit within this many seconds is a danger.
@export var look_ahead: float = 0.6
## Seconds a bullet must have been on the screen before you can answer it.
@export var seen_time: float = 0.2
@export var check_every: float = 0.05
## Bullets that become a danger this soon after the first belong to the same moment.
@export var join_time: float = 0.25
## Seconds between the end of a moment and the next one.
@export var rest_time: float = 0.3
## A moment never lasts longer (bullets that hang in the air).
@export var longest: float = 1.5

@export_group("Meaning it")
## A jump of the course is an answer to the danger from this many seconds after it began ...
@export var react_after: float = 0.1
## ... until this many.
@export var react_until: float = 0.45
## Safe this soon, just by moving on: there was no choice yet, and no note.
@export var drift_until: float = 0.3
## A jump is the next step of a rhythm, and no answer, if it turns by the same angle as the
## last one, give or take this, after the same time, give or take this share.
@export var rhythm_degrees: float = 20.0
@export var rhythm_share: float = 0.3

@export_group("Walking")
## Directions tried to find out whether walking could save you.
@export var walk_directions: int = 16
## Room, px, a walk needs beside every bullet to count as a way out: nobody aims a gap to the pixel.
@export var walk_margin: float = 2.0
## Seconds within which a jump of the course happens. Shorter than this is changing keys.
@export var steady_time: float = 0.05
## Steering that changes this much within `steady_time`, in degrees and share of full speed, is
## a jump. Less is a steady turn: a circle of 1 s turns 18 degrees.
@export var jump_degrees: float = 30.0
@export var jump_pace: float = 0.3
## Pushing the stick less than this is standing.
@export var stand_share: float = 0.2
## Steering changes smaller than this, in degrees and share of full speed, are the same way.
@export var same_degrees: float = 12.0
@export var same_pace: float = 0.15
## A new course turns at least this much, starts or stops, or changes pace by this share.
@export var turn_degrees: float = 35.0
@export var turn_pace: float = 0.5
## Room, px, beside every bullet from which on the danger is answered: a dash or a watch use
## after that is about something else.
@export var clear_room: float = 15.0

@export_group("Dashing")
## A dash goes against a bullet when it is this close to the opposite direction.
@export var against_degrees: float = 60.0

@export_group("Situation")
## This many ticks or fewer are low health.
@export var low_health: int = 3
## Up to this many enemies are a few.
@export var few_enemies: int = 3
## A fight has just started for this many seconds.
@export var start_seconds: float = 5.0
## This many bullets within `bullet_radius` px are many.
@export var many_bullets: int = 12
@export var bullet_radius: float = 120.0


## True when steering `to` instead of `from` is a new course.
func is_turn(from: Vector2, to: Vector2) -> bool:
	return _differs(from, to, turn_degrees, turn_pace)


## True when steering changed from `from` to `to` within `steady_time` by more than a turning stick does.
func is_jump(from: Vector2, to: Vector2) -> bool:
	return _differs(from, to, jump_degrees, jump_pace)


## True when `to` is still the same way as `from`, apart from a trembling thumb.
func is_same_way(from: Vector2, to: Vector2) -> bool:
	return not _differs(from, to, same_degrees, same_pace)


func _differs(from: Vector2, to: Vector2, degrees: float, pace: float) -> bool:
	if from == Vector2.ZERO or to == Vector2.ZERO:
		return from != to
	return absf(from.angle_to(to)) >= deg_to_rad(degrees) or absf(from.length() - to.length()) >= pace
