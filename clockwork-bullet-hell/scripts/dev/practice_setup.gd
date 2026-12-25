class_name PracticeSetup
extends RefCounted
## Dev only: what the test arena should spawn (picked in the main menu's DevPanel).
## GameState.practice holds it while a test fight runs; a run with one set
## never touches the save file (no unlocks, stats or banked cogs).

## Enemy scene -> how many (all in one wave, at random spots in the arena's SpawnAreas).
var enemies: Dictionary[PackedScene, int] = {}
## Boss scene -> how many (placed in a row at the arena's BossSpawn).
var bosses: Dictionary[PackedScene, int] = {}
## Another arena scene than the plain room (the final boss on its dial); empty = the plain room.
var arena: String = ""
## Worn watch; null = the one picked at the workshop rack.
var watch: WatchData
## Gun in hand; null = the one picked at the workshop gun rack.
var gun: GunData
## Fittings fitted at the start (a Gear Train one needs a Silver or Gold watch).
var fittings: Array[FittingData] = []
## The DevPanel's Fitting item, to show it again.
var fitting_choice: int = 0
var god_mode: bool = false
## Every enemy that can be is overwound.
var overwound: bool = false
## F4: the tower's notes are shown.
var shows_notes: bool = false


func is_empty() -> bool:
	return _total(enemies) + _total(bosses) == 0


## A one-wave RoomSpawns with exactly the picked enemies, or null if none.
func make_spawns() -> RoomSpawns:
	var total := _total(enemies)
	if total == 0:
		return null
	var spawns := RoomSpawns.new()
	spawns.min_enemies = total
	spawns.max_enemies = total
	spawns.waves = 1
	for scene in enemies:
		if enemies[scene] <= 0:
			continue
		var rule := SpawnRule.new()
		rule.enemy_scene = scene
		rule.max_per_wave = enemies[scene]
		spawns.rules.append(rule)
	return spawns


func _total(counts: Dictionary) -> int:
	var sum := 0
	for n: int in counts.values():
		sum += maxi(n, 0)
	return sum
