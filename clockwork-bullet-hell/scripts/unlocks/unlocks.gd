extends Node
## Autoload "Unlocks": the watch collection that carries over between runs.
## Unlocked watches, done challenges (feats), codex folios, boss parts, banked
## cogs, the watch picked for the next run and lifetime stats, saved to
## user://save.cfg. Every watch has a WatchUnlock (its recipe) in LIST.
## The Tower Remembers has a second save (TowerSave); everything here works on the one in use.
## The Stage and GameState report run events here (note_*). Tier 1 watches
## unlock as soon as their recipe is met; tier 2 and 3 are crafted at the bench.

signal unlocked(unlock: WatchUnlock)
signal feat_done(unlock: WatchUnlock)
signal folio_found(unlock: WatchUnlock)
signal part_found(part: PartData)
signal page_found(page: StoryEntry)
## Every piece of a bench recipe is owned (only the cogs may still be missing).
signal ready_to_craft(unlock: WatchUnlock)
signal banked_changed(cogs: int)
## The other save file is in use now: everything here may have changed.
signal save_switched

const SAVE_PATH: String = "user://save.cfg"
const LIST: UnlockList = preload("res://data/unlocks/unlock_list.tres")
## Share of the run's cogs banked when the run is lost (a win banks them all).
const DEATH_BANK_SHARE: float = 0.5
## Every gun; one with an `unlock_part` is owned once that boss part is (Bowstring → crossbow, Peg Drum → Encore).
const GUNS: Array[GunData] = [
	preload("res://data/guns/brass_pistol.tres"), preload("res://data/guns/crossbow.tres"),
	preload("res://data/guns/encore.tres")]

## The save file in use: SAVE_PATH, or TowerSave.PATH in The Tower Remembers.
var save_path: String = SAVE_PATH
## That file is there but can't be read (locked, damaged): nothing is saved until it can.
var save_unreadable: bool = false
## Why start_tower_save() failed. ERR_FILE_CANT_READ: the new save took the old one's place, but
## can't be read yet. After any other error everything is as it was before.
var start_error: Error = OK
## A normal save was read or written since the game started, so a missing one is no new game.
var _had_normal_save: bool = false
var stats: Dictionary = {
	"runs": 0, "wins": 0, "best_score": 0, "bosses_beaten": 0,
	"abilities_used": 0, "fastest_room": 0.0,
}
var selected_id: StringName = &""
## The gun carried next run (picked at the workshop gun rack), by its .tres path.
var selected_gun_path: String = ""
## Cogs kept between runs (the workshop's parts drawer), spent at the bench.
var banked: int = 0
## Cogs banked at the end of the last run (for the run-end screen).
var last_banked: int = 0
## The last run beat the best score.
var new_best: bool = false
var _unlocked: Array[StringName] = []
var _feats: Array[StringName] = []
var _folios: Array[StringName] = []
var _parts: Array[StringName] = []
## Story parts already played (flashback, intro), so they only start by themselves once.
var _seen: Array[StringName] = []
## Enemies, bosses and fittings met so far (the codex in Collectibles).
var codex := CodexLog.new()

## Dev builds: everything is unlocked and nothing is saved (see dev_unlock_all).
var dev_unlocked: bool = false

# This run only.
var _boss_hits: int = 0
var _in_boss: bool = false
var _ability_uses: int = 0
var _hits_since_clear: int = 0
var _clean_streak: int = 0


func _ready() -> void:
	_load()
	if has_seen(&"ending"):  # seen before there was a watch for it
		note_ending()


func is_unlocked(u: WatchUnlock) -> bool:
	return u.condition == WatchUnlock.Condition.START or u.id in _unlocked


func has_feat(u: WatchUnlock) -> bool:
	return not u.has_challenge() or u.id in _feats


func has_folio(u: WatchUnlock) -> bool:
	return not u.needs_folio or u.id in _folios


func has_part(u: WatchUnlock) -> bool:
	return u.part == null or u.part.id in _parts


