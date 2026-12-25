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
## First floor this fitting is dealt on (siege fittings: 2).
@export var min_stage: int = 1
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
## Chance each echo strikes once more, up to `echo_max` echoes per use.
@export var echo_chance: float = 0.0
@export var echo_max: int = 1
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
## Petard: using the watch drops a bomb (damage, fuse s, blast radius px).
@export var petard_damage: int = 0
@export var petard_fuse: float = 1.0
@export var petard_radius: float = 56.0
## Tuned: 1 = the blast also clears enemy bullets.
@export var petard_clears: int = 0
## Rewind Spring: > 0 = using the watch fills the magazine, which fires this many times as fast.
@export var rewind_rate: float = 0.0
## Tuned: 1 = those shots pierce.
@export var rewind_pierce: int = 0
## Ticking Lure: seconds enemies (not bosses) shoot at the dropped clock (0 = off).
@export var lure_time: float = 0.0
## Coin Escapement: enemy bullets this close turn into cogs, at most `coin_max` a use (0 = off).
@export var coin_radius: float = 0.0
@export var coin_max: int = 5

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
## Remontoire: wind per second once you went `idle_delay` s without shooting (0 = off).
@export var idle_wind: float = 0.0
@export var idle_delay: float = 2.0
## Tuned: idle winding times this while standing still.
@export var idle_still_mult: float = 1.0
## Mantlet: wind for each enemy bullet hitting a wall or cover this close to you (0 = off).
@export var cover_wind: float = 0.0
@export var cover_radius: float = 48.0
## Tuned: bullets loaded for each of them.
@export var cover_ammo: int = 0
## Brass Hoard: extra winding speed per cog carried, up to `cog_wind_cap` (0 = off).
@export var cog_wind_bonus: float = 0.0
@export var cog_wind_cap: float = 0.5
## Tuned: wind for each cog picked up.
@export var cog_pickup_wind: float = 0.0
## Close Gear: wind for a kill within `close_range` px (0 = off).
@export var close_kill_wind: float = 0.0
@export var close_range: float = 64.0
## Tuned: bullets loaded for each close kill.
@export var close_kill_ammo: int = 0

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
## Share of its damage an Encore note keeps when it was fired backwards: it still comes back.
@export var back_note_share: float = 1.0
## Lender: the last shot in the magazine pierces and deals this many times the damage (0 = off).
@export var last_multiplier: float = 0.0
## The first shot after a dash deals this many times the damage (0 = off).
@export var dash_multiplier: float = 0.0
## Tuned: 1 = that shot also pierces.
@export var dash_pierces: int = 0
## Fletched Rounds: times a killing shot flies on to the closest next enemy.
@export var kill_hops: int = 0
## Chain Drive: damage of the chain between two shots fired within `chain_window` s (0 = off).
@export var chain_damage: int = 0
@export var chain_window: float = 0.3
## Tuned: 1 = the chain also stops enemy bullets.
@export var chain_blocks: int = 0
## Shrapnel Wheel: shards a shot breaks into on a wall.
@export var wall_shards: int = 0
## 1 = an enemy hit breaks it into shards too.
@export var shard_on_hit: int = 0
## Chance a shard shatters again, for at most `shard_generations` generations of shards.
@export var shard_split_chance: float = 0.0
@export var shard_generations: int = 1
## Shards alive at once, at most (0 = no cap).
@export var shard_cap: int = 0
## Gun damage one enemy takes until the shards stuck in it hurt it, and how much (0 = off).
@export var shard_stuck_every: int = 0
@export var shard_stuck_damage: int = 0
## Orbit Cam: laps a missed shot circles you, blocking an enemy bullet.
@export var orbit_laps: int = 0


## With this on, using any watch saves you from bullets at once. A leap only does if you steer
## (`steers`). Bombs, lures and echoes come too late.
func protects_on_use(steers: bool = true) -> bool:
	return (leap > 0.0 and steers) or use_safe > 0.0 or coin_radius > 0.0


## What it does, in the player's language. A tuned one has a second line.
func effect_text() -> String:
	var text: String = TranslationServer.translate(description)
	if tuned_text != "":
		text += "\n" + TranslationServer.translate(tuned_text)
	return text
