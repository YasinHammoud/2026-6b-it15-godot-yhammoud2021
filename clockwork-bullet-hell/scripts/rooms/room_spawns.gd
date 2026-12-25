class_name RoomSpawns
extends Resource
## How a room spawns its enemies: how many, in how many waves, and which
## types (with per-room weights and caps). One .tres per room in data/rooms/.

## Places per wave (rolled each wave, then capped by the rules' max_per_wave). A place is
## one enemy, unless the rule says otherwise (SpawnRule "Group").
@export var min_enemies: int = 2
@export var max_enemies: int = 4
## Waves in a row; the next one starts when the last enemy of a wave dies.
@export_range(1, 5) var waves: int = 1
## Seconds between a wave dying and the next one appearing.
@export var wave_delay: float = 0.8
## Enemies never appear closer than this to the player's entry point.
@export var min_player_distance: float = 120.0
@export var rules: Array[SpawnRule] = []


## Picks the rules for one wave; each of them brings `group_size` enemies. `pool` (the
## stage's StageEnemies, may be null) skips enemies the stage doesn't allow and sets the
## guest share. A pick that would leave places nobody can fill is never made.
func roll_wave(rng: RandomNumberGenerator, pool: StageEnemies = null) -> Array[SpawnRule]:
	var usable: Array[SpawnRule] = []
	for rule in rules:
		if rule.enemy_scene and rule.weight > 0.0 and (pool == null or pool.allows(rule.enemy_scene)):
			usable.append(rule)
	var picked: Array[SpawnRule] = []
	var counts: Dictionary[SpawnRule, int] = {}
	var left: int = rng.randi_range(min_enemies, max_enemies)
	while left > 0 and not _can_fill(left, counts, usable):
		left -= 1  # the caps allow no more
	while left > 0:
		var rule := _pick_rule(rng, left, counts, usable, pool)
		counts[rule] = counts.get(rule, 0) + rule.group_size
		left -= rule.places
		picked.append(rule)
	return picked


func _pick_rule(rng: RandomNumberGenerator, left: int, counts: Dictionary[SpawnRule, int],
		usable: Array[SpawnRule], pool: StageEnemies) -> SpawnRule:
	var open: Array[SpawnRule] = []
	for rule in usable:
		if rule.places > left or not rule.has_room(counts.get(rule, 0)) or not _fits(rule, counts):
			continue
		var after := counts.duplicate()
		after[rule] = after.get(rule, 0) + rule.group_size
		if _can_fill(left - rule.places, after, usable):
			open.append(rule)
	var weights: Array[float] = []
	if pool:
		weights = pool.weights(open)
	else:
		for rule in open:
			weights.append(rule.weight)
	var total: float = 0.0
	for w in weights:
		total += w
	var roll: float = rng.randf() * total
	for i in open.size():
		roll -= weights[i]
		if roll <= 0.0:
			return open[i]
	return open.back()


## False when an enemy already picked is never together with this one.
func _fits(rule: SpawnRule, counts: Dictionary[SpawnRule, int]) -> bool:
	for other in counts:
		if other != rule and counts[other] > 0 and not rule.goes_with(other):
			return false
	return true


## True when the rules from number `from` on can fill exactly `left` more places.
func _can_fill(left: int, counts: Dictionary[SpawnRule, int], usable: Array[SpawnRule], from: int = 0) -> bool:
	if left <= 0:
		return true
	if from >= usable.size():
		return false
	var rule := usable[from]
	var most: int = left / rule.places if _fits(rule, counts) else 0
	if rule.max_per_wave > 0:
		most = mini(most, (rule.max_per_wave - counts.get(rule, 0)) / rule.group_size)
	for n in range(maxi(most, 0), -1, -1):
		var after := counts.duplicate()
		if n > 0:
			after[rule] = after.get(rule, 0) + n * rule.group_size
		if _can_fill(left - n * rule.places, after, usable, from + 1):
			return true
	return false
