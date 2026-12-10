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

var watch: WatchData
## How far the spring is wound, 0..1.
var wind: float = 0.0
var _cooldown: float = 0.0


func _ready() -> void:
	watch = Unlocks.selected_watch()
	if watch == null:
		watch = fallback
	GameState.damage_dealt.connect(_on_damage_dealt)


func _process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)


## HP ticks the ability costs right now (0 when fully wound).
func cost() -> int:
	if watch == null:
		return 0
	return ceili(watch.tick_cost * (1.0 - wind) - 0.001)


func use() -> void:
	if GameState.state != GameState.State.PLAYING:
		return
	if watch == null or watch.ability_scene == null or _cooldown > 0.0:
		return
	var price := cost()
	if price > 0 and not health.spend(price):
		failed.emit()
		return
	_cooldown = watch.cooldown
	wind = 0.0
	wind_changed.emit(wind)
	var effect: WatchAbility = watch.ability_scene.instantiate()
	effect.global_position = user.global_position
	get_tree().current_scene.add_child(effect)
	effect.activate(watch, user)
	AudioManager.play(&"watch_ability")
	Fx.shake(self, &"watch_ability")
	used.emit(watch)


func _on_damage_dealt(amount: int) -> void:
	if watch == null or wind >= 1.0:
		return
	wind = minf(wind + amount / maxf(watch.wind_needed, 1.0), 1.0)
	wind_changed.emit(wind)