## Every piece except the cogs is owned.
func has_pieces(u: WatchUnlock) -> bool:
	return has_feat(u) and has_folio(u) and has_part(u)


func can_craft(u: WatchUnlock) -> bool:
	return u.is_crafted() and not is_unlocked(u) and has_pieces(u) and banked >= u.cog_cost


## Pays the bench recipe and unlocks the watch. Returns false if it can't.
func craft(u: WatchUnlock) -> bool:
	if not can_craft(u):
		return false
	banked -= u.cog_cost
	banked_changed.emit(banked)
	unlock(u)
	return true


func unlocked_watches() -> Array[WatchData]:
	var found: Array[WatchData] = []
	for u: WatchUnlock in LIST.unlocks:
		if is_unlocked(u):
			found.append(u.watch)
	return found


## The one watch worn this run (picked at the workshop rack; first unlocked by default).
func selected_watch() -> WatchData:
	for u: WatchUnlock in LIST.unlocks:
		if u.id == selected_id and is_unlocked(u):
			return u.watch
	var all := unlocked_watches()
	return all[0] if not all.is_empty() else null


## A watch's tier: 1 Brass (the starting watch too), 2 Silver, 3 Gold.
func tier_of(watch: WatchData) -> int:
	for u: WatchUnlock in LIST.unlocks:
		if u.watch == watch:
			return u.tier
	return 1


func owns_part(part: PartData) -> bool:
	return part.id in _parts


func owns_gun(gun: GunData) -> bool:
	return gun.unlock_part == null or gun.unlock_part.id in _parts


func owned_guns() -> Array[GunData]:
	return Array(GUNS.filter(owns_gun), TYPE_OBJECT, &"Resource", GunData)


## The gun picked at the rack if it is owned, else `fallback` (the scene's gun).
func selected_gun(fallback: GunData) -> GunData:
	for gun: GunData in GUNS:
		if gun.resource_path == selected_gun_path and owns_gun(gun):
			return gun
	return fallback


func select_gun(gun: GunData) -> void:
	selected_gun_path = gun.resource_path
	save()


func select(u: WatchUnlock) -> void:
	selected_id = u.id
	save()


func unlock(u: WatchUnlock) -> void:
	if is_unlocked(u):
		return
	_unlocked.append(u.id)
	save()
	unlocked.emit(u)


## A locked watch whose folio can be found now (its boss part, if any, is owned). Null if none.
func wanted_folio(rng: RandomNumberGenerator) -> WatchUnlock:
	var wanted: Array[WatchUnlock] = []
	for u: WatchUnlock in LIST.unlocks:
		if u.needs_folio and not is_unlocked(u) and not has_folio(u) and has_part(u):
			wanted.append(u)
	return wanted[rng.randi() % wanted.size()] if not wanted.is_empty() else null


func add_folio(u: WatchUnlock) -> void:
	if has_folio(u) or is_unlocked(u):
		return
	_folios.append(u.id)
	save()
	folio_found.emit(u)
	_progress(u)


func add_part(part: PartData) -> void:
	if part == null or part.id in _parts:
		return
	_parts.append(part.id)
	save()
	part_found.emit(part)
	for u: WatchUnlock in LIST.unlocks:
		if u.part == part:
			_progress(u)


# --- Story ---

func has_seen(story_part: StringName) -> bool:
	return story_part in _seen


func mark_seen(story_part: StringName) -> void:
	if not has_seen(story_part):
		_seen.append(story_part)
		save()


## The ending was seen to its last picture: the Master's Watch is yours.
func note_ending() -> void:
	mark_seen(&"ending")
	_check(WatchUnlock.Condition.ENDING, 0.0)


## A loose page of the master's notes, kept at once (saved with the story parts).
func add_page(page: StoryEntry) -> void:
	if page.is_known():
		return
	mark_seen(page.story_part)
	page_found.emit(page)


## First sight of an enemy or boss, or a fitting fitted: opens its codex page.
func note_seen(subject: Resource) -> void:
	if codex.note_seen(subject):
		save()


