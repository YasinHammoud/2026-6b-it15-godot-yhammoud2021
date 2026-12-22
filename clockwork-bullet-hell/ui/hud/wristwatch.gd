class_name Wristwatch
extends Control
## HUD health bar: a wristwatch whose 12 hour ticks are HP pips.
## The 12 tick sprites are placed in wristwatch.tscn under Ticks (Tick01 at one o'clock
## ... Tick12 at twelve); this script only swaps textures and turns the hands.
## Each watch brings its own art (WatchData "Wristwatch art", see assets/README.md);
## the art placed in wristwatch.tscn is the default.

@export var tick_lit: Texture2D
@export var tick_dim: Texture2D
## A tick the time lender keeps.
@export var tick_locked: Texture2D

var _ticks: Array[Sprite2D] = []
var _hp: int = 0
var _max_hp: int = 1

@onready var _face: Sprite2D = $Face
@onready var _hour_hand: Sprite2D = $HourHand
@onready var _second_hand: Sprite2D = $SecondHand
@onready var _hub: Sprite2D = $Hub
@onready var _default: Dictionary = {
	"face": _face.texture, "tick_lit": tick_lit, "tick_dim": tick_dim,
	"hand_hour": _hour_hand.texture, "hand_second": _second_hand.texture, "hub": _hub.texture}


func _ready() -> void:
	for child in $Ticks.get_children():
		if child is Sprite2D:
			_ticks.append(child)


## Without a Health to follow (the win and death screen).
func show_ticks(hp: int, max_hp: int) -> void:
	_on_health_changed(hp, max_hp)


## The second hand strains for one more tick, falls back and stays still.
func stop() -> void:
	if not is_processing():
		return
	set_process(false)
	AudioManager.play(&"watch_tick")
	var at: float = _second_hand.rotation
	var tween := create_tween()
	tween.tween_property(_second_hand, ^"rotation", at + TAU / 60.0, 0.06)
	tween.tween_property(_second_hand, ^"rotation", at, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func bind(health: Health) -> void:
	health.changed.connect(_on_health_changed)
	_on_health_changed(health.hp, health.max_hp)


## Shows the equipped watch's design. Missing textures fall back to the default art.
func apply_watch(watch: WatchData) -> void:
	_face.texture = _pick(watch.face if watch else null, "face")
	tick_lit = _pick(watch.tick_lit if watch else null, "tick_lit")
	tick_dim = _pick(watch.tick_dim if watch else null, "tick_dim")
	_set_hand(_hour_hand, _pick(watch.hand_hour if watch else null, "hand_hour"))
	_set_hand(_second_hand, _pick(watch.hand_second if watch else null, "hand_second"))
	_hub.texture = _pick(watch.hub if watch else null, "hub")
	_on_health_changed(_hp, _max_hp)


func _process(_delta: float) -> void:
	var seconds: float = floorf(Time.get_ticks_msec() / 1000.0)
	_second_hand.rotation = TAU * seconds / 60.0


func _pick(texture: Texture2D, key: String) -> Texture2D:
	return texture if texture else _default[key]


## Hands pivot at their bottom centre, whatever size they are drawn.
func _set_hand(hand: Sprite2D, texture: Texture2D) -> void:
	hand.texture = texture
	hand.offset = Vector2(-floorf(texture.get_width() / 2.0), -texture.get_height())


func _on_health_changed(hp: int, max_hp: int) -> void:
	_hp = hp
	_max_hp = max_hp
	for i in _ticks.size():
		var tick: Sprite2D = _ticks[i]
		tick.texture = tick_lit if i < hp else (tick_dim if i < max_hp else tick_locked)
		tick.offset.x = -tick.texture.get_width() / 2.0  # keep it centred
	_hour_hand.rotation = TAU * hp / maxi(_ticks.size(), 1)  # at the last lit tick
