class_name WindingPage
extends Control
## First picture of the ending, and the only one you do something in: hold the interact key
## (or the mouse button) to wind the master's watch. With every turn the great clock ticks
## slower, the watch louder, and the night (`Cold`) turns into morning (`Warm`, the same
## picture in other light). Letting go just waits. On the last turn the wires slip off.

@export var turns: float = 6.0
@export var turn_time: float = 1.15
## Seconds between two ticks of the great clock, at the start and at the end.
@export var great_tick: Vector2 = Vector2(1.1, 3.2)
@export var great_volume: Vector2 = Vector2(-1.0, -16.0)
@export var watch_volume: Vector2 = Vector2(-24.0, -3.0)
@export var watch_tick: float = 0.5
## After the wires fell: how long it stays silent.
@export var silence: float = 1.0

## 0 to 1.
var wound: float = 0.0
var _great_wait: float = 0.3
var _watch_wait: float = 0.0
var _half_turns: int = 0
var _finished: bool = false
var _busy: bool = true

@onready var _cold: CanvasGroup = $Cold
@onready var _warm: CanvasGroup = $Warm
@onready var _prompt: Label = $Prompt
@onready var _text: Label = $Text


func _ready() -> void:
	_warm.self_modulate.a = 0.0
	_text.modulate.a = 0.0
	_update_keys()
	Pad.changed.connect(_update_keys)


func _update_keys() -> void:
	_prompt.text = Settings.fill_keys("Hold {interact} to wind the watch")


## StoryPages stays on this page until it is done.
func is_busy() -> bool:
	return _busy


func _process(delta: float) -> void:
	if not is_visible_in_tree() or _finished:
		return
	_great_wait -= delta
	if _great_wait <= 0.0:
		_great_wait = lerpf(great_tick.x, great_tick.y, wound)
		AudioManager.play(&"great_tick", lerpf(great_volume.x, great_volume.y, wound))
		_step_gears()
	_watch_wait -= delta
	if _watch_wait <= 0.0 and wound > 0.05:
		_watch_wait = watch_tick
		AudioManager.play(&"watch_tick", lerpf(watch_volume.x, watch_volume.y, wound))
	var holding: bool = Input.is_action_pressed(&"interact") or Input.is_action_pressed(&"shoot")
	_prompt.modulate.a = move_toward(_prompt.modulate.a, 0.35 if holding else 1.0, delta * 3.0)
	if holding:
		_wind(delta)


func _wind(delta: float) -> void:
	wound = minf(wound + delta / (turns * turn_time), 1.0)
	var turned: float = wound * turns
	var part: float = fposmod(turned, 1.0)
	_set_frame(^"Hand", 0 if part < 0.25 else (2 if part > 0.5 and part < 0.85 else 1))
	_set_frame(^"NewGear", int(turned * 8.0) % 8)
	_warm.self_modulate.a = smoothstep(0.0, 1.0, wound)
	if int(turned * 2.0) != _half_turns:
		_half_turns = int(turned * 2.0)
		AudioManager.play(&"watch_wind", -4.0)
	if wound >= 1.0:
		_let_go()


func _set_frame(path: NodePath, frame: int) -> void:
	for side: Node in [_cold, _warm]:
		(side.get_node(path) as Sprite2D).frame = frame


## One tick of the great clock: the wheels jump on, less and less far.
func _step_gears() -> void:
	var tween := create_tween()
	for step in roundi(lerpf(4.0, 1.0, wound)):
		tween.tween_callback(_turn_gears)
		tween.tween_interval(0.06)


func _turn_gears() -> void:
	for side: Node in [_cold, _warm]:
		for gear: Sprite2D in side.get_node(^"Gears").get_children():
			var on: int = 1 if gear.get_index() % 2 == 0 else -1
			gear.frame = posmod(gear.frame + on, gear.hframes * gear.vframes)


## Fully wound: the wires fall, silence, then his words.
func _let_go() -> void:
	_finished = true
	_prompt.hide()
	AudioManager.play(&"gear_click")
	var wires: Sprite2D = _warm.get_node(^"Wires")
	var tween := create_tween()
	tween.tween_interval(0.35)
	tween.tween_callback(AudioManager.play.bind(&"pins_fall", -6.0))
	tween.tween_property(wires, ^"position:y", 10.0, 0.18)
	tween.tween_property(wires, ^"position:y", 320.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_interval(0.5 + silence)
	tween.tween_property(_text, ^"modulate:a", 1.0, 0.8)
	tween.tween_callback(set.bind(&"_busy", false))
