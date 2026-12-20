class_name CloneStats
extends Resource
## Every number of the clone duel (prototype, test arena only). Harder: shorter
## `reaction`, higher `dash_skill`, shorter `dash_cooldown`. Distances and bursts are per gun (`styles`).

@export_group("Movement")
@export var move_speed: float = 90.0
@export var acceleration: float = 550.0
@export var dash_speed: float = 270.0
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
## Seconds it pushes in after the player dashed.
@export var punish_time: float = 0.7
@export_group("Gun")
## Its way of fighting with each gun; a gun without one gets a plain CloneStyle.
@export var styles: Dictionary[GunData, CloneStyle] = {}
## Its shots fly this share of the player's bullet speed.
@export var shot_speed: float = 0.72
## Its fire interval, times the gun's own.
@export var interval_scale: float = 1.15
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
@export_group("Boss-part watches")
@export var orbit_time: float = 6.0
@export var planet_hits: int = 4
## Gauntlet Watch: how far it lunges at the player, and in how many seconds.
@export var lunge_reach: float = 110.0
@export var lunge_time: float = 0.2
@export var gear_time: float = 5.0
@export var gear_speed: float = 200.0
@export var wall_time: float = 5.0
@export var wall_hits: int = 30
@export var wave_speed: float = 220.0
## Floodgate: px the wave carries the player.
@export var wave_carry: float = 60.0
@export_group("Afterimage")
@export var image_delay: float = 0.5
## Bullets in an afterimage's fan, in the first and second half.
@export var image_shots: Vector2i = Vector2i(3, 5)
@export var image_spread_degrees: float = 44.0
@export var image_speed: float = 140.0
