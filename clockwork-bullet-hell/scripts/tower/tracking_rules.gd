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
## A jump is the next step of a rhythm, and no answer, if it turns by the same angle as one of
## the last two, give or take this, after the same time, give or take this share.
@export var rhythm_degrees: float = 20.0
@export var rhythm_share: float = 0.3
## Starting and stopping are only a rhythm if they come at least this often, in seconds. Who
## stands longer and then steps aside means it.
@export var rhythm_stand: float = 0.5
## Three courses in a row, each kept for less than this many seconds: they jump so often that
## another jump is no answer. The time to react is about this long too.
@export var restless_time: float = 0.3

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

@export_group("Watch")
## A wound watch used within this many seconds is used at once ...
@export var once_time: float = 2.0
## ... and one still wound after this many is saved.
@export var saved_time: float = 8.0

@export_group("Place")
## One note per this many seconds, from looks this far apart.
@export var stretch_time: float = 4.0
@export var place_every: float = 0.1
## The share of its looks a place needs to be where they spent most of the stretch.
@export_range(0.5, 1.0) var clear_share: float = 0.6
## The share of the stretch that must say something about a question at all.
@export_range(0.0, 1.0) var least_seen: float = 0.5
## After the nearest enemy came, fell or charged, where they are counts again this much later;
## close and far only once that enemy had the time to get to where it wants to be.
@export var settle_time: float = 1.0
## Close and far are this much, px, nearer or farther than the enemy wants to be.
@export var distance_band: float = 40.0
## The same for enemies that stand still or go their own way, plain distance.
@export var still_close: float = 90.0
@export var still_far: float = 190.0
## So many imaginary players who don't care are in the same fight (CarelessPlayers). Half of them
## stroll and rest this many seconds wherever they arrive, the others take steps of this many px.
@export var careless_players: int = 24
@export var careless_rest: float = 1.0
@export var careless_step: float = 80.0
## Nobody chose the door they came in by: this near to it, px, where they are says nothing.
@export var door_reach: float = 50.0
## A distance that more than this share of them would have got was no choice.
@export_range(0.0, 1.0) var most_likely: float = 0.7
## Cover counts when a piece is this near, px, and hides them when it is `cover_near`.
@export var cover_reach: float = 160.0
@export var cover_near: float = 30.0
## Along a wall means this near to it, px.
@export var wall_near: float = 36.0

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


## What most of a stretch was like (answer -> looks), or empty: seen too rarely, or no clear winner.
func clear_winner(answers: Dictionary, looks: int) -> StringName:
	var seen: int = 0
	for answer: StringName in answers:
		seen += answers[answer]
	if seen == 0 or seen < looks * least_seen:
		return &""
	var best: StringName = most(answers)
	return best if answers[best] >= seen * clear_share else &""


func most(answers: Dictionary) -> StringName:
	var best: StringName = answers.keys()[0]
	for answer: StringName in answers:
		if answers[answer] > answers[best]:
			best = answer
	return best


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
