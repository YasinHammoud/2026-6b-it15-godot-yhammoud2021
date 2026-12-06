class_name RngUtil
extends RefCounted
## Small helpers so all run randomness goes through one seedable RNG.


## Shuffles `items` in place (Fisher-Yates) using `rng`.
static func shuffle(items: Array, rng: RandomNumberGenerator) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var swap: Variant = items[i]
		items[i] = items[j]
		items[j] = swap
