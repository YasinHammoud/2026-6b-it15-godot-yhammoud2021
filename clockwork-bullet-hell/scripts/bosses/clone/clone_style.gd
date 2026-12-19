class_name CloneStyle
extends Resource
## How the clone fights with one gun (CloneStats.styles). The defaults suit the Brass Wheellock.

@export_group("Distance")
## Distance it keeps: normally, while punishing a reload or dash, and when careful
## (its own reload, or the player's watch is wound).
@export var keep_distance: float = 150.0
@export var punish_distance: float = 90.0
@export var careful_distance: float = 200.0
@export_group("Shooting")
@export var burst_shots: Vector2i = Vector2i(4, 6)
@export var burst_pause: float = 0.4
## Share of its walking speed while it fires a burst.
@export var burst_walk: float = 0.6
## Chance that a burst aims where the player is going; the rest aims straight at them
## or at the side they like to dash to.
@export_range(0.0, 1.0) var lead_chance: float = 0.5
