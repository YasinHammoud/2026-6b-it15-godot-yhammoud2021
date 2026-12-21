class_name FittingOffer
extends Node2D
## Treasure room "pick 1 of 2": the FittingPickup children placed under it each
## get a different random fitting from `pool` when the run starts (only ones the
## worn watch has a slot for). Taking one removes the others.
## A boss room's `Props/BossReward` is one with `hidden_until_open`: shown in the
## editor, hidden in game until the Stage calls `open()` after the boss dies.
## The time lender's offer (`loan`) and the bell's prize deal when they are opened, so they
## leave out what you wear (`skip_worn`).

## One of them was fitted.
signal chosen

@export var pool: Array[FittingData] = []
## Hidden (and its pickups can't be taken) until `open()` is called.
@export var hidden_until_open: bool = false
## Never offers a fitting you wear when it opens. Needs `hidden_until_open`.
@export var skip_worn: bool = false
## A boss's reward: nothing below GradeTable.boss_min_grade is dealt (else D).
@export var boss_reward: bool = false
## A boss's own fitting: `GradeTable.boss_chance` of the time it is one of the two.
## It is not in `pool`.
@export var boss_fitting: FittingData
## False for the time lender: his six are dealt at random, not by grade.
@export var graded: bool = true


func _ready() -> void:
	if hidden_until_open:
		hide()
	if not skip_worn:
		_deal(FittingSlots.usable(pool))


func _deal(picks: Array[FittingData]) -> void:
	if graded:
		var table: GradeTable = GradeTable.shared()
		var rng := RandomNumberGenerator.new()
		rng.seed = randi()  # offers are not part of run_seed replays
		var first: FittingData = null
		if boss_fitting != null and not FittingSlots.usable([boss_fitting]).is_empty() and rng.randf() < table.boss_chance:
			first = boss_fitting
		picks = table.deal(picks, _pickups().size(), clampi(GameState.stage_number, 1, 3), table.boss_min_grade if boss_reward else FittingData.Grade.D, rng, first)
	else:
		picks.shuffle()
	var i := 0
	for pickup in _pickups():
		if i >= picks.size():
			pickup.queue_free()
			continue
		pickup.fitting = picks[i]
		i += 1
		pickup.taken.connect(_on_taken, CONNECT_ONE_SHOT)


func open() -> void:
	if visible:
		return
	if skip_worn:
		var worn: FittingSlots = (get_tree().get_first_node_in_group(&"player") as Player).fittings
		_deal(FittingSlots.usable(pool.filter(func(f: FittingData) -> bool: return not worn.has(f))))
	show()
	Fx.spawn(self, Fx.PICKUP_FLASH, global_position)


## The time lender's price, named in every prompt.
func set_loan(ticks: int) -> void:
	for pickup in _pickups():
		pickup.loan = ticks


func _on_taken(taken: FittingPickup) -> void:
	taken.loan = 0  # what it swapped out is yours
	for pickup in _pickups():
		if pickup != taken:
			pickup.queue_free()
	chosen.emit()


func _pickups() -> Array[FittingPickup]:
	var found: Array[FittingPickup] = []
	for child in get_children():
		if child is FittingPickup:
			found.append(child)
	return found
