class_name Wristwatch
extends Control
## HUD health bar: a wristwatch whose 12 hour ticks are HP pips.
## Pip 1 sits at one o'clock, pip 12 at twelve; the hour hand points at current HP.
## All art is PNGs in assets/ui/wristwatch/ (see assets/README.md).

@export var tick_lit: Texture2D
@export var tick_dim: Texture2D
## Distance from the watch centre to the outer end of each tick.
@export var tick_radius: float = 22.0

var _hp: int = 12
var _max_hp: int = 12
var _ticks: Array[Sprite2D] = []

@onready var _tick_root: Node2D = $Ticks
@onready var _hour_hand: Sprite2D = $HourHand
@onready var _second_hand: Sprite2D = $SecondHand


func _ready() -> void:
	# Hands point up with the pivot at their bottom centre, whatever the PNG size.
	for hand: Sprite2D in [_hour_hand, _second_hand]:
		hand.centered = false
		hand.offset = Vector2(-hand.texture.get_width() / 2.0, -hand.texture.get_height())


func bind(health: Health) -> void:
	health.changed.connect(_on_health_changed)
	_on_health_changed(health.hp, health.max_hp)


func _process(_delta: float) -> void:
	var seconds: float = floorf(Time.get_ticks_msec() / 1000.0)
	_second_hand.rotation = TAU * seconds / 60.0


func _on_health_changed(hp: int, max_hp: int) -> void:
	_hp = hp
	_max_hp = maxi(max_hp, 1)
	_rebuild_ticks()
	_hour_hand.rotation = TAU * _hp / _max_hp


## Tick images point up, pivot at the bottom centre (their inner end).
func _rebuild_ticks() -> void:
	while _ticks.size() < _max_hp:
		var tick := Sprite2D.new()
		tick.centered = false
		_tick_root.add_child(tick)
		_ticks.append(tick)
	for i in _ticks.size():
		var tick: Sprite2D = _ticks[i]
		tick.visible = i < _max_hp
		tick.texture = tick_lit if i < _hp else tick_dim
		var angle: float = TAU * (i + 1) / _max_hp
		var length: float = tick.texture.get_height()
		tick.offset = Vector2(-tick.texture.get_width() / 2.0, -length)
		tick.rotation = angle
		tick.position = Vector2.UP.rotated(angle) * (tick_radius - length)
