class_name WatchData
extends Resource
## One collectable watch. Its spring winds up as you deal damage; using the
## ability fully wound is free. Using it early "overwinds" it: you pay HP ticks
## for the part of the spring still missing (see WatchSlot).
## A new watch = a new .tres in data/watches/ plus a small ability scene.

@export var display_name: String = "Watch"
@export_multiline var description: String = ""
## One line shown in the codex (Collectibles) once this was found.
@export_multiline var lore: String = ""
## Damage you must deal to wind the spring fully.
@export var wind_needed: float = 20.0
## HP ticks to overwind from an empty spring (less the more it is wound).
@export var tick_cost: int = 1
@export var cooldown: float = 1.0
## Using it can save you from a bullet. Attack watches don't, so using one is no answer to
## danger (DangerWatcher), unless a worn fitting saves you (FittingData.protects_on_use).
@export var protects: bool = false
## Scene whose root extends WatchAbility; spawned at the player on use.
@export var ability_scene: PackedScene
## Small icon for the HUD (see assets/README.md).
@export var icon: Texture2D
@export_group("Wristwatch art")
## The HUD wristwatch shows these while this watch is equipped (assets/ui/wristwatch/<watch>/).
## One design per watch: the same tick sprites are reused for every HP value.
## Empty fields keep the default art placed in hud.tscn.
@export var face: Texture2D
@export var tick_lit: Texture2D
@export var tick_dim: Texture2D
@export var hand_hour: Texture2D
@export var hand_second: Texture2D
@export var hub: Texture2D
@export_group("Effect")
## What these mean depends on the ability; see each ability script.
@export var radius: float = 0.0
@export var duration: float = 0.0
@export var strength: float = 1.0
@export var charges: int = 0
## Bullets fired by the ability curve toward enemies, in degrees per second
## (0 = straight). Keep it low so it only nudges near misses.
@export var homing: float = 0.0
