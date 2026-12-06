class_name EnemyData
extends Resource
## Tunable numbers for one enemy type. New enemies = new .tres in data/enemies/.

@export var display_name: String = "Cog Turret"
@export var max_hp: int = 15
@export_group("Movement")
@export var move_speed: float = 30.0
## The enemy drifts to stay roughly this far from the player.
@export var keep_distance: float = 130.0
@export_group("Attack")
@export var attack: AttackData
