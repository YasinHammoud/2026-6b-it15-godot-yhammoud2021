class_name SpawnRule
extends Resource
## One enemy type a room may spawn, with this room's modifiers for it.

@export var enemy_scene: PackedScene
## How likely this enemy is picked compared to the room's other rules.
@export var weight: float = 1.0
## Most of this enemy alive in one wave (0 = no limit). Counts enemies, not picks.
@export var max_per_wave: int = 0
@export_group("Group")
## Enemies that arrive together when this rule is picked once (the Rocket Hare comes in twos).
@export_range(1, 4) var group_size: int = 1
## Places of the wave one pick uses up: a pair of small enemies can count as one.
@export_range(1, 4) var places: int = 1
## Enemies that are never in the same wave as this one.
@export var not_with: Array[PackedScene] = []


## True while one more pick stays within `max_per_wave` with `count` of them already there.
func has_room(count: int) -> bool:
	return max_per_wave <= 0 or count + group_size <= max_per_wave


## True when this and `other` may be in one wave (it is enough if one of them says no).
func goes_with(other: SpawnRule) -> bool:
	return not not_with.has(other.enemy_scene) and not other.not_with.has(enemy_scene)
