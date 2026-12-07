extends Node
## Autoload "Unlocks": which watches are unlocked, lifetime stats, the watch
## picked for the next run, and this run's progress towards each challenge.
## Saved to user://save.cfg. Every watch has a WatchUnlock in LIST.
## The Stage and GameState report run events here (note_*); a met challenge
## unlocks its watch at once and emits `unlocked` (the HUD shows a toast).

signal unlocked(unlock: WatchUnlock)
## A SealedCase was picked up; it opens if the run is won.
signal case_found(unlock: WatchUnlock)

const SAVE_PATH: String = "user://save.cfg"
const LIST: UnlockList = preload("res://data/unlocks/unlock_list.tres")

var stats: Dictionary = {
	"runs": 0, "wins": 0, "best_score": 0, "bosses_beaten": 0,
	"abilities_used": 0, "fastest_room": 0.0,
}
var selected_id: StringName = &""
var _unlocked: Array[StringName] = []

# This run only.
var _boss_hits: int = 0
var _in_boss: bool = false
var _ability_uses: int = 0
var _cases: Array[WatchUnlock] = []


func _ready() -> void:
	_load()


func is_unlocked(unlock: WatchUnlock) -> bool:
	return unlock.condition == WatchUnlock.Condition.START or unlock.id in _unlocked


func unlocked_watches() -> Array[WatchData]:
	var found: Array[WatchData] = []
	for u: WatchUnlock in LIST.unlocks:
		if is_unlocked(u):
			found.append(u.watch)
	return found


## The watch picked on the watch-select screen (first unlocked one by default).
func selected_watch() -> WatchData:
	for u: WatchUnlock in LIST.unlocks:
		if u.id == selected_id and is_unlocked(u):
			return u.watch
	var all := unlocked_watches()
	return all[0] if not all.is_empty() else null


func select(unlock: WatchUnlock) -> void:
	selected_id = unlock.id
	save()


func unlock(u: WatchUnlock) -> void:
	if is_unlocked(u):
		return
	_unlocked.append(u.id)
	save()
	unlocked.emit(u)


# --- Run events ---

func begin_run() -> void:
	_boss_hits = 0
	_in_boss = false
	_ability_uses = 0
	_cases.clear()
	stats.runs += 1


func end_run(won: bool, score: int) -> void:
	stats.best_score = maxi(stats.best_score, score)
	if won:
		stats.wins += 1
		for u in _cases:
			unlock(u)
	_cases.clear()
	save()


func note_hit() -> void:
	if _in_boss:
		_boss_hits += 1


func note_ability() -> void:
	_ability_uses += 1
	stats.abilities_used += 1
	_check(WatchUnlock.Condition.ABILITY_USES, _ability_uses)


func note_room_cleared(seconds: float) -> void:
	if stats.fastest_room <= 0.0 or seconds < stats.fastest_room:
		stats.fastest_room = snappedf(seconds, 0.1)
	_check(WatchUnlock.Condition.FAST_ROOM_CLEAR, seconds)


func note_boss_started() -> void:
	_in_boss = true
	_boss_hits = 0


func note_boss_killed() -> void:
	stats.bosses_beaten += 1
	if _boss_hits == 0:
		_check(WatchUnlock.Condition.BOSS_NO_HIT, 0.0)


func note_case_found(u: WatchUnlock) -> void:
	if not is_unlocked(u) and u not in _cases:
		_cases.append(u)
		case_found.emit(u)


func _check(condition: WatchUnlock.Condition, value: float) -> void:
	for u: WatchUnlock in LIST.unlocks:
		if u.condition == condition and not is_unlocked(u) and u.met_by(value):
			unlock(u)


# --- Save file ---

func save() -> void:
	var cfg := ConfigFile.new()
	var ids: PackedStringArray = []
	for id in _unlocked:
		ids.append(String(id))
	cfg.set_value("unlocks", "watches", ids)
	cfg.set_value("unlocks", "selected", String(selected_id))
	for key: String in stats:
		cfg.set_value("stats", key, stats[key])
	cfg.save(SAVE_PATH)


func _load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	for id: String in cfg.get_value("unlocks", "watches", PackedStringArray()):
		_unlocked.append(StringName(id))
	selected_id = StringName(cfg.get_value("unlocks", "selected", ""))
	for key: String in stats:
		stats[key] = cfg.get_value("stats", key, stats[key])
