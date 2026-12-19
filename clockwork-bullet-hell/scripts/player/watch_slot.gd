class_name WatchSlot
extends Node
## The one watch worn this run (picked at the workshop rack, see Unlocks).
## Its spring winds up as the player's bullets deal damage. Using the ability
## fully wound is free and empties the spring; using it early overwinds it and
## costs HP ticks for the missing part: ceil(tick_cost * (1 - wind)).

signal used(watch: WatchData)
## Emitted when the overwind can't be paid for (never spends the last tick).
signal failed
## Emitted when the spring winds or empties (0..1).
signal wind_changed(wind: float)

@export var health: Health
## Where the ability effect spawns, and who it acts on.
@export var user: Node2D
## Worn when no watch is picked (e.g. running main.tscn straight from the editor).
@export var fallback: WatchData
## The run's fittings (ability strength, Strike Hammer echo, wind speed).
@export var fittings: FittingSlots

var watch: WatchData
## How far the spring is wound, 0..1.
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


func _process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)


## HP ticks the ability costs right now (0 when fully wound).
func cost() -> int:
	if watch == null or is_lent():
		return 0
	return ceili(watch.tick_cost * (1.0 - wind) - 0.001)


## What the gauge shows: the spring, or the time left of a lent watch.
func gauge() -> float:
	return _lent if is_lent() else wind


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


func use() -> void:
	if GameState.state != GameState.State.PLAYING:
		return
	if is_lent():
		failed.emit()
		return
	if watch == null or watch.ability_scene == null or _cooldown > 0.0:
		return
	var price := cost()
	if price > 0 and not health.spend(price):
		failed.emit()
		return
	_cooldown = watch.cooldown
	# Windlass Ratchet keeps a share of the wind it had (none from an empty spring).
	wind *= fittings.wind_kept() if fittings else 0.0
	wind_changed.emit(wind)
	var power: float = fittings.strength() if fittings else 1.0
	_fire(power)
	if fittings:
		fittings.ring_bell()
	AudioManager.play(&"watch_ability")
	Fx.shake(self, &"watch_ability")
	used.emit(watch)
	var echo: FittingData = fittings.echo() if fittings else null
	if echo:
		# Paused with the game; the echo is free and doesn't count as a use.
		get_tree().create_timer(echo.echo_delay, false).timeout.connect(_echo.bind(watch, power * echo.echo_strength))


func _fire(power: float) -> void:
	var effect: WatchAbility = watch.ability_scene.instantiate()
	effect.strength = power
	effect.global_position = user.global_position
	get_tree().current_scene.add_child(effect)
	effect.activate(watch, user)


## Strike Hammer: the ability again, weaker, unless the run ended or the watch changed.
func _echo(fired_watch: WatchData, power: float) -> void:
	if GameState.state != GameState.State.PLAYING or watch != fired_watch:
		return
	if not is_instance_valid(user) or not user.visible:
		return
	_fire(power)
	AudioManager.play(&"watch_ability", -6.0)


func _on_damage_dealt(amount: int) -> void:
	if watch == null or is_lent() or wind >= 1.0:
		return
	var speed: float = fittings.wind_multiplier() if fittings else 1.0
	wind = minf(wind + amount * speed / maxf(watch.wind_needed, 1.0), 1.0)
	wind_changed.emit(wind)


func _on_dodged_bullet() -> void:
	var extra: float = fittings.dodge_wind() if fittings else 0.0
	if watch == null or is_lent() or wind >= 1.0 or extra <= 0.0:
		return
	wind = minf(wind + extra, 1.0)
	wind_changed.emit(wind)
