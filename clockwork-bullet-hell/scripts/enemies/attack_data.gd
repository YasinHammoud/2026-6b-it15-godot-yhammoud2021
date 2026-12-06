class_name AttackData
extends Resource
## A bullet attack: which patterns to cycle and their numbers.
## Used by enemies (EnemyData.attack) and boss phases (BossPhase.attack).

@export var bullet_scene: PackedScene
## Patterns fired in order, then repeated.
@export var patterns: Array[BulletEmitter.Pattern] = [
	BulletEmitter.Pattern.RING, BulletEmitter.Pattern.SPIRAL, BulletEmitter.Pattern.FAN]
## Pause between two patterns.
@export var fire_interval: float = 1.6
@export var bullet_speed: float = 90.0
@export var bullet_damage: int = 1
@export_group("Ring")
@export var ring_count: int = 12
@export_group("Spiral")
@export var spiral_shots: int = 18
@export var spiral_step_degrees: float = 23.0
@export var spiral_interval: float = 0.07
## Number of spiral arms, evenly spaced.
@export var spiral_arms: int = 2
## Extra cooldown after a spiral, added to fire_interval.
@export var spiral_cooldown: float = 0.0
@export_group("Fan")
@export var fan_count: int = 5
@export var fan_spread_degrees: float = 40.0
