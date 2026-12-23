class_name WatchSlot
extends Node
## The one watch worn this run (picked at the workshop rack, see Unlocks).
## Its spring winds up as the player's bullets deal damage. Using the ability
## fully wound is free and empties the spring; using it early overwinds it and
## costs HP ticks for the missing part: ceil(tick_cost * (1 - wind)).
## Fittings add to it: stored uses (Fusee), wind for reloading or dodging, and more.

signal used(watch: WatchData)
## Emitted when the overwind can't be paid for (never spends the last tick).
signal failed
## Emitted when the spring winds or empties (0..max_wind()).
signal wind_changed(wind: float)
## A use begins that will work: nothing is spent and nothing has happened yet.
signal about_to_use
## Strike Hammer struck again; `strikes` counts the echoes of this use.
signal echoed(strikes: int)

@export var health: Health
## Where the ability effect spawns, and who it acts on.
@export var user: Node2D
## Worn when no watch is picked (e.g. running main.tscn straight from the editor).
@export var fallback: WatchData
## The run's fittings.
@export var fittings: FittingSlots

var watch: WatchData
## How far the spring is wound: 1 = one free use, up to max_wind().
var wind: float = 0.0
var _cooldown: float = 0.0
## Share of its time left while someone else has the watch (Master's Watch); below 0 = worn.
var _lent: float = -1.0


func _ready() -> void:
	watch = Unlocks.selected_watch()
	if watch == null:
		watch = fallback
	GameState.damage_dealt.connect(_on_damage_dealt)
	if user is Player:
		(user as Player).dodged_bullet.connect(_on_dodged_bullet)
		(user as Player).hit.connect(_wind_for.bind(&"hit_wind"))
		(user as Player).dashed.connect(_on_dashed)
		(user as Player).get_node(^"Gun").connect(&"reloaded", _on_reloaded)
	if fittings:
		fittings.changed.connect(_on_fittings_changed)


func _process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	_wind_by_walking(delta)


## HP ticks the ability costs right now (0 when fully wound).
func cost() -> int:
	if watch == null or is_lent():
		return 0
	return ceili(watch.tick_cost * (1.0 - minf(wind, 1.0)) - 0.001)


## 1 for the spring itself, 1 more for each use a Fusee stores.
func max_wind() -> float:
	return 1.0 + (fittings.best(&"stored_uses") if fittings else 0.0)


## What the gauge shows: the spring, or the time left of a lent watch.
func gauge() -> float:
	return _lent if is_lent() else minf(wind, 1.0)


## How full the stored use being wound is, 0..1; 1 once every stored use is full (Fusee).
func stored() -> float:
	if wind >= max_wind():
		return 1.0
	return clampf(wind - 1.0 - stored_count(), 0.0, 1.0)


## Full uses stored on top of the spring (Fusee).
func stored_count() -> int:
	return clampi(floori(wind - 1.0 + 0.0001), 0, int(max_wind()) - 1)


## Tuned Fusee: a full stored use takes a hit. False if there is none.
func spend_stored() -> bool:
	if fittings == null or fittings.best(&"stored_blocks") <= 0.0 or wind < 2.0:
		return false
	wind -= 1.0
	wind_changed.emit(wind)
	return true


func is_lent() -> bool:
	return _lent >= 0.0


## The watch leaves the wrist: no ability and no winding until `take_back()`.
func lend() -> void:
	show_lent(1.0)


func show_lent(share: float) -> void:
	_lent = clampf(share, 0.0, 1.0)
	wind_changed.emit(wind)


func take_back() -> void:
	_lent = -1.0
	wind_changed.emit(wind)


## A use would work now: worn, not lent, off cooldown, and its ticks can be paid.
func can_use() -> bool:
	return (watch != null and watch.ability_scene != null and not is_lent() and _cooldown <= 0.0
		and (cost() == 0 or health.hp > cost()))


## Using it now saves you from bullets, through the watch or a worn fitting.
func protects() -> bool:
	var steers: bool = user is Player and (user as Player).steer != Vector2.ZERO
	return watch != null and (watch.protects or (fittings != null
		and fittings.all().any(func(f: FittingData) -> bool: return f.protects_on_use(steers))))


func use() -> void:
	if GameState.state != GameState.State.PLAYING:
		return
	if is_lent():
		failed.emit()
		return
	if watch == null or watch.ability_scene == null or _cooldown > 0.0:
		return
	if can_use():
		about_to_use.emit()
	var price := cost()
	if price > 0 and not health.spend(price):
		failed.emit()
		return
	_cooldown = watch.cooldown
	wind = maxf(wind - 1.0, 0.0)  # a stored use is left for next time
	wind_changed.emit(wind)
	_fire(1.0)
	if fittings:
		_use_fittings()
	AudioManager.play(&"watch_ability")
	Fx.shake(self, &"watch_ability")
	used.emit(watch)
	var echo: FittingData = fittings.echo() if fittings else null
	if echo:
		# Paused with the game; the echo is free and doesn't count as a use.
		get_tree().create_timer(echo.echo_delay, false).timeout.connect(_echo.bind(watch, echo))


