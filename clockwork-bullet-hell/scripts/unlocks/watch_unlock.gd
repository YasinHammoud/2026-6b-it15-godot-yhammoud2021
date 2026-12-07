class_name WatchUnlock
extends Resource
## How one watch is unlocked. One .tres per watch in data/unlocks/, listed in
## data/unlocks/unlock_list.tres. A new challenge = a new Condition case here
## plus the event that reports it to the Unlocks autoload.

enum Condition {
	START,            ## Unlocked from the first launch.
	BOSS_NO_HIT,      ## Kill a boss without being hit after its room starts.
	FAST_ROOM_CLEAR,  ## Clear a combat room in `amount` seconds or less.
	ABILITY_USES,     ## Use watch abilities `amount` times in one run.
	SEALED_CASE,      ## Only from a SealedCase found in a run (then win the run).
}

## Saved in user://save.cfg; never rename it once players have it.
@export var id: StringName = &""
@export var watch: WatchData
@export var condition: Condition = Condition.START
## Seconds for FAST_ROOM_CLEAR, uses for ABILITY_USES. Ignored otherwise.
@export var amount: float = 0.0
## Shown under the silhouette while locked. Keep it cryptic and clockwork-flavoured.
@export_multiline var hint: String = ""


## True if `value` (seconds, uses, ...) meets this challenge.
func met_by(value: float) -> bool:
	match condition:
		Condition.FAST_ROOM_CLEAR:
			return value <= amount
		Condition.ABILITY_USES:
			return value >= amount
		Condition.BOSS_NO_HIT:
			return true
	return false
