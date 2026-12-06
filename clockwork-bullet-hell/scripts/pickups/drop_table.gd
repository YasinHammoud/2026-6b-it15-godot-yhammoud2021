class_name DropTable
extends Resource
## Which pickup scenes enemies can drop, and how likely each one is.

@export var scenes: Array[PackedScene] = []
## One weight per scene (same order). Missing weights count as 1.
@export var weights: Array[float] = []


func pick(rng: RandomNumberGenerator) -> PackedScene:
	if scenes.is_empty():
		return null
	var total: float = 0.0
	for i in scenes.size():
		total += _weight(i)
	var roll: float = rng.randf() * total
	for i in scenes.size():
		roll -= _weight(i)
		if roll <= 0.0:
			return scenes[i]
	return scenes[scenes.size() - 1]


func _weight(i: int) -> float:
	return weights[i] if i < weights.size() else 1.0