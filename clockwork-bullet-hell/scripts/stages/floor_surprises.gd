class_name FloorSurprises
extends RefCounted
## Decides, just before a fight room starts, whether the floor's miniboss takes it over or
## one of its enemies is overwound. Never both, and never in the first fight of a floor.
## Everything is rolled from the run's seed. The Stage owns one per floor.

var data: SurpriseData
var _rng := RandomNumberGenerator.new()
var _fights: int = 0
## A miniboss is still to come, and the fight it waits for.
var _mini_boss_left: bool
var _waits_for: int
## Rooms without a fitting enemy hand their chance on to the next one, so the share over
## all fights is right.
var _overwound_due: float = 0.0


func _init(surprises: SurpriseData, rng: RandomNumberGenerator) -> void:
	data = surprises
	_rng.seed = rng.randi()
	_mini_boss_left = data.mini_boss != null and _rng.randf() < data.mini_boss_chance
	_waits_for = _rng.randi_range(data.earliest_fight, data.latest_fight)
	_overwound_due = data.overwound_chance * data.overwound_head_start


## Call once per fight room, before it starts for the first time.
func prepare(room: Room) -> void:
	_fights += 1
	_overwound_due += data.overwound_chance
	if _fights == 1:
		return
	if _mini_boss_left and _fights >= _waits_for and room.mini_boss_spot() != null:
		_mini_boss_left = false
		room.take_over(data.mini_boss)
		return
	var fitting: Array[PackedScene] = []
	for scene in room.planned():
		if data.overwound.has(scene) and not fitting.has(scene):
			fitting.append(scene)
	if fitting.is_empty():
		return
	if _rng.randf() < _overwound_due:
		room.overwind(fitting[_rng.randi() % fitting.size()])
	_overwound_due = 0.0
