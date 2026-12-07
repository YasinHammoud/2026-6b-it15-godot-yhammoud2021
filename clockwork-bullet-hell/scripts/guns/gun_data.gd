class_name GunData
extends Resource
## One gun type. New guns are new .tres files in data/guns/.

@export var display_name: String = "Brass Pistol"
@export var bullet_scene: PackedScene
@export var fire_interval: float = 0.18
@export var bullet_speed: float = 300.0
@export var damage: int = 1
@export var spread_degrees: float = 4.0
@export_group("Ammo")
## Shots before a reload (0 = never reloads).
@export var magazine_size: int = 7
## Seconds a reload takes. Reloads start with the reload key or when the magazine is empty.
@export var reload_time: float = 1.0
