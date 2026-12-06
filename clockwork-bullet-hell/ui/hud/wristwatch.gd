class_name Wristwatch
extends Control
## HUD health bar: a wristwatch whose 12 hour ticks are HP pips.
## The 12 tick sprites are placed in hud.tscn under Ticks (Tick01 at one o'clock
## ... Tick12 at twelve); this script only swaps lit/dim textures and turns the hands.
## All art is PNGs in assets/ui/wristwatch/ (see assets/README.md).

@export var tick_lit: Texture2D
@export var tick_dim: Texture2D

var _ticks: Array[Sprite2D] = []

@onready var _hour_hand: Sprite2D = $HourHand
@onready var _second_hand: Sprite2D = $SecondHand


func _ready() -> void:
	for child in $Ticks.get_children():
		if child is Sprite2D:
			_ticks.append(child)


func bind(health: Health) -> void:
	health.changed.connect(_on_health_changed)
	_on_health_changed(health.hp, health.max_hp)


func _process(_delta: float) -> void:
	var seconds: float = floorf(Time.get_ticks_msec() / 1000.0)
	_second_hand.rotation = TAU * seconds / 60.0


func _on_health_changed(hp: int, max_hp: int) -> void:
	for i in _ticks.size():
		var tick: Sprite2D = _ticks[i]
		tick.texture = tick_lit if i < hp else tick_dim
		tick.offset.x = -tick.texture.get_width() / 2.0  # keep it centred
	_hour_hand.rotation = TAU * hp / maxi(max_hp, 1)
