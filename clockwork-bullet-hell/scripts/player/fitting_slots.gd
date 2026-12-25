class_name FittingSlots
extends Node
## The worn watch's fittings this run (docs/GDD.md "Watch fittings"). How many of
## each slot a watch holds depends on its tier: data/fittings/slot_table.tres
## (Brass: Balance + Barrel; Silver: + Gear Train; Gold: + a 2nd Gear Train).
## A fitting is held once at most. The Player is new every run, so fittings start
## empty and are never saved.

const TABLE: FittingSlotTable = preload("res://data/fittings/slot_table.tres")
const PAIRS: FittingPairTable = preload("res://data/fittings/pair_table.tres")

## A fitting was fitted (for the HUD).
signal fitted(fitting: FittingData)
## A fitting couldn't be fitted: its slot is closed on this watch.
signal refused(fitting: FittingData)
signal changed
## The fitting just fitted completes a pair (for the HUD).
signal paired(pair: FittingPair)

@export var watch_slot: WatchSlot
@export var gun: Gun

## Slot -> fittings in that slot, oldest first.
var _fitted: Dictionary[int, Array] = {}
## The pairs the worn fittings complete.
var pairs: Array[FittingPair] = []
## Thirteenth Bell + Paddle Wheel: shots walked up for the next ring (WindFittings).
var ring_extra: float = 0.0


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


## The usable fittings of `pool` you don't wear.
func unworn(pool: Array[FittingData]) -> Array[FittingData]:
	return usable(pool).filter(func(f: FittingData) -> bool: return not has(f))


## The fitting `thing` lies there as or sells, or null (anything else, sold).
static func offered_by(thing: Node) -> FittingData:
	if thing is FittingPickup:
		return (thing as FittingPickup).fitting
	if thing is ShopPedestal:
		return (thing as ShopPedestal).fitting_for_sale()
	return null


## Those that don't lie or stand for sale on this floor either: you could fit that one and
## then find a worn fitting in the other offer.
func fresh(pool: Array[FittingData]) -> Array[FittingData]:
	var seen: Array[StringName] = []
	for thing in get_tree().get_nodes_in_group(Interactor.GROUP):
		var shown: FittingData = offered_by(thing)
		if shown:
			seen.append(shown.id)
	return unworn(pool).filter(func(f: FittingData) -> bool: return f.id not in seen)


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
	var before: Array[FittingPair] = pairs
	var list: Array = _fitted.get(fitting.slot, [])
	var old: FittingData = null
	if list.size() >= capacity(fitting.slot):
		old = list.pop_front()
	list.append(fitting)
	_fitted[fitting.slot] = list
	_update_gun()
	fitted.emit(fitting)
	changed.emit()
	for made in pairs:
		if made not in before:
			paired.emit(made)
	return old


## The worn pair called `pair_id`, or null.
func pair(pair_id: StringName) -> FittingPair:
	for worn in pairs:
		if worn.id == pair_id:
			return worn
	return null


## The pair `fitting` would complete if it were fitted now, or null.
func would_pair(fitting: FittingData) -> FittingPair:
	if not can_fit(fitting) or has(fitting):
		return null
	var held: Array[FittingData] = fittings_in(fitting.slot)
	var out: FittingData = held[0] if held.size() >= capacity(fitting.slot) else null
	for f in all():
		if f == out:
			continue  # it would be swapped out
		for made in PAIRS.pairs:
			if made.joins(f.id, fitting.id):
				return made
	return null


## "Crown Wheel + Cannon Differential", in the player's language.
func pair_name(made: FittingPair) -> String:
	var names: Dictionary[StringName, String] = {}
	for f in all():
		names[f.id] = tr(f.display_name)
	return "%s + %s" % [names.get(made.first, ""), names.get(made.second, "")]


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


## The worn fittings that can still be tuned.
func tunable() -> Array[FittingData]:
	return Array(all().filter(func(f: FittingData) -> bool: return f.tuned != null), TYPE_OBJECT, &"Resource", FittingData)


## Swaps a worn fitting for its tuned version, in the same place.
func tune(fitting: FittingData) -> void:
	if fitting == null or fitting.tuned == null:
		return
	var list: Array = _fitted.get(fitting.slot, [])
	var at: int = list.find(fitting)
	if at < 0:
		return
	list[at] = fitting.tuned
	_update_gun()
	fitted.emit(fitting.tuned)
	changed.emit()


## The strongest `effect` (a FittingData number) among the worn fittings, 0 without one.
func best(effect: StringName) -> float:
	var most := 0.0
	for f: FittingData in all():
		most = maxf(most, float(f.get(effect)))
	return most


## The worn fitting with the highest `effect` (null when none has it), so its own
## secondary numbers (delays, radii, caps) are used instead of a max over all.
func owner_of(effect: StringName) -> FittingData:
	var top: FittingData = null
	for f: FittingData in all():
		if float(f.get(effect)) > 0.0 and (top == null or float(f.get(effect)) > float(top.get(effect))):
			top = f
	return top


func _update_gun() -> void:
	pairs = PAIRS.active(all())
	if gun == null:
		return
	gun.split_pair = pair(&"split_bounce")
	var streak: FittingPair = pair(&"instant_reload")
	gun.longest_pause = streak.longest_pause if streak else 0.0
	gun.split_every = 0
	gun.heavy_every = 0
	gun.bounces = int(best(&"bounces"))
	gun.homing = best(&"homing")
	gun.bounce_homing = best(&"bounce_homing")
	gun.burst_count = int(best(&"burst_count"))
	gun.turn_after = best(&"turn_after")
	gun.heavy_sweeps = best(&"heavy_sweeps")
	var entry: FittingData = owner_of(&"back_shots")
	gun.back_shots = entry != null
	gun.back_note_share = entry.back_note_share if entry else 1.0
	gun.last_multiplier = best(&"last_multiplier")
	gun.dash_multiplier = best(&"dash_multiplier")
	gun.dash_pierces = best(&"dash_pierces") > 0.0
	gun.kill_hops = int(best(&"kill_hops"))
	gun.shrapnel = owner_of(&"wall_shards")
	gun.orbit_laps = int(best(&"orbit_laps"))
	gun.chain_damage = int(best(&"chain_damage"))
	var chain: FittingData = owner_of(&"chain_damage")
	gun.chain_window = chain.chain_window if chain else 0.0
	gun.chain_blocks = best(&"chain_blocks") > 0.0
	for f: FittingData in all():
		if f.split_every > 0:
			gun.split_every = f.split_every
			gun.split_count = f.split_count
		if f.heavy_every > 0:
			gun.heavy_every = f.heavy_every
			gun.heavy_multiplier = f.heavy_multiplier


## Thirteenth Bell: a ring of gun shots round the player when the ability is used.
func ring_bell() -> void:
	var shots := int(best(&"bell_shots"))
	if pair(&"walking_ring"):
		shots += int(ring_extra)
	ring_extra = 0.0
	if gun and shots > 0:
		gun.fire_ring(shots, best(&"bell_return"))


## The fitting that makes the ability fire again, or null.
func echo() -> FittingData:
	for f: FittingData in all():
		if f.echo_delay > 0.0:
			return f
	return null
