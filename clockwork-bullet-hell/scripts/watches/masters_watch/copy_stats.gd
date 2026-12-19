class_name CopyStats
extends Resource
## Every number of the Master's Watch copy except how long it runs (WatchData.duration).

@export_group("Movement")
@export var move_speed: float = 100.0
@export var acceleration: float = 600.0
@export var dash_speed: float = 270.0
@export var dash_time: float = 0.18
@export var dash_cooldown: float = 1.5
## Chance that it dashes out of a hit it can't walk away from.
@export_range(0.0, 1.0) var dash_skill: float = 0.65
## Seconds before it notices a new bullet.
@export var reaction: float = 0.2
@export_group("Gun")
## Distance it keeps with each gun; `default_distance` for a gun not listed.
@export var keep_distance: Dictionary[GunData, float] = {}
@export var default_distance: float = 130.0
## Share of the player's fire rate.
@export var fire_rate: float = 0.8
@export var spread_degrees: float = 4.0
## How well it leads a moving target, rolled for every shot (1 = perfectly).
@export var lead: Vector2 = Vector2(0.8, 1.1)
@export_group("Time")
@export var unfold_time: float = 0.28
## The watch flies from the wrist into its chest, and back at the end.
@export var hand_over_time: float = 0.26
## Seconds of its time that each hit costs.
@export var hit_cost: float = 0.5
## Without anyone to fight it gives the watch back after this long.
@export var idle_time: float = 2.0
