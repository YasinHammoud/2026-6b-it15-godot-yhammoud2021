class_name EnemyData
extends Resource
## Tunable numbers for one enemy type. New enemies = new .tres in data/enemies/.

@export var display_name: String = "Cog Turret"
@export var max_hp: int = 15
@export_group("Movement")
@export var move_speed: float = 30.0
## The enemy drifts to stay roughly this far from the player.
@export var keep_distance: float = 130.0
@export_group("Bullets")
@export var bullet_scene: PackedScene
@export var bullet_speed: float = 90.0
@export var bullet_damage: int = 1
## Pause between patterns (ring -> spiral -> aimed fan -> ...).
@export var fire_interval: float = 1.6
@export var ring_count: int = 12
@export var spiral_shots: int = 18
@export var spiral_step_degrees: float = 23.0
@export var spiral_interval: float = 0.07
@export var fan_count: int = 5
@export var fan_spread_degrees: float = 40.0
