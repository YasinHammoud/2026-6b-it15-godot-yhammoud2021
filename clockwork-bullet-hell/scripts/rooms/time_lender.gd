class_name TimeLender
extends StaticBody2D
## Surprise room: a clockwork clerk with two fittings on offer (`Offers`). Take one and he
## keeps `ticks` of your maximum until the floor's boss is dead (the Stage then calls
## `close()` and gives them back, empty). One deal, and none once the boss is dead.

## Ticks he keeps.
@export var ticks: int = 3

var _open: bool = true

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _sign: Label = $Sign
@onready var _offers: FittingOffer = $Offers


func _ready() -> void:
	_offers.set_loan(ticks)
	_offers.chosen.connect(_on_signed)
	_sign.text = tr("One fitting for %d of your ticks,\nuntil this floor's boss is dead") % ticks


## The first frame somebody is in his room (rooms stand still until then): now it is
## known what you wear, so he offers something else.
func _physics_process(_delta: float) -> void:
	set_physics_process(false)
	_offers.open()


## The boss is dead: no more deals. A fitting you left here stays.
func close() -> void:
	if _open:
		_offers.queue_free()
	_open = false
	set_physics_process(false)
	_sprite.frame = 1
	_sign.text = "Closed"


func _on_signed() -> void:
	_open = false
	(get_tree().get_first_node_in_group(&"player") as Player).lend_ticks(ticks)
	_sign.text = tr("Signed. %d ticks are mine\nuntil the boss is dead") % ticks
	AudioManager.play(&"watch_wind")
