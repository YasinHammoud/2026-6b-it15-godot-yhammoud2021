class_name WindFittings
extends Node
## Barrel fittings that wind the watch from things other than damage:
## Remontoire (the gun stays quiet), Mantlet (enemy bullets hit walls close by),
## Brass Hoard's tuned pickup wind (cogs picked up) and Close Gear (kills up close).
## Every number is read live from the worn fittings, so a dropped one stops at once.
## The watch's own rules apply: nothing winds while it is lent.

## Enemy bullets on walls and enemy deaths reach this node through this group.
const GROUP: StringName = &"cover_watch"

@export var slot: WatchSlot
@export var player: Player
@export var gun: Gun

## Seconds since the last shot, counted only in a fight.
var _quiet: float = 0.0


func _ready() -> void:
	add_to_group(GROUP)
	gun.fired.connect(_on_fired)
	player.picked_cogs.connect(_on_picked_cogs)


## Remontoire: winds after `idle_delay` s without a shot; tuned, faster standing still.
func _process(delta: float) -> void:
	var own: FittingData = _owner(&"idle_wind")
	if own == null or not slot.in_fight():
		_quiet = 0.0
		return
	var rate: float = own.idle_wind
	_quiet += delta
	var wound: float = minf(delta, _quiet - own.idle_delay)  # only the time past the delay
	if wound <= 0.0:
		return
	if not player.is_walking():
		rate *= maxf(_best(&"idle_still_mult"), 1.0)
	slot.wind_share(rate * wound)


## Mantlet: an enemy bullet hit a wall or cover at `at`.
func enemy_bullet_hit_wall(at: Vector2) -> void:
	var own: FittingData = _owner(&"cover_wind")
	if own == null or not _close(at, own.cover_radius):
		return
	slot.wind_share(_best(&"cover_wind"))
	_load(_best(&"cover_ammo"))


## Close Gear: an enemy died at `at`.
func enemy_died(at: Vector2) -> void:
	var own: FittingData = _owner(&"close_kill_wind")
	if own == null or not _close(at, own.close_range):
		return
	slot.wind_share(_best(&"close_kill_wind"))
	_load(_best(&"close_kill_ammo"))


func _on_fired() -> void:
	_quiet = 0.0


## Tuned Brass Hoard: each cog picked up winds a little.
func _on_picked_cogs(amount: int) -> void:
	slot.wind_share(_best(&"cog_pickup_wind") * amount)


func _close(at: Vector2, radius: float) -> bool:
	return player.visible and player.global_position.distance_to(at) <= radius


func _load(bullets: float) -> void:
	if bullets > 0.0:
		gun.add_ammo(int(bullets))


func _best(effect: StringName) -> float:
	return slot.fittings.best(effect) if slot.fittings else 0.0


## The worn fitting that owns `effect`; its own delay or radius is used.
func _owner(effect: StringName) -> FittingData:
	return slot.fittings.owner_of(effect) if slot.fittings else null
