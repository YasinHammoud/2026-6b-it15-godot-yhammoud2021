class_name FittingOffer
extends Node2D
## Treasure room "pick 1 of 2": the FittingPickup children placed under it each
## get a different random fitting from `pool` when the run starts (only ones the
## worn watch has a slot for). Taking one removes the others.

@export var pool: Array[FittingData] = []


func _ready() -> void:
	var picks := FittingSlots.usable(pool)
	picks.shuffle()
	var i := 0
	for pickup in _pickups():
		if i >= picks.size():
			pickup.queue_free()
			continue
		pickup.fitting = picks[i]
		i += 1
		pickup.taken.connect(_on_taken, CONNECT_ONE_SHOT)


func _on_taken(chosen: FittingPickup) -> void:
	for pickup in _pickups():
		if pickup != chosen:
			pickup.queue_free()


func _pickups() -> Array[FittingPickup]:
	var found: Array[FittingPickup] = []
	for child in get_children():
		if child is FittingPickup:
			found.append(child)
	return found
