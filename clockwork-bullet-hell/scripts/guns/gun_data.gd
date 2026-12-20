class_name GunData
extends Resource
## One gun type. New guns are new .tres files in data/guns/.

@export var display_name: String = "Brass Pistol"
@export var bullet_scene: PackedScene
@export var fire_interval: float = 0.18
@export var bullet_speed: float = 300.0
@export var damage: int = 1
@export var spread_degrees: float = 4.0
## Shots fly on through enemies (walls still stop them).
@export var pierce: bool = false
## Controller aim assist with this gun: scales its cone, pull and reach (PlayerStats).
@export var aim_help: float = 1.0
## Held-gun art (24x16, pointing right, like brass_wheellock.png). Empty = keep the scene's.
@export var sprite: Texture2D
## Boss part that unlocks this gun (Unlocks); empty = always owned.
@export var unlock_part: PartData
@export_group("Encore")
## Shots stop after about this many px and hang in the air (0 = they just fly). Needs a
## PlayerNote bullet. Starting a reload sends them all at the cursor at `encore_speed`.
@export var hang_distance: float = 0.0
@export var encore_speed: float = 400.0
@export_group("Ammo")
## Shots before a reload (0 = never reloads).
@export var magazine_size: int = 7
## Seconds a reload takes. Reloads start with the reload key or when the magazine is empty.
@export var reload_time: float = 1.0
