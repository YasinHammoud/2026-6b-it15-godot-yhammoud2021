class_name TimeLender
extends StaticBody2D
## Surprise room: a clockwork clerk with two of his own fittings on offer (`Offers`; no other
## room has them, and they can't be tuned). Take one and he
## keeps `ticks` of your maximum until the floor's boss is dead (the Stage then calls
## `close()` and gives them back, empty). One deal, and none once the boss is dead.

## Ticks he keeps.
@export var ticks: int = 3

enum State { OPEN, SIGNED, CLOSED }

var _state: State = State.OPEN

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _sign: Label = $Sign
@onready var _offers: FittingOffer = $Offers


func _ready() -> void:
	_offers.set_loan(ticks)
	_offers.chosen.connect(_on_signed)
	_write_sign()


## The first frame somebody is in his room (rooms stand still until then): now it is
## known what you wear, so he offers something else.
func _physics_process(_delta: float) -> void:
	set_physics_process(false)
	_offers.open()


## The language was switched: texts put together in code are built again.
func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_write_sign()


## The boss is dead: no more deals. A fitting you left here stays.
func close() -> void:
	if _state == State.OPEN:
		_offers.queue_free()
	_state = State.CLOSED
	set_physics_process(false)
	_sprite.frame = 1
	_write_sign()


func _on_signed() -> void:
	_state = State.SIGNED
	(get_tree().get_first_node_in_group(&"player") as Player).lend_ticks(ticks)
	_write_sign()
	AudioManager.play(&"watch_wind")


func _write_sign() -> void:
	match _state:
		State.OPEN:
			_sign.text = tr("One fitting for %d of your ticks,\nuntil this floor's boss is dead") % ticks
		State.SIGNED:
			_sign.text = tr("Signed. %d ticks are mine\nuntil the boss is dead") % ticks
		State.CLOSED:
			_sign.text = "Closed"
