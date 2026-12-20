class_name BossIntro
extends CanvasLayer
## A boss's entrance, placed in every stage: black bars, the camera on the boss, its own move
## (Boss.play_intro), then its name and line. Player and boss stand still meanwhile.
## `interact` or `dash` skips it. Skipping runs the rest of the tween at once, so a move has
## to end in the boss's normal pose and use `sound`, `puff` and `shake` for its effects.

signal finished(boss: Boss)

const BAR_TOP: float = 34.0
const BAR_BOTTOM: float = 44.0
const SCREEN: Vector2 = Vector2(640, 360)
## The boss stands a bit above the middle, its name is below.
const LOOK_BELOW: float = 16.0

## Skipping works from here on, so a dash through the door doesn't do it by accident.
@export var skip_after: float = 0.4
## How long the name stays.
@export var name_time: float = 1.1
## The bosses' moves run this much faster than written.
@export var move_speed: float = 1.4

## The running entrance: a boss appends its move to it.
var tween: Tween
var player: Player

var _boss: Boss
var _hud: Hud
var _camera: FollowCamera
var _age: float = 0.0
var _skipping: bool = false

@onready var _top: ColorRect = $Top
@onready var _bottom: ColorRect = $Bottom
@onready var _edges: TextureRect = $Edges
@onready var _flash: ColorRect = $Flash
@onready var _dust: CPUParticles2D = $Dust
@onready var _name: Label = $Name
@onready var _rule: TextureRect = $Rule
@onready var _line: Label = $Bottom/Line
@onready var _look: Node2D = $Look


func _ready() -> void:
	hide()
	Pad.changed.connect(_write)
	GameState.state_changed.connect(_on_state_changed)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_write()


func is_playing() -> bool:
	return _boss != null


func play(boss: Boss, who: Player, hud: Hud) -> void:
	_boss = boss
	player = who
	_hud = hud
	_age = 0.0
	_skipping = false
	_write()
	_set_bars(0.0)
	for part: CanvasItem in [_edges, _flash, _name]:
		part.modulate.a = 0.0
	_rule.scale.x = 0.0
	_line.visible_ratio = 0.0
	_dust.emitting = true
	show()
	_hud.hide()
	player.hold(true)
	boss.process_mode = Node.PROCESS_MODE_DISABLED
	boss.died.connect(_on_boss_died)
	_look.global_position = boss.global_position + Vector2(0, LOOK_BELOW)
	_camera = get_viewport().get_camera_2d() as FollowCamera
	if _camera:
		_camera.focus = _look
	tween = create_tween()
	if boss.data.music != &"":
		AudioManager.stop_music(0.5)  # quiet for its move, its music starts with the name
	sound(&"boss_bars")
	_move_stage(true, 0.4)
	tween.tween_interval(0.1)
	tween.tween_callback(tween.set_speed_scale.bind(move_speed))
	boss.play_intro(self)
	tween.tween_callback(tween.set_speed_scale.bind(1.0))
	_show_name()
	tween.tween_interval(name_time)
	_move_stage(false, 0.3)
	tween.tween_callback(_end)


# --- For the bosses' moves ---

func sound(sfx: StringName, volume_db: float = -2.0) -> void:
	_effect(func() -> void: AudioManager.play(sfx, volume_db))


## Dust (or another effect scene) at `offset` from the boss.
func puff(offset: Vector2, effect: String = Fx.DASH_DUST) -> void:
	var at: Vector2 = _boss.global_position + offset
	_effect(func() -> void: Fx.spawn(self, effect, at))


func shake(event: StringName) -> void:
	_effect(func() -> void: Fx.shake(self, event))


## A step that is left out when the player skips.
func _effect(step: Callable) -> void:
	tween.tween_callback(func() -> void:
		if not _skipping:
			step.call())


# --- The frame around it ---

## Bars, dark edges and zoom, in or out together.
func _move_stage(on: bool, time: float) -> void:
	var zoom: Vector2 = Vector2.ONE * (_boss.intro_zoom if on else 1.0)
	tween.tween_method(_set_bars, 0.0 if on else 1.0, 1.0 if on else 0.0, time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(_edges, ^"modulate:a", 1.0 if on else 0.0, time)
	if _camera:
		tween.parallel().tween_property(_camera, ^"zoom", zoom, time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	if not on:
		tween.parallel().tween_property(_name, ^"modulate:a", 0.0, time * 0.5)
		tween.parallel().tween_property(_rule, ^"scale:x", 0.0, time * 0.5)


func _show_name() -> void:
	var rest: float = _name.position.x
	tween.tween_callback(_boss.start_music)  # also when skipped
	sound(&"boss_slam")
	shake(&"boss_phase")
	_effect(func() -> void: _flash.modulate.a = 0.0 if Fx.reduce_flashes else 0.45)
	tween.tween_property(_name, ^"position:x", rest, 0.16).from(rest - 90.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(_name, ^"modulate:a", 1.0, 0.08)
	tween.parallel().tween_property(_flash, ^"modulate:a", 0.0, 0.3)
	tween.parallel().tween_property(_rule, ^"scale:x", 1.0, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(_line, ^"visible_ratio", 1.0, 0.5)


func _set_bars(share: float) -> void:
	_top.position.y = -BAR_TOP * (1.0 - share)
	_bottom.position.y = SCREEN.y - BAR_BOTTOM * share


func _write() -> void:
	$Top/SkipHint.text = Settings.fill_keys("{interact} Skip")
	if is_playing():
		_name.text = tr(_boss.data.display_name).to_upper()
		_line.text = _boss.intro_line()


func _process(delta: float) -> void:
	_age += delta


func _unhandled_input(event: InputEvent) -> void:
	if not is_playing() or _age < skip_after:
		return
	if event.is_action_pressed(&"interact") or event.is_action_pressed(&"dash"):
		get_viewport().set_input_as_handled()
		_skipping = true
		tween.custom_step(60.0)


## The pause menu is part of the HUD.
func _on_state_changed(state: int) -> void:
	if is_playing():
		visible = state == GameState.State.PLAYING
		_hud.visible = not visible


func _on_boss_died(_dead: Node) -> void:
	tween.kill()
	_end()


func _end() -> void:
	var boss: Boss = _boss
	_boss = null
	hide()
	_dust.emitting = false
	_hud.show()
	player.hold(false)
	if _camera:
		_camera.focus = null
		_camera.zoom = Vector2.ONE
	boss.died.disconnect(_on_boss_died)
	boss.process_mode = Node.PROCESS_MODE_INHERIT
	if boss.health.is_alive():
		finished.emit(boss)