# --- Run events ---

func begin_run() -> void:
	_boss_hits = 0
	_in_boss = false
	_ability_uses = 0
	_hits_since_clear = 0
	_clean_streak = 0
	stats.runs += 1


func end_run(won: bool, score: int, cogs: int) -> void:
	new_best = score > stats.best_score
	stats.best_score = maxi(stats.best_score, score)
	if won:
		stats.wins += 1
	last_banked = cogs if won else floori(cogs * DEATH_BANK_SHARE)
	banked += last_banked
	banked_changed.emit(banked)
	save()


func note_hit() -> void:
	_hits_since_clear += 1
	if _in_boss:
		_boss_hits += 1


func note_ability() -> void:
	_ability_uses += 1
	stats.abilities_used += 1
	_check(WatchUnlock.Condition.ABILITY_USES, _ability_uses)


func note_room_cleared(seconds: float) -> void:
	if stats.fastest_room <= 0.0 or seconds < stats.fastest_room:
		stats.fastest_room = snappedf(seconds, 0.1)
	_clean_streak = _clean_streak + 1 if _hits_since_clear == 0 else 0
	_hits_since_clear = 0
	_check(WatchUnlock.Condition.FAST_ROOM_CLEAR, seconds)
	_check(WatchUnlock.Condition.CLEAN_ROOMS, _clean_streak)
	save()  # keeps the codex kill counts if the run is abandoned


func note_boss_started() -> void:
	_in_boss = true
	_boss_hits = 0


func note_boss_killed(boss: BossData) -> void:
	stats.bosses_beaten += 1
	_in_boss = false  # hits while exploring afterwards don't count for the boss
	if _boss_hits == 0:
		_check(WatchUnlock.Condition.BOSS_NO_HIT, 0.0)
	if boss:
		add_part(boss.part)


func _check(condition: WatchUnlock.Condition, value: float) -> void:
	for u: WatchUnlock in LIST.unlocks:
		if u.condition == condition and not is_unlocked(u) and not has_feat(u) and u.met_by(value):
			_feats.append(u.id)
			save()
			feat_done.emit(u)
			_progress(u)


## After a new piece: a tier 1 watch unlocks at once, a bench watch becomes craftable.
func _progress(u: WatchUnlock) -> void:
	if is_unlocked(u) or not has_pieces(u):
		return
	if u.is_crafted():
		ready_to_craft.emit(u)
	else:
		unlock(u)


# --- Save file ---

func is_tower_save() -> bool:
	return save_path == TowerSave.PATH


## Switching only reads: what wasn't saved yet is lost (GameState.go_to_menu() saves first).
## A save that couldn't be read is tried again, even if it is the one in use.
func use_normal_save() -> void:
	if save_path != SAVE_PATH or _should_retry():
		_switch_to(SAVE_PATH)


func use_tower_save() -> void:
	if not is_tower_save() or _should_retry():
		_switch_to(TowerSave.PATH)


## Copies the normal save into a new tower save (an older one is deleted, with its notes)
## and switches to it. Returns false if it can't (see start_error): a tower save is never in
## use unread.
func start_tower_save() -> bool:
	start_error = TowerSave.copy_from(SAVE_PATH)
	if start_error != OK:
		return false
	_switch_to(TowerSave.PATH)
	if save_unreadable:  # e.g. another program holds the new file
		use_normal_save()
		start_error = ERR_FILE_CANT_READ
	return start_error == OK


func _should_retry() -> bool:
	return save_unreadable and not dev_unlocked


func _switch_to(path: String) -> void:
	_forget()
	save_path = path
	_load()
	save_switched.emit()


