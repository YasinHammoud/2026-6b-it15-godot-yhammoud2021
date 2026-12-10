class_name BossData
extends Resource
## A boss: HP and its phases. New bosses = new .tres in data/bosses/ + a scene.

@export var display_name: String = "Boss"
@export var max_hp: int = 200
## Points added to the score when it dies.
@export var score: int = 100
## Seconds of invulnerability (and a flash) when a new phase starts.
@export var phase_change_pause: float = 0.8
## Boss part kept forever when it dies (used in tier 3 watch recipes). Empty = none.
@export var part: PartData
## Ordered from first to last; each starts at its start_fraction.
@export var phases: Array[BossPhase] = []
