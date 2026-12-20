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
@export_group("Aim assist (controller)")
## Enemies within this many degrees of the stick's direction pull the aim a little.
@export var aim_assist_degrees: float = 12.0
## Share of the way to the enemy (0 = off, 1 = full) when you already aim almost at it.
@export_range(0.0, 1.0) var aim_assist_strength: float = 0.6
@export var aim_assist_range: float = 280.0
@export_group("Damage")
## Invulnerable seconds after being hit.
@export var hit_invuln_time: float = 0.9
