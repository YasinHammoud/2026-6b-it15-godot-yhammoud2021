class_name FittingData
extends Resource
## A watch fitting: a small clock piece found during a run that changes the worn
## watch (docs/GDD.md "Watch fittings"). Lost when the run ends, never saved and
## never part of a recipe (boss parts are PartData). One .tres per fitting in
## data/fittings/. Fittings only change shared numbers, so they work on every watch.

enum Slot {
	BALANCE,     ## Changes the ability.
	BARREL,      ## Changes the winding.
	GEAR_TRAIN,  ## Changes your shots. Only Silver and Gold watches open it.
}

@export var id: StringName = &""
@export var display_name: String = "Fitting"
@export var slot: Slot = Slot.BALANCE
## 16x16, assets/ui/fittings/.
@export var icon: Texture2D
@export_multiline var description: String = ""
## One line shown in the codex (Collectibles) once this was found.
@export_multiline var lore: String = ""

@export_group("Effect")
## Ability strength multiplier (duration, radius or count, per watch).
@export var strength_multiplier: float = 1.0
## > 0: the ability fires again this many seconds later (free, no wind used).
@export var echo_delay: float = 0.0
## Strength of that echo, as a share of the first use.
@export var echo_strength: float = 0.5
## Spring winding speed multiplier.
@export var wind_multiplier: float = 1.0
## Share of the wind (0..1) that stays in the spring after using the ability.
@export_range(0.0, 1.0) var wind_kept: float = 0.0
## Wall bounces per gun shot.
@export var bounces: int = 0
## Every this many gun shots, one splits into `split_count` bullets (0 = off).
@export var split_every: int = 0
@export var split_count: int = 3
## Gun shots curve toward enemies ahead, degrees per second (Feather Vane; 0 = straight).
@export var homing: float = 0.0
## Every this many gun shots is a heavy bolt: pierces, `heavy_multiplier` damage (0 = off).
@export var heavy_every: int = 0
@export var heavy_multiplier: float = 3.0
## Using the ability also fires this many gun shots in a ring round the player (Thirteenth Bell).
@export var bell_shots: int = 0
## Wind (0..1 of the spring) for every enemy bullet you dash through (Grace Note).
@export var dodge_wind: float = 0.0
