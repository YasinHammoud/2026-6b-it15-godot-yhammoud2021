class_name WatchSlot
extends Node
## Holds the player's watches and pays HP ticks to trigger the active one.
## Only unlocked watches are kept (see the Unlocks autoload); the run starts
## with the one picked on the watch-select screen. For testing, keys 1-3
## switch between the unlocked watches.

signal used(watch: WatchData)
## Emitted when the ability can't be paid for (never spends the last tick).
signal failed
## Emitted when a different watch becomes active.
signal watch_changed(watch: WatchData)

@export var watches: Array[WatchData] = []
@export var health: Health
## Where the ability effect spawns, and who it acts on.
@export var user: Node2D

var watch: WatchData
var _cooldown: float = 0.0


func _ready() -> void:
	var allowed := Unlocks.unlocked_watches()
	var kept: Array[WatchData] = []
	for w in watches:
		if w in allowed:
			kept.append(w)
	if not kept.is_empty():
		watches = kept
	var picked := Unlocks.selected_watch()
	watch = picked if picked in watches else (watches[0] if not watches.is_empty() else null)


func _process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)


func select(index: int) -> void:
	if index < 0 or index >= watches.size() or watches[index] == watch:
		return
	watch = watches[index]
	watch_changed.emit(watch)


func use() -> void:
	if watch == null or watch.ability_scene == null or _cooldown > 0.0:
		return
	if not health.spend(watch.tick_cost):
		failed.emit()
		return
	_cooldown = watch.cooldown
	var effect: WatchAbility = watch.ability_scene.instantiate()
	effect.global_position = user.global_position
	get_tree().current_scene.add_child(effect)
	effect.activate(watch, user)
	AudioManager.play(&"watch_ability")
	Fx.shake(self, &"watch_ability")
	used.emit(watch)
