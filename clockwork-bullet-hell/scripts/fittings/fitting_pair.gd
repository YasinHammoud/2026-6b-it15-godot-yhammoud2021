class_name FittingPair
extends Resource
## Two fittings that unlock a bonus neither has alone while both are worn
## (FittingSlots.pair). One .tres per pair in data/fittings/pairs/, listed in
## data/fittings/pair_table.tres. A tuned fitting counts too: it has the same `id`.

## What the code asks for, e.g. FittingSlots.pair(&"coin_shots").
@export var id: StringName = &""
## The two fittings' `id`s.
@export var first: StringName = &""
@export var second: StringName = &""
@export_multiline var description: String = ""

@export_group("Shots")
## Damage of a bullet sent back (leap) or a cog shot (coins).
@export var shot_damage: int = 0
@export var shot_speed: float = 280.0
## How hard those shots curve to an enemy, degrees per second.
@export var shot_homing: float = 90.0
## Split shots: wall bounces, size per bounce, and extra damage per bounce as a share of
## the shot's first damage (at least 1).
@export var split_bounces: int = 0
@export var bounce_growth: float = 1.0
@export var bounce_damage: float = 0.0
## Rewind: the longest pause between two shots, in seconds, that keeps the streak.
@export var longest_pause: float = 0.0

@export_group("Blast")
## Bomb kills: the small bomb. The clock: its blast at the end.
@export var blast_damage: int = 0
@export var blast_radius: float = 0.0
@export var blast_fuse: float = 0.5
## The clock: bullets this close are swallowed; each adds this much damage, up to the cap.
@export var swallow_radius: float = 0.0
@export var damage_each: float = 0.0
@export var blast_cap: int = 0

@export_group("Ring")
## Shots added to the next ring per second of walking in a fight, up to `most_extra`.
@export var shots_per_second: float = 0.0
@export var most_extra: int = 0


## True if this pair is made of `a` and `b`, in any order.
func joins(a: StringName, b: StringName) -> bool:
	return (a == first and b == second) or (a == second and b == first)