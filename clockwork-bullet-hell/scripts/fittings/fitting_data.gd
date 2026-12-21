@tool
class_name FittingData
extends Resource
## A watch fitting: a small clock piece found during a run that changes the worn
## watch (docs/GDD.md "Watch fittings"). Lost when the run ends, never saved and
## never part of a recipe (boss parts are PartData). One .tres per fitting in
## data/fittings/. Their effects hang on using the watch, winding or shooting, so they work on every watch.

enum Slot {
	BALANCE,     ## Changes the ability.
	BARREL,      ## Changes the winding.
	GEAR_TRAIN,  ## Changes your shots. Only Silver and Gold watches open it.
}

enum Grade { D, C, B, A, S }

@export var id: StringName = &""
@export var display_name: String = "Fitting"
@export var slot: Slot = Slot.BALANCE
## Hidden strength (never shown to the player): sets floor odds, shop price and boss rewards
## (data/fittings/grade_table.tres).
@export var grade: Grade = Grade.C
## 16x16, assets/ui/fittings/.
@export var icon: Texture2D
@export_multiline var description: String = ""
## One line shown in the codex (Collectibles) once this was found.
@export_multiline var lore: String = ""
## Shown in the codex until it was found; empty = the usual line.
@export var hint: String = ""

@export_group("Tuning")
## The tuned version (data/fittings/tuned/, same `id`): this fitting's effect plus one more.
## The stopped clock in the treasure room swaps it in (FittingSlots.tune). Null on a tuned one.
@export var tuned: FittingData
@export var is_tuned: bool = false
## What tuning added. Only on the tuned version.
@export_multiline var tuned_text: String = ""

@export_group("Balance effects")
## Using the watch makes you leap this many px where you walk; your dash is ready again.
@export var leap: float = 0.0
## Tuned: enemy bullets this close to where you land are pushed away.
@export var leap_clear: float = 0.0
## > 0: the ability fires again this many seconds later (free, no wind used).
@export var echo_delay: float = 0.0
## Strength of that echo, as a share of the first use.
@export var echo_strength: float = 0.5
## Tuned: seconds enemy bullets stand still when the echo strikes.
@export var echo_freeze: float = 0.0
## Using the ability also fires this many gun shots in a ring round the player.
@export var bell_shots: int = 0
## Tuned: seconds until those shots fly back to the player (0 = they don't).
@export var bell_return: float = 0.0
## Lender: seconds nothing can hit you after using the watch.
@export var use_safe: float = 0.0
## Lender: seconds your shots deal double damage after using the watch.
@export var use_boost: float = 0.0

@export_group("Barrel effects")
## Uses the spring can store on top of the normal one.
@export var stored_uses: int = 0
## Tuned: 1 = a stored use takes a hit instead of you.
@export var stored_blocks: int = 0
## Wind (0..1 of the spring) for reloading an empty magazine, less for a half full one.
@export var reload_wind: float = 0.0
## Tuned: 1 = using the watch fills the magazine.
@export var use_reloads: int = 0
## Wind (0..1 of the spring) for every enemy bullet you dash through.
@export var dodge_wind: float = 0.0
## Tuned: bullets loaded for each of them.
@export var dodge_ammo: int = 0
## Lender: wind (0..1 of the spring) for getting hit.
@export var hit_wind: float = 0.0
## Lender: wind (0..1 of the spring) for entering a room that is not cleared yet.
@export var room_wind: float = 0.0

## Wind (0..1 of the spring) per second of walking in a fight.
@export var walk_wind: float = 0.0
## Tuned: wind for every dash in a fight.
@export var dash_wind: float = 0.0

@export_group("Gear Train effects")
## Wall bounces per gun shot.
@export var bounces: int = 0
## Tuned: after a bounce a shot curves to the nearest enemy, degrees per second.
@export var bounce_homing: float = 0.0
## Every this many gun shots, one splits into `split_count` bullets (0 = off).
@export var split_every: int = 0
@export var split_count: int = 3
## Tuned: split shots burst into this many where they hit.
@export var burst_count: int = 0
## Gun shots curve toward enemies ahead, degrees per second.
@export var homing: float = 0.0
## Tuned: seconds after which a shot that hit nothing turns to an enemy once (0 = never).
@export var turn_after: float = 0.0
## Every this many gun shots is a heavy bolt: pierces, `heavy_multiplier` damage (0 = off).
@export var heavy_every: int = 0
@export var heavy_multiplier: float = 3.0
## Tuned: the heavy bolt sweeps away enemy bullets this close to its path.
@export var heavy_sweeps: float = 0.0
## Lender: 1 = every shot also fires one the other way.
@export var back_shots: int = 0
## Lender: the last shot in the magazine pierces and deals this many times the damage (0 = off).
@export var last_multiplier: float = 0.0
## The first shot after a dash deals this many times the damage (0 = off).
@export var dash_multiplier: float = 0.0
## Tuned: 1 = that shot also pierces.
@export var dash_pierces: int = 0


## What it does, in the player's language. A tuned one has a second line.
func effect_text() -> String:
	var text: String = TranslationServer.translate(description)
	if tuned_text != "":
		text += "\n" + TranslationServer.translate(tuned_text)
	return text
