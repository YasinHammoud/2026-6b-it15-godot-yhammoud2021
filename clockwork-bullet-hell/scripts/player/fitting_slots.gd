class_name FittingSlots
extends Node
## The worn watch's fittings this run (docs/GDD.md "Watch fittings"). How many of
## each slot a watch holds depends on its tier: data/fittings/slot_table.tres
## (Brass: Balance + Barrel; Silver: + Gear Train; Gold: + a 2nd Gear Train).
## A fitting is held once at most. The Player is new every run, so fittings start
## empty and are never saved.

const TABLE: FittingSlotTable = preload("res://data/fittings/slot_table.tres")

## A fitting was fitted (for the HUD).
signal fitted(fitting: FittingData)
## A fitting couldn't be fitted: its slot is closed on this watch.
signal refused(fitting: FittingData)
signal changed

@export var watch_slot: WatchSlot
@export var gun: Gun

## Slot -> fittings in that slot, oldest first.
var _fitted: Dictionary[int, Array] = {}


func is_open(slot: FittingData.Slot) -> bool:
	return capacity(slot) > 0


## How many fittings of `slot` the worn watch holds.
func capacity(slot: FittingData.Slot) -> int:
	return capacity_of(slot, watch_slot.watch if watch_slot else null)


static func capacity_of(slot: FittingData.Slot, watch: WatchData) -> int:
	return TABLE.capacity(Unlocks.tier_of(watch), slot)


## True if `watch` has the slot at all.
static func opens(slot: FittingData.Slot, watch: WatchData) -> bool:
	return capacity_of(slot, watch) > 0


## The fittings of `pool` the run's watch (the one picked at the rack) can use,
## so treasure rooms and the shop never offer a dead choice.
static func usable(pool: Array[FittingData]) -> Array[FittingData]:
	var watch: WatchData = Unlocks.selected_watch()
	return Array(pool.filter(func(f: FittingData) -> bool: return f != null and opens(f.slot, watch)), TYPE_OBJECT, &"Resource", FittingData)


## The first (oldest) fitting in `slot`, or null.
func get_fitting(slot: FittingData.Slot) -> FittingData:
	var list: Array = _fitted.get(slot, [])
	return list[0] if not list.is_empty() else null


## Every fitting in `slot`, oldest first.
func fittings_in(slot: FittingData.Slot) -> Array[FittingData]:
	return Array(_fitted.get(slot, []), TYPE_OBJECT, &"Resource", FittingData)


func has(fitting: FittingData) -> bool:
	return fitting != null and all().any(func(f: FittingData) -> bool: return f == fitting or (f.id != &"" and f.id == fitting.id))


func can_fit(fitting: FittingData) -> bool:
	return fitting != null and is_open(fitting.slot)


## Fits `fitting` and returns the one it replaced (drop it on the floor), or null.
## A full slot swaps out its oldest fitting. Call can_fit() first: a closed slot
## refuses and returns `fitting` itself; one already held also comes back unchanged.
func fit(fitting: FittingData) -> FittingData:
	if not can_fit(fitting):
		refused.emit(fitting)
		return fitting
	if has(fitting):
		return fitting
	var list: Array = _fitted.get(fitting.slot, [])
	var old: FittingData = null
	if list.size() >= capacity(fitting.slot):
		old = list.pop_front()
	list.append(fitting)
	_fitted[fitting.slot] = list
	_update_gun()
	fitted.emit(fitting)
	changed.emit()
	return old


## Every fitted fitting (to carry them to the next stage).
func all() -> Array[FittingData]:
	var out: Array[FittingData] = []
	for list: Array in _fitted.values():
		out.append_array(list)
	return out


## Fits `list` again without the "fitted" flash (a new stage's Player).
func restore(list: Array[FittingData]) -> void:
	for f in list:
		if can_fit(f) and not has(f) and fittings_in(f.slot).size() < capacity(f.slot):
			var held: Array = _fitted.get(f.slot, [])
			held.append(f)
			_fitted[f.slot] = held
	_update_gun()
	changed.emit()


func _update_gun() -> void:
	if gun == null:
		return
	gun.bounces = 0
	gun.split_every = 0
	gun.homing = 0.0
	gun.heavy_every = 0
	for f: FittingData in all():
		gun.bounces += f.bounces
		if f.split_every > 0:
			gun.split_every = f.split_every
			gun.split_count = f.split_count
		gun.homing = maxf(gun.homing, f.homing)
		if f.heavy_every > 0:
			gun.heavy_every = f.heavy_every
			gun.heavy_multiplier = f.heavy_multiplier


## Multiplier for the ability's duration, radius or count.
func strength() -> float:
	var s := 1.0
	for f: FittingData in all():
		s *= f.strength_multiplier
	return s


func wind_multiplier() -> float:
	var m := 1.0
	for f: FittingData in all():
		m *= f.wind_multiplier
	return m


## Wind for a bullet dashed through (Grace Note), 0..1.
func dodge_wind() -> float:
	var wind := 0.0
	for f: FittingData in all():
		wind += f.dodge_wind
	return wind


## Share of the wind kept after a use (Windlass Ratchet), 0..1.
func wind_kept() -> float:
	var kept := 0.0
	for f: FittingData in all():
		kept = maxf(kept, f.wind_kept)
	return kept


## Thirteenth Bell: a ring of gun shots round the player when the ability is used.
func ring_bell() -> void:
	for f: FittingData in all():
		if gun and f.bell_shots > 0:
			gun.fire_ring(f.bell_shots)


## The fitting that makes the ability fire again, or null.
func echo() -> FittingData:
	for f: FittingData in all():
		if f.echo_delay > 0.0:
			return f
	return null
