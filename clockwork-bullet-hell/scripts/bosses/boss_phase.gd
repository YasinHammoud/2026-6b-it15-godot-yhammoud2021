class_name BossPhase
extends Resource
## One phase of a boss fight. A phase starts when the boss's HP fraction
## drops to `start_fraction` or below (first phase: 1.0).

@export_range(0.0, 1.0) var start_fraction: float = 1.0
## Side-to-side sway speed.
@export var move_speed: float = 40.0
## How fast the boss sprite spins (radians per second), for show.
@export var spin_speed: float = 0.6
@export var attack: AttackData
@export_group("Ram")
## Seconds between rams (0 = this boss never rams). Used by the Da Vinci Tank.
@export var ram_interval: float = 0.0
## Warning time before a ram: the boss stops and shows where it will go.
@export var ram_telegraph: float = 0.9
@export var ram_speed: float = 260.0
@export var ram_time: float = 1.0
## Damage when the boss runs into the player while ramming.
@export var contact_damage: int = 1
