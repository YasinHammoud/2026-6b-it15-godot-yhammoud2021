class_name OverwindData
extends Resource
## What overwinding does to an enemy (data/stages/overwound.tres): the shared part, then one
## changed rule per enemy. An enemy that can be overwound has a `SpringSpot` marker.

const PATH := "res://data/stages/overwound.tres"

static var _shared: OverwindData

@export var health_times: int = 2
@export var cogs_times: int = 3
@export var size: float = 1.25
## The broken spring, put on the enemy's `SpringSpot`.
@export var spring: PackedScene
@export_group("Cog Turret")
## It glows this long before it fires, and a ring's gaps are filled this much later.
@export var ring_warning: float = 0.4
@export var ring_echo: float = 0.4
@export_group("Cuckoo")
## The second bird sits there this long before it fires.
@export var second_bird_time: float = 0.5
@export_group("Pavise Automaton")
## It throws its shield at this share of its health, after a warning.
@export var throw_at: float = 0.5
@export var throw_warning: float = 0.6
@export var throw_speed: float = 170.0
@export var thrown_shield: PackedScene
## Without its shield: walking speed and pause between volleys (times).
@export var bare_speed: float = 1.6
@export var bare_wait: float = 0.667
@export_group("Organ Gun")
## Pause before the rows sweep back.
@export var sweep_back_pause: float = 0.5
@export_group("Candle Clock")
## How fast the candle burns (times), and when the second fan follows.
@export var burn_speed: float = 2.0
@export var second_fan_delay: float = 0.5
@export_group("Clock Scribe")
## The wall behind you: started this much later, this far away, and never closer than `wall_nearest`.
@export var second_wall_delay: float = 0.6
@export var wall_distance: float = 95.0
@export var wall_nearest: float = 70.0


static func shared() -> OverwindData:
	if _shared == null:
		_shared = load(PATH) as OverwindData
	return _shared