func _use_fittings() -> void:
	fittings.ring_bell()
	var player := user as Player
	if player == null:
		return
	if fittings.best(&"leap") > 0.0:
		player.leap(fittings.best(&"leap"), fittings.best(&"leap_clear"))
	if fittings.best(&"use_reloads") > 0.0:
		player.gun.add_ammo()
	if fittings.best(&"use_safe") > 0.0:
		player.health.start_invulnerable(fittings.best(&"use_safe"))
	if fittings.best(&"use_boost") > 0.0:
		player.gun.boost(2.0, maxf(fittings.best(&"use_boost"), player.gun.boost_time_left()))
	UseFittings.apply(fittings, player)


func _fire(power: float) -> void:
	var effect: WatchAbility = watch.ability_scene.instantiate()
	effect.strength = power
	effect.global_position = user.global_position
	get_tree().current_scene.add_child(effect)
	effect.activate(watch, user)


## Strike Hammer: the ability again, weaker, unless the run ended, the watch changed,
## is lent or the hammer came off. Each echo may strike once more (`echo_chance`), up to
## `echo_max` echoes per use; every link checks all of that again.
func _echo(fired_watch: WatchData, hammer: FittingData, strikes: int = 1) -> void:
	if GameState.state != GameState.State.PLAYING or watch != fired_watch or is_lent():
		return
	if not is_instance_valid(user) or not user.visible or (fittings and not fittings.has(hammer)):
		return
	_fire(hammer.echo_strength)
	if hammer.echo_freeze > 0.0:
		TimeWarp.freeze_bullets(hammer.echo_freeze)
	AudioManager.play(&"watch_ability", -6.0)
	echoed.emit(strikes)
	if strikes < hammer.echo_max and randf() < hammer.echo_chance:
		get_tree().create_timer(hammer.echo_delay, false).timeout.connect(_echo.bind(fired_watch, hammer, strikes + 1))


func _on_damage_dealt(amount: int) -> void:
	if watch:
		_wind_by(amount / maxf(watch.wind_needed, 1.0))


func _on_dodged_bullet() -> void:
	if fittings == null:
		return
	_wind_by(fittings.best(&"dodge_wind"))
	if fittings.best(&"dodge_ammo") > 0.0:
		(user as Player).gun.add_ammo(int(fittings.best(&"dodge_ammo")))


func _on_reloaded(share: float) -> void:
	if fittings:
		_wind_by(fittings.best(&"reload_wind") * share)


## Paddle Wheel: your own steps wind the spring, but only in a fight.
func _wind_by_walking(delta: float) -> void:
	var share: float = fittings.best(&"walk_wind") if fittings else 0.0
	if share > 0.0 and user is Player and (user as Player).is_walking() and in_fight():
		_wind_by(minf(share * delta, 1.0 - wind))


func _on_dashed() -> void:
	if fittings and fittings.best(&"dash_wind") > 0.0 and in_fight():
		_wind_for(&"dash_wind")


## Enemies in the other rooms are paused.
func in_fight() -> bool:
	return get_tree().get_nodes_in_group(&"enemies").any(func(enemy: Node) -> bool: return enemy.can_process())


## The player walked into a room that is not cleared yet (Stage).
func enter_room() -> void:
	_wind_for(&"room_wind")


## Winds by the worn fittings' `effect`, a share of the spring. It fills the spring itself,
## never a stored use.
func _wind_for(effect: StringName) -> void:
	if fittings:
		_wind_by(minf(fittings.best(effect), 1.0 - wind))


## Runaway Gear: catching it gives back a `share` of the spring (never a stored use).
func refund(share: float) -> void:
	wind_share(share)


## Winds by a `share` of the spring (WindFittings); fills the spring itself, never a stored use.
func wind_share(share: float) -> void:
	_wind_by(minf(share, 1.0 - wind))


func _wind_by(amount: float) -> void:
	if watch == null or is_lent() or amount <= 0.0 or wind >= max_wind():
		return
	wind = minf(wind + amount * _hoard(), max_wind())
	wind_changed.emit(wind)


## Brass Hoard: every cog carried winds a little faster, up to the cap.
func _hoard() -> float:
	var hoard: FittingData = fittings.owner_of(&"cog_wind_bonus") if fittings else null
	if hoard == null:
		return 1.0
	return 1.0 + minf(GameState.cogs * hoard.cog_wind_bonus, hoard.cog_wind_cap)


## Without the Fusee the stored use is gone; the gauge also has to follow.
func _on_fittings_changed() -> void:
	wind = minf(wind, max_wind())
	wind_changed.emit(wind)
