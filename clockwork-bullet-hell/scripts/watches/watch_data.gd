class_name WatchData
extends Resource
## One collectable watch. Its ability costs HP ticks.
## A new watch = a new .tres in data/watches/ plus a small ability scene.

@export var display_name: String = "Watch"
@export_multiline var description: String = ""
## HP ticks spent on each use.
@export var tick_cost: int = 1
@export var cooldown: float = 1.0
## Scene whose root extends WatchAbility; spawned at the player on use.
@export var ability_scene: PackedScene
@export_group("Effect")
@export var radius: float = 0.0
@export var duration: float = 0.0
