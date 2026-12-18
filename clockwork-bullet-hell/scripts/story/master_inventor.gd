class_name MasterInventor
extends StaticBody2D
## The master, only ever seen in the flashback: says a line above his head and
## fires slow, single test shots at the player while `testing`.

@export var test_attack: AttackData

@onready var _emitter: BulletEmitter = $BulletEmitter
@onready var _speech: Label = $Speech

var testing: bool = false:
	set(value):
		if value and not testing:
			_emitter.set_attack(test_attack, 1.0)  # a moment to read the prompt first
		testing = value
		_emitter.active = value


func _ready() -> void:
	_speech.hide()


## Shows `line` until the next one ("" = silent).
func say(line: String) -> void:
	_speech.text = line
	_speech.visible = line != ""
