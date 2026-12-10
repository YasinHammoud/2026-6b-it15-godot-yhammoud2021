class_name PickupData
extends Resource
## What a pickup does. New pickup = a new .tres in data/pickups/ plus a scene
## inherited from scenes/pickups/pickup.tscn with its own PNG.

enum Kind { HEAL, DAMAGE_BOOST, SHIELD, COGS }

@export var display_name: String = "Pickup"
@export var kind: Kind = Kind.HEAL
## HEAL: ticks restored. SHIELD: hits blocked. COGS: cogs added.
@export var amount: int = 1
## DAMAGE_BOOST: bullet damage multiplier.
@export var multiplier: float = 2.0
## DAMAGE_BOOST: seconds it lasts.
@export var duration: float = 8.0