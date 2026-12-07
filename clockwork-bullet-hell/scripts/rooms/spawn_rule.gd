class_name SpawnRule
extends Resource
## One enemy type a room may spawn, with this room's modifiers for it.

@export var enemy_scene: PackedScene
## How likely this enemy is picked compared to the room's other rules.
@export var weight: float = 1.0
## Most of this enemy alive in one wave (0 = no limit).
@export var max_per_wave: int = 0
