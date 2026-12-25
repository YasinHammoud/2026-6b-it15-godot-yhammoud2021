class_name FittingOffer
extends Node2D
## Treasure room "pick 1 of 2": the FittingPickup children placed under it each
## get a different random fitting from `pool`. They are dealt when you first come in, never
## one you wear, can't use or already saw on this floor (FittingSlots.fresh). Taking one
## removes the others.
## A boss room's `Props/BossReward`, the time lender's offer (`loan`) and the bell's prize
## have `hidden_until_open`: shown in the editor, hidden in game and dealt by `open()`.

## One of them was fitted.
signal chosen
## Dealt, but no fitting was left to offer.
signal nothing_left

@export var pool: Array[FittingData] = []
## Hidden (and its pickups can't be taken) until `open()` is called.
@export var hidden_until_open: bool = false
## A boss's reward: nothing below GradeTable.boss_min_grade is dealt (else D).
@export var boss_reward: bool = false
## A miniboss's reward: only grades between these two are dealt, even if fewer are left.
@export var lowest_grade: FittingData.Grade = FittingData.Grade.D
@export var highest_grade: FittingData.Grade = FittingData.Grade.S
## A boss's own fitting: `GradeTable.boss_chance` of the time it is one of the two.
## It is not in `pool`.
@export var boss_fitting: FittingData
## False for the time lender: his six are dealt at random, not by grade.
@export var graded: bool = true


func _ready() -> void:
	set_physics_process(not hidden_until_open)
	if hidden_until_open:
		hide()
	for pickup in _pickups():
		pickup.fitting = null  # the scene's own is only for the editor


## The first frame somebody is in the room (rooms stand still until then).
func _physics_process(_delta: float) -> void:
	set_physics_process(false)
	_deal()


func _deal() -> void:
	var worn: FittingSlots = (get_tree().get_first_node_in_group(&"player") as Player).fittings
	var rng := RandomNumberGenerator.new()
	rng.seed = randi()  # offers are not part of run_seed replays
	var from: Array[FittingData] = pool.filter(func(f: FittingData) -> bool:
		return f.grade >= lowest_grade and f.grade <= highest_grade)
	var first: FittingData = null
	if boss_fitting != null and not worn.fresh([boss_fitting]).is_empty() and rng.randf() < GradeTable.shared().boss_chance:
		first = boss_fitting
	var picks: Array[FittingData] = _pick(worn.fresh(from), rng, first)
	if picks.size() < _pickups().size():  # rather one seen before than no choice
		picks = _pick(worn.unworn(from), rng, first)
	var i := 0
	for pickup in _pickups():
		if i >= picks.size():
			pickup.queue_free()
			continue
		pickup.fitting = picks[i]
		i += 1
		pickup.taken.connect(_on_taken, CONNECT_ONE_SHOT)
	if picks.is_empty():
		nothing_left.emit()


func _pick(from: Array[FittingData], rng: RandomNumberGenerator, first: FittingData) -> Array[FittingData]:
	if not graded:
		from.shuffle()
		return from
	var table: GradeTable = GradeTable.shared()
	var lowest: int = table.boss_min_grade if boss_reward else FittingData.Grade.D
	return table.deal(from, _pickups().size(), clampi(GameState.stage_number, 1, 3), lowest, rng, first)


func open() -> void:
	if visible:
		return
	_deal()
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