## Dev builds only (DevPanel): everything is unlocked in memory, to read the codex or try
## things. The save file is left alone meanwhile; switching it off loads it again.
func dev_unlock_all(on: bool) -> void:
	if on == dev_unlocked or not OS.is_debug_build():
		return
	dev_unlocked = on
	if not on:
		_forget()
		_load()
		return
	for u: WatchUnlock in LIST.unlocks:
		for list: Array[StringName] in [_unlocked, _feats, _folios]:
			list.append(u.id)
	for part: Resource in _all_in("parts"):
		if part is PartData:
			_parts.append((part as PartData).id)
	for entry: Resource in _all_in("codex") + _all_in("codex/pages"):
		if entry is StoryEntry:
			_seen.append((entry as StoryEntry).story_part)
	for subject: Resource in _all_in("enemies") + _all_in("bosses") + _all_in("fittings") + _all_in("fittings/tuned"):
		codex.note_seen(subject)


func _all_in(folder: String) -> Array[Resource]:
	var found: Array[Resource] = []
	for file: String in ResourceLoader.list_directory("res://data/%s" % folder):
		if file.ends_with(".tres"):
			found.append(load("res://data/%s/%s" % [folder, file]))
	return found


## Back to an empty collection, before the save file is read again.
func _forget() -> void:
	for list: Array[StringName] in [_unlocked, _feats, _folios, _parts, _seen]:
		list.clear()
	codex = CodexLog.new()
	selected_id = &""
	selected_gun_path = ""
	banked = 0
	for key: String in stats:
		stats[key] = 0.0 if stats[key] is float else 0


## OK also when there is nothing to do because everything is unlocked for testing.
func save() -> Error:
	if dev_unlocked:
		return OK
	if save_unreadable:
		return ERR_FILE_CANT_READ
	var cfg := ConfigFile.new()
	cfg.set_value("unlocks", "watches", _ids(_unlocked))
	cfg.set_value("unlocks", "feats", _ids(_feats))
	cfg.set_value("unlocks", "folios", _ids(_folios))
	cfg.set_value("unlocks", "parts", _ids(_parts))
	cfg.set_value("unlocks", "selected", String(selected_id))
	cfg.set_value("unlocks", "gun", selected_gun_path)
	cfg.set_value("unlocks", "banked_cogs", banked)
	cfg.set_value("unlocks", "story_seen", _ids(_seen))
	codex.save_to(cfg)
	for key: String in stats:
		cfg.set_value("stats", key, stats[key])
	var error := SaveFile.write(save_path, cfg)
	if error != OK:
		push_warning("%s can't be written (%s): the old one stays" % [save_path, error_string(error)])
	elif save_path == SAVE_PATH:
		_had_normal_save = true
	return error


## Only a normal save that was never there is a new game. Any other file that can't be read
## is left alone: an empty collection must never be written over it.
func _load() -> Error:
	var cfg := ConfigFile.new()
	var error := SaveFile.read(save_path, cfg)
	var new_game: bool = error == ERR_FILE_NOT_FOUND and save_path == SAVE_PATH and not _had_normal_save
	save_unreadable = error != OK and not new_game
	if save_unreadable:
		push_warning("%s can't be read (%s): nothing is saved until it can" % [save_path, error_string(error)])
	if error != OK:
		return error
	if save_path == SAVE_PATH:
		_had_normal_save = true
	_read_ids(cfg, "watches", _unlocked)
	_read_ids(cfg, "feats", _feats)
	_read_ids(cfg, "folios", _folios)
	_read_ids(cfg, "parts", _parts)
	_read_ids(cfg, "story_seen", _seen)
	selected_id = StringName(cfg.get_value("unlocks", "selected", ""))
	selected_gun_path = cfg.get_value("unlocks", "gun", "")
	banked = cfg.get_value("unlocks", "banked_cogs", 0)
	codex.load_from(cfg)
	for key: String in stats:
		stats[key] = cfg.get_value("stats", key, stats[key])
	return OK


func _ids(list: Array[StringName]) -> PackedStringArray:
	var out: PackedStringArray = []
	for id in list:
		out.append(String(id))
	return out


func _read_ids(cfg: ConfigFile, key: String, into: Array[StringName]) -> void:
	for id: String in cfg.get_value("unlocks", key, PackedStringArray()):
		into.append(StringName(id))
