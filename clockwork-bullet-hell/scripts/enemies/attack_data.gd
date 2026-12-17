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
## Aimed shots lead a moving player: 0 = aim at where they are, 1 = where they will be.
@export_range(0.0, 1.0) var lead_target: float = 0.0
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
@export_group("Cannons")
## CANNON_VOLLEY: one shot per cannon, outward from a ring that turns with the emitter.
@export var cannon_count: int = 8
## Distance from the centre to the cannon muzzles.
@export var cannon_radius: float = 30.0
## Bullets per cannon, each a bit faster, so every cannon fires a short line.
@export var volley_shots: int = 1
@export_group("Salvo")
## SALVO: single aimed shots in quick succession.
@export var salvo_shots: int = 5
@export var salvo_interval: float = 0.15
@export_group("Repeats and rows")
## Timed enemies that repeat their attack (Aerial Screw rings, Organ Gun rows, Pavise fans):
## how many times, and the pause between two (Scythed Chariot: time between blade shots).
@export var repeat_count: int = 1
@export var repeat_interval: float = 0.3
## Organ Gun: parallel bullets per row, their spacing in px, and how far the barrel bank
## turns between two rows.
@export var row_bullets: int = 5
@export var row_spacing: float = 10.0
@export var row_turn_degrees: float = 20.0
