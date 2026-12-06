class_name WatchSlot
extends Node
## Holds the equipped watch and pays HP ticks to trigger its ability.

signal used(watch: WatchData)
## Emitted when the ability can't be paid for (never spends the last tick).
signal failed

@export var watch: WatchData
@export var health: Health
## Where the ability effect spawns.
@export var user: Node2D

var _cooldown: float = 0.0


func _process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)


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
	effect.activate(watch)
	used.emit(watch)
