class_name EnemyData
extends Resource
## Tunable numbers for one enemy type. New enemies = new .tres in data/enemies/.

@export var display_name: String = "Cog Turret"
@export var max_hp: int = 15
## Points added to the score when it dies.
@export var score: int = 100
## Chance (0-1) to drop a pickup from the stage's drop table when it dies.
@export var drop_chance: float = 0.2
## How likely this enemy is picked when it shares an EnemySlot with others.
@export var spawn_weight: float = 1.0
## Sprite spin in radians per second (0 = no spin).
@export var spin_speed: float = 1.2
@export_group("Movement")
@export var move_speed: float = 30.0
## The enemy drifts to stay roughly this far from the player.
@export var keep_distance: float = 130.0
@export_group("Attack")
@export var attack: AttackData
