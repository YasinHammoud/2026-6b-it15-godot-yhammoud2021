class_name EnemyData
extends Resource
## Tunable numbers for one enemy type. New enemies = new .tres in data/enemies/.

@export var display_name: String = "Cog Turret"
@export var max_hp: int = 15
## Points added to the score when it dies.
@export var score: int = 100
## Chance (0-1) to drop a pickup from the stage's drop table when it dies.
@export var drop_chance: float = 0.2
## Sprite spin in radians per second (0 = no spin).
@export var spin_speed: float = 1.2
@export_group("Movement")
@export var move_speed: float = 30.0
## The enemy drifts to stay roughly this far from the player.
@export var keep_distance: float = 130.0
@export_group("Attack")
@export var attack: AttackData
@export_group("Timed attack")
## Used by enemies with a telegraphed attack cycle (Cuckoo, Spring Mine, Ballista, Wind-up Soldier).
## Warning time before the attack (pop out, wind up, aim, wind the key).
@export var windup_time: float = 0.6
## Last part of the wind-up where the aim stops following the player (Ballista).
@export var lock_time: float = 0.0
## Time after the attack before the next cycle starts (e.g. Cuckoo stays out).
@export var recover_time: float = 0.4
## Time between attack cycles.
@export var cooldown: float = 2.0
## Player must be this close to start the wind-up (0 = any distance).
@export var trigger_range: float = 0.0
## Spring Mine: the explosion hurts the player within this radius (damage = attack.bullet_damage).
@export var blast_radius: float = 0.0
## Damage taken is multiplied by this during the wind-up.
@export var windup_damage_multiplier: float = 1.0
