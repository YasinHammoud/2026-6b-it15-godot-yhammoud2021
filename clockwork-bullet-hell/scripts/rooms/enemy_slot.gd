class_name EnemySlot
extends Node2D
## A spot in a room where one enemy may appear. Place one or more enemy scenes
## under it in the editor as alternatives. Each run the room either keeps one
## of them (weighted by EnemyData.spawn_weight) or empties the slot.


## Keeps one weighted-random child enemy and frees the rest. Returns it (or null).
func keep_one(rng: RandomNumberGenerator) -> Node:
	var options: Array[Node] = []
	var total: float = 0.0
	for child in get_children():
		if child.has_signal("died"):
			options.append(child)
			total += _weight(child)
	if options.is_empty():
		return null
	var roll: float = rng.randf() * total
	var picked: Node = options[-1]
	for option in options:
		roll -= _weight(option)
		if roll <= 0.0:
			picked = option
			break
	for option in options:
		if option != picked:
			option.free()
	return picked


## Removes every enemy in this slot for this run.
func empty() -> void:
	for child in get_children():
		child.free()


func _weight(enemy: Node) -> float:
	var data = enemy.get("data")
	return maxf(data.spawn_weight, 0.0) if data is EnemyData else 1.0
