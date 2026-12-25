class_name BossData
extends Resource
## A boss: HP and its phases. New bosses = new .tres in data/bosses/ + a scene.

@export var display_name: String = "Boss"
## One line shown in the codex (Collectibles) once this was found.
@export_multiline var lore: String = ""
## Codex picture: its main sprite (the first frame if it is a sheet of `portrait_frames` columns x rows).
@export var portrait: Texture2D
@export var portrait_frames: Vector2i = Vector2i.ONE
## Its track in assets/audio/music/ (its "_hot" layer joins in the last phase). Empty = it brings its own.
@export var music: StringName = &""
@export var max_hp: int = 200
## Damage per second it takes whole; above that only a part counts (BossGovernor, 0 = no limit).
@export var damage_limit: float = 0.0
## Points added to the score when it dies.
@export var score: int = 100
## Seconds of invulnerability (and a flash) when a new phase starts.
@export var phase_change_pause: float = 0.8
## Boss part kept forever when it dies (used in tier 3 watch recipes). Empty = none.
@export var part: PartData
## A MiniBoss: the codex says so.
@export var mini_boss: bool = false
## Ordered from first to last; each starts at its start_fraction.
@export var phases: Array[BossPhase] = []
