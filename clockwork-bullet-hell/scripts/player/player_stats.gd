class_name PlayerStats
extends Resource
## Tunable player numbers. Edit data/player/player_stats.tres, not code.

@export var max_hp: int = 12
@export var move_speed: float = 120.0
@export_group("Dash")
@export var dash_speed: float = 330.0
@export var dash_time: float = 0.18
@export var dash_cooldown: float = 0.45
## Extra invulnerable seconds after the dash ends (i-frames = dash_time + this).
@export var dash_iframes_extra: float = 0.14
@export_group("Damage")
## Invulnerable seconds after being hit.
@export var hit_invuln_time: float = 0.9
