class_name CloneStats
extends Resource
## Every number of the clone duel (prototype, test arena only). Harder: shorter
## `reaction`, higher `dash_skill`, shorter `dash_cooldown` and `burst_pause`.

@export_group("Movement")
@export var move_speed: float = 128.0
@export var acceleration: float = 800.0
## Share of its walking speed while it fires a burst.
@export var burst_walk: float = 0.5
@export var dash_speed: float = 330.0
@export var dash_time: float = 0.18
## Invulnerable seconds after the dash ends.
@export var dash_iframes_extra: float = 0.1
## Seconds after a dash before the next one: the window to hit it.
@export var dash_cooldown: float = 1.3
@export_group("Brain")
## Seconds before it notices a new bullet.
@export var reaction: float = 0.24
## Chance that it dashes out of a hit it can't walk away from.
@export_range(0.0, 1.0) var dash_skill: float = 0.75
## Distance it keeps: normally, while punishing a reload or dash, and when careful
## (its own reload, or the player's watch is wound).
@export var keep_distance: float = 150.0
@export var punish_distance: float = 90.0
@export var careful_distance: float = 200.0
## Seconds it pushes in after the player dashed.
@export var punish_time: float = 0.7
@export_group("Gun")
## Its shots fly this share of the player's bullet speed.
@export var shot_speed: float = 0.72
## Its fire interval, times the gun's own.
@export var interval_scale: float = 1.15
@export var burst_shots: Vector2i = Vector2i(4, 6)
@export var burst_pause: float = 0.4
@export var spread_degrees: float = 4.0
@export_group("Watch")
@export var watch_first: float = 5.0
## Seconds between two watch uses, with one watch and with two.
@export var watch_every: Vector2 = Vector2(8.0, 5.5)
## Seconds of warning: the watch shows over its head.
@export var watch_windup: float = 0.65
## Seconds it waits for a good moment before it uses the watch anyway.
@export var watch_patience: float = 3.0
@export var ring_shots: int = 14
@export var ring_speed: float = 135.0
@export var spring_shots: int = 24
@export var charged_shots: int = 8
@export var slow_time: float = 3.5
@export var slow_factor: float = 0.45
@export var drone_time: float = 6.0
@export var drone_interval: float = 0.6
@export var turn_limit: int = 12
@export_group("Afterimage")
@export var image_delay: float = 0.5
## Bullets in an afterimage's fan, in the first and second half.
@export var image_shots: Vector2i = Vector2i(3, 5)
@export var image_spread_degrees: float = 44.0
@export var image_speed: float = 140.0
