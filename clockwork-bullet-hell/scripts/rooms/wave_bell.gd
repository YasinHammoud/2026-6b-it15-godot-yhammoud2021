class_name WaveBell
extends Area2D
## The bell of a BellRoom. `interact` rings it; its prompt names the prize of the next wave.

signal rung

## One prompt per round.
@export var offers: Array[String] = []

var _round: int = 0
var _swinging: bool = false

@onready var _bell: Sprite2D = $Bell


func _ready() -> void:
	add_to_group(Interactor.GROUP)


func interact_prompt() -> String:
	return "" if _swinging or _round >= offers.size() else offers[_round]


func interact_offset() -> Vector2:
	return Vector2(0, 34)  # under the player, so it doesn't cover the bell


func interact(_player: Player) -> void:
	rung.emit()


## It rings: no prompt until the wave is beaten (`rest`).
func toll() -> void:
	_swinging = true
	AudioManager.play(&"wave_bell")
	Fx.shake(self, &"watch_ability")
	var tween := create_tween()
	for angle: float in [0.5, -0.42, 0.34, -0.24, 0.14, -0.07, 0.0]:
		tween.tween_property(_bell, ^"rotation", angle, 0.28).set_trans(Tween.TRANS_SINE)


## The wave is beaten; `rounds_won` is the number of beaten rounds.
func rest(rounds_won: int) -> void:
	_swinging = false
	_round = rounds_won
