class_name StageEnemies
extends Resource
## Which enemies a stage's rooms may spawn, set as `enemies` on the Stage
## (stage 2: `data/stages/stage_2_enemies.tres`). A room's SpawnRule for an enemy
## in neither list is skipped, so changing the stage's mix is one edit here.
## Guests (enemies from earlier stages) together get `guest_share` of the picks
## whenever the room also has native enemies to pick from.

## This stage's own enemies.
@export var natives: Array[PackedScene] = []
## Enemies from earlier stages that fit this one.
@export var guests: Array[PackedScene] = []
## Share of the picks that go to guests (0.25 = about 1 in 4).
@export_range(0.0, 1.0, 0.05) var guest_share: float = 0.25


func allows(scene: PackedScene) -> bool:
	return natives.has(scene) or guests.has(scene)


func is_guest(scene: PackedScene) -> bool:
	return guests.has(scene) and not natives.has(scene)


## The weights of `rules` (same order), with the guests scaled to `guest_share`.
func weights(rules: Array[SpawnRule]) -> Array[float]:
	var native_total := 0.0
	var guest_total := 0.0
	for rule in rules:
		if is_guest(rule.enemy_scene):
			guest_total += rule.weight
		else:
			native_total += rule.weight
	var scale := 1.0
	if native_total > 0.0 and guest_total > 0.0 and guest_share < 1.0:
		scale = native_total * guest_share / ((1.0 - guest_share) * guest_total)
	var out: Array[float] = []
	for rule in rules:
		out.append(rule.weight * scale if is_guest(rule.enemy_scene) else rule.weight)
	return out
