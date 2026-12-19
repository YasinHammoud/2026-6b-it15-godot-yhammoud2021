class_name DialBackRoom
extends Node2D
## The room behind the great dial, after the final boss: no gun, no watch, no Hud, only the
## slow ticking of the great clock and the morning coming through the glass. The master, wired
## into it, speaks when you come close; setting the gear in his unfinished watch leads on.

## The master's lines over his head, one after the other.
@export_multiline var lines: Array[String] = []
@export var line_time: float = 4.6
## He speaks when the player is this close to him or to the watch.
@export var speak_distance: float = 92.0
## Seconds between two ticks of the great clock, and until it is morning.
@export var tick_time: float = 1.5
@export var dawn_time: float = 50.0

var _spoken: bool = false
var _tick_wait: float = 0.6

@onready var _player: Player = $Player
@onready var _master: Sprite2D = $Master/Body
@onready var _speech: Label = $Master/Speech
@onready var _bench: Sprite2D = $Bench/Body
@onready var _spot: GearSpot = $Bench/GearSpot
@onready var _lid: Label = $Bench/Lid
@onready var _dawn: Sprite2D = $Dawn
@onready var _dark: ColorRect = $Front/Dark
@onready var _skip: Label = $Front/Skip
@onready var _gears: Array[Node] = $Gears.get_children()


func _ready() -> void:
	AudioManager.base_track = &""
	GameState.enter_ending()
	TimeWarp.reset()
	_player.gun.hide()
	_skip.visible = GameState.can_skip_ending()
	_update_keys()
	Pad.changed.connect(_update_keys)
	_spot.taken.connect(_on_gear_set)
	create_tween().tween_property(_dawn, ^"modulate:a", 1.0, dawn_time)
	create_tween().tween_property(_dark, ^"color:a", 0.0, 1.6)


func _update_keys() -> void:
	_skip.text = Settings.fill_keys("{menu} Skip")


func _process(delta: float) -> void:
	_tick_wait -= delta
	if _tick_wait <= 0.0:
		_tick_wait += tick_time
		_tick()
	if not _spoken and (_near(_master) or _near(_bench)):
		_spoken = true
		_speak()
	_lid.visible = _spot.monitoring and _spot.overlaps_body(_player) and _spot.interact_prompt() != ""


func _near(what: Node2D) -> bool:
	return _player.global_position.distance_to(what.global_position) < speak_distance


func _unhandled_input(event: InputEvent) -> void:
	if _skip.visible and event.is_action_pressed(&"menu") and GameState.state == GameState.State.PLAYING:
		get_viewport().set_input_as_handled()
		_skip.hide()
		_player.hold(true)
		_dark.color.a = 1.0
		GameState.finish_ending()


## The great clock moves on by one step, and every wheel with it.
func _tick() -> void:
	AudioManager.play(&"great_tick", -3.0)
	var tween := create_tween()
	for step in 3:
		tween.tween_callback(_turn_gears)
		tween.tween_interval(0.05)


func _turn_gears() -> void:
	for i in _gears.size():
		var gear := _gears[i] as Sprite2D
		gear.frame = posmod(gear.frame + (1 if i % 2 == 0 else -1), gear.hframes)


func _speak() -> void:
	_master.frame = 2  # he looks up
	_spot.monitoring = true
	for line in lines:
		_speech.text = line
		_speech.modulate.a = 0.0
		_speech.show()
		var tween := create_tween()
		tween.tween_property(_speech, ^"modulate:a", 1.0, 0.4)
		tween.tween_interval(line_time)
		tween.tween_property(_speech, ^"modulate:a", 0.0, 0.5)
		await tween.finished
	_speech.hide()
	_master.frame = 0


func _on_gear_set(player: Player) -> void:
	player.hold(true)
	_bench.frame = 1
	AudioManager.play(&"gear_click")
	var tween := create_tween()
	tween.tween_interval(1.4)
	tween.tween_property(_dark, ^"color:a", 1.0, 1.2)
	tween.tween_interval(0.5)
	tween.tween_callback(get_tree().change_scene_to_file.bind(GameState.PICTURES_SCENE))
