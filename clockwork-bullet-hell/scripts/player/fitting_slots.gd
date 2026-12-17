class_name FittingSlots
extends Node
## The worn watch's fittings this run, one per slot (docs/GDD.md "Watch fittings").
## Brass watches (tier 1, and the starting watch) open Balance and Barrel; Silver
## and Gold (tier 2-3) also open Gear Train. The Player is new every run, so
## fittings start empty and are never saved.

## A fitting was fitted (for the HUD).
signal fitted(fitting: FittingData)
## A fitting couldn't be fitted: its slot is closed on this watch.
signal refused(fitting: FittingData)
signal changed

@export var watch_slot: WatchSlot
@export var gun: Gun

var _fitted: Dictionary[int, FittingData] = {}


func is_open(slot: FittingData.Slot) -> bool:
	return opens(slot, watch_slot.watch if watch_slot else null)


## True if `watch` has the slot: Gear Train needs tier 2+ (Silver or Gold).
static func opens(slot: FittingData.Slot, watch: WatchData) -> bool:
	return slot != FittingData.Slot.GEAR_TRAIN or Unlocks.tier_of(watch) >= 2


## The fittings of `pool` the run's watch (the one picked at the rack) can use,
## so treasure rooms and the shop never offer a dead choice.
static func usable(pool: Array[FittingData]) -> Array[FittingData]:
	var watch: WatchData = Unlocks.selected_watch()
	return Array(pool.filter(func(f: FittingData) -> bool: return f != null and opens(f.slot, watch)), TYPE_OBJECT, &"Resource", FittingData)


func get_fitting(slot: FittingData.Slot) -> FittingData:
	return _fitted.get(slot)


func can_fit(fitting: FittingData) -> bool:
	return fitting != null and is_open(fitting.slot)


## Fits `fitting` and returns the one it replaced (drop it on the floor), or null.
## Call can_fit() first: a closed slot refuses and returns `fitting` itself.
func fit(fitting: FittingData) -> FittingData:
	if not can_fit(fitting):
		refused.emit(fitting)
		return fitting
	var old: FittingData = _fitted.get(fitting.slot)
	_fitted[fitting.slot] = fitting
	_update_gun()
	fitted.emit(fitting)
	changed.emit()
	return old


## Every fitted fitting (to carry them to the next stage).
func all() -> Array[FittingData]:
	return Array(_fitted.values(), TYPE_OBJECT, &"Resource", FittingData)


## Fits `list` again without the "fitted" flash (a new stage's Player).
func restore(list: Array[FittingData]) -> void:
	for f in list:
		if can_fit(f):
			_fitted[f.slot] = f
	_update_gun()
	changed.emit()


func _update_gun() -> void:
	if gun == null:
		return
	gun.bounces = _sum_bounces()
	gun.split_every = 0
	for f: FittingData in _fitted.values():
		if f.split_every > 0:
			gun.split_every = f.split_every
			gun.split_count = f.split_count


## Multiplier for the ability's duration, radius or count.
func strength() -> float:
	var s := 1.0
	for f: FittingData in _fitted.values():
		s *= f.strength_multiplier
	return s


func wind_multiplier() -> float:
	var m := 1.0
	for f: FittingData in _fitted.values():
		m *= f.wind_multiplier
	return m


## Share of the wind kept after a use (Windlass Ratchet), 0..1.
func wind_kept() -> float:
	var kept := 0.0
	for f: FittingData in _fitted.values():
		kept = maxf(kept, f.wind_kept)
	return kept


## The fitting that makes the ability fire again, or null.
func echo() -> FittingData:
	for f: FittingData in _fitted.values():
		if f.echo_delay > 0.0:
			return f
	return null


func _sum_bounces() -> int:
	var n := 0
	for f: FittingData in _fitted.values():
		n += f.bounces
	return n
