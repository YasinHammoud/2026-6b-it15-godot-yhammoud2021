class_name RoomSpawns
extends Resource
## How a room spawns its enemies: how many, in how many waves, and which
## types (with per-room weights and caps). One .tres per room in data/rooms/.

## Enemies per wave (rolled each wave, then capped by the rules' max_per_wave).
@export var min_enemies: int = 2
@export var max_enemies: int = 4
## Waves in a row; the next one starts when the last enemy of a wave dies.
@export_range(1, 5) var waves: int = 1
## Seconds between a wave dying and the next one appearing.
@export var wave_delay: float = 0.8
## Enemies never appear closer than this to the player's entry point.
@export var min_player_distance: float = 120.0
@export var rules: Array[SpawnRule] = []


## Picks the enemy scenes for one wave.
func roll_wave(rng: RandomNumberGenerator) -> Array[PackedScene]:
	var picked: Array[PackedScene] = []
	var counts: Dictionary = {}
	var target: int = rng.randi_range(min_enemies, max_enemies)
	for i in target:
		var rule := _pick_rule(rng, counts)
		if rule == null:
			break  # every type is at its cap
		counts[rule] = counts.get(rule, 0) + 1
		picked.append(rule.enemy_scene)
	return picked


func _pick_rule(rng: RandomNumberGenerator, counts: Dictionary) -> SpawnRule:
	var open: Array[SpawnRule] = []
	var total: float = 0.0
	for rule in rules:
		if rule.enemy_scene == null or rule.weight <= 0.0:
			continue
		if rule.max_per_wave > 0 and counts.get(rule, 0) >= rule.max_per_wave:
			continue
		open.append(rule)
		total += rule.weight
	var roll: float = rng.randf() * total
	for rule in open:
		roll -= rule.weight
		if roll <= 0.0:
			return rule
	return open.back() if not open.is_empty() else null
