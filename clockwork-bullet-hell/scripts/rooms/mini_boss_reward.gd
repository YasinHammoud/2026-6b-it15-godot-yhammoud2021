class_name MiniBossReward
extends Node2D
## Lies where a miniboss stood once it is beaten: pick 1 of 2 middling fittings, a Repair
## Kit and some cogs. Everything stays until it is taken, also when you leave the room.

## The Stage scatters these.
signal cogs_wanted(count: int)

@export var cogs: int = 8
## On top when no fitting is left to offer.
@export var cogs_instead: int = 10

@onready var _offer: FittingOffer = $Offer
@onready var _kit: Pickup = $RepairKit


func _ready() -> void:
	_kit.remove_from_group(&"pickups")  # leaving the room clears that group
	_offer.nothing_left.connect(func() -> void: cogs_wanted.emit(cogs_instead))


func open() -> void:
	cogs_wanted.emit(cogs)
	_offer.open()
