class_name BellRoom
extends Room
## Surprise room: an empty room with a big bell (`Props/Bell`). Ringing it shuts the doors
## and calls a wave of the floor's enemies (`rounds`, one RoomSpawns per ring, harder each
## time). Beating it pays its prize and opens the doors: ring again or leave. It never
## counts as a cleared room (no `cleared` signal, no tick, no step of the stopped clock).

## A ring's wave was beaten (1 = the first); its prize is already there.
signal round_won(number: int)

@export var rounds: Array[RoomSpawns] = []
## Brass cogs per beaten round.
@export var prize_cogs: Array[int] = [12, 8, 0]
@export var cog_scene: PackedScene
## Lies beside the bell after the second round.
@export var kit_scene: PackedScene
## Seconds between the ring and the wave.
@export var ring_delay: float = 1.2

var rounds_won: int = 0
var _ringing: bool = false

@onready var _bell: WaveBell = $Props/Bell
## Pick 1 of 3 fittings, shown after the last round.
@onready var _reward: FittingOffer = $Props/BellReward


func _ready() -> void:
	super()
	_bell.rung.connect(ring)


## Shuts the doors and calls the next round.
func ring() -> void:
	if _ringing or rounds_won >= rounds.size():
		return
	_ringing = true
	is_cleared = false
	for side in 4:
		if _walls.has_door(side):
			_door_node(side).close()
	_bell.toll()
	get_tree().create_timer(ring_delay, false).timeout.connect(_call_wave)


func _call_wave() -> void:
	entry = (get_tree().get_first_node_in_group(&"player") as Node2D).global_position
	spawns = rounds[rounds_won]
	wave = 0
	_next_wave()


func _finish() -> void:
	if not _ringing:
		super()  # just walked in: the doors stand open
		return
	_ringing = false
	is_cleared = true
	_open_doors(true)
	_give_prize(rounds_won)
	rounds_won += 1
	_bell.rest(rounds_won)
	round_won.emit(rounds_won)


func _give_prize(index: int) -> void:
	for i in prize_cogs[index]:
		_drop(cog_scene, Vector2.from_angle(TAU * i / prize_cogs[index]) * 30.0)
	if index == 1:
		_drop(kit_scene, Vector2(0, 32))
	elif index == rounds.size() - 1:
		_reward.open()


func _drop(scene: PackedScene, offset: Vector2) -> void:
	var pickup := scene.instantiate() as Pickup
	pickup.lifetime = 0.0  # a prize never vanishes while you are here
	pickup.position = free_drop_point(_bell.global_position + offset) - global_position
	add_child.call_deferred(pickup)
