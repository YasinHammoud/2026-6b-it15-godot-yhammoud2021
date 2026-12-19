class_name WatchUnlock
extends Resource
## How one watch is unlocked: its recipe. One .tres per watch in data/unlocks/,
## listed in data/unlocks/unlock_list.tres. The stronger the watch, the more
## pieces it needs (see docs/GDD.md):
## - Tier 1: a challenge OR a codex folio. Unlocks as soon as it is met.
## - Tier 2: folio + challenge + banked cogs, crafted at the workshop bench.
## - Tier 3: boss part + folio + hard challenge + cogs, crafted at the bench.
## A new challenge = a new Condition here plus the event that reports it to Unlocks.

enum Condition {
	START,            ## Owned from the first launch (no recipe).
	BOSS_NO_HIT,      ## Kill a boss without being hit after its room starts.
	FAST_ROOM_CLEAR,  ## Clear a combat room in `amount` seconds or less.
	ABILITY_USES,     ## Use the watch ability `amount` times in one run.
	NONE,             ## No challenge in the recipe.
	CLEAN_ROOMS,      ## Clear `amount` combat rooms in a row without a hit.
	ENDING,           ## See the ending to its last picture. A gift: never crafted.
}

## Saved in user://save.cfg; never rename it once players have it.
@export var id: StringName = &""
@export var watch: WatchData
@export_range(1, 3) var tier: int = 1
@export_group("Recipe")
@export var condition: Condition = Condition.START
## Seconds for FAST_ROOM_CLEAR, uses for ABILITY_USES, rooms for CLEAN_ROOMS.
@export var amount: float = 0.0
## Needs its codex folio (found in treasure chests and sealed cases).
@export var needs_folio: bool = false
## Boss part needed (dropped when its boss dies). Empty = none.
@export var part: PartData
## Banked cogs paid at the bench (tier 2 and 3).
@export var cog_cost: int = 0
## Shown while locked. Keep it cryptic and clockwork-flavoured.
@export_multiline var hint: String = ""


## Crafted at the workshop bench (tier 2 and 3) instead of unlocking by itself.
func is_crafted() -> bool:
	return tier >= 2 and condition != Condition.ENDING


func has_challenge() -> bool:
	return condition != Condition.START and condition != Condition.NONE


## True if `value` (seconds, uses, rooms...) meets this challenge.
func met_by(value: float) -> bool:
	match condition:
		Condition.FAST_ROOM_CLEAR:
			return value <= amount
		Condition.ABILITY_USES, Condition.CLEAN_ROOMS:
			return value >= amount
		Condition.BOSS_NO_HIT, Condition.ENDING:
			return true
	return false
