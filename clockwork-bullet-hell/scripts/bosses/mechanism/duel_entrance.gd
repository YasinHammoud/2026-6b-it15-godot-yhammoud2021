class_name DuelEntrance
extends CanvasLayer
## The scene between the barrel's end and the duel: black bars, the camera on the barrel, it
## runs down, the mask drops, the door opens on two lit eyes and the clone walks out. The
## player stands still meanwhile. `interact` or `dash` skips it.

## The clone stands in the light: time for the line and the music.
signal clone_out
signal finished

const BAR_HEIGHT: float = 34.0
const OPEN_FRAMES: Array[int] = [5, 6, 4]
## Where the mask lies afterwards, and how far the clone keeps clear of the player.
const MASK_REST: Vector2 = Vector2(-45, 32)
const CLEARANCE: float = 120.0

var _tween: Tween
var _player: Player
var _clone: CloneDuelist
var _barrel: Sprite2D
var _mask: Sprite2D
var _camera: FollowCamera
var _skipping: bool = false

@onready var _top: ColorRect = $Top
@onready var _bottom: ColorRect = $Bottom


func _ready() -> void:
	hide()
	_update_keys()
	Pad.changed.connect(_update_keys)


func _update_keys() -> void:
	$Bottom/SkipHint.text = Settings.fill_keys("{interact} Skip")


func play(barrel: Sprite2D, mask: Sprite2D, eyes: Sprite2D, clone: CloneDuelist, player: Player) -> void:
	_player = player
	_clone = clone
	_barrel = barrel
	_mask = mask
	_player.hold(true)
	_camera = get_viewport().get_camera_2d() as FollowCamera
	if _camera:
		_camera.focus = barrel
	show()
	_tween = create_tween()
	_bars(0.0, BAR_HEIGHT)
	_tween.parallel().tween_property(_player, ^"global_position", _clear_spot(), 0.5).set_trans(Tween.TRANS_SINE)
	# It runs down: slower and slower, shaking.
	_sound(&"mechanism_stop")
	for i in 9:
		_tween.tween_callback(_shiver.bind(i))
		_tween.tween_interval(0.07 + i * 0.022)
	_tween.tween_callback(_shiver.bind(0))
	_tween.tween_property(_mask, ^"frame", 3, 0.0)
	_tween.tween_interval(0.35)
	_tween.tween_property(_mask, ^"position", MASK_REST, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.parallel().tween_property(_mask, ^"rotation", -0.35, 0.38)
	_sound(&"mechanism_crash")
	_tween.tween_property(_mask, ^"position", MASK_REST + Vector2(-3, -7), 0.09)
	_tween.tween_property(_mask, ^"position", MASK_REST + Vector2(-5, 0), 0.09)
	_tween.tween_interval(0.35)
	_sound(&"door_open")
	for frame in OPEN_FRAMES:
		_tween.tween_property(_barrel, ^"frame", frame, 0.0)
		_tween.tween_interval(0.16)
	_tween.tween_interval(0.35)
	for lit: bool in [true, false, true]:  # the eyes light up with a flicker
		_tween.tween_property(eyes, ^"visible", lit, 0.0)
		_tween.tween_interval(0.08 if not lit else 0.14)
	_sound(&"mechanism_record")
	_tween.tween_interval(0.55)
	_tween.tween_callback(_clone.prepare.bind(_player))
	_tween.tween_method(_clone.step_out, 0.0, 1.0, 1.1)
	_tween.parallel().tween_callback(eyes.hide)
	_tween.tween_callback(clone_out.emit)
	_tween.tween_interval(0.5)
	_tween.tween_callback(_clone.draw_gun)
	_tween.tween_interval(1.2)
	_bars(BAR_HEIGHT, 0.0)
	_tween.tween_callback(_end)


func _unhandled_input(event: InputEvent) -> void:
	if _tween and _tween.is_running() and (event.is_action_pressed(&"interact") or event.is_action_pressed(&"dash")):
		get_viewport().set_input_as_handled()
		_skipping = true
		_tween.custom_step(60.0)


func _end() -> void:
	hide()
	if _camera:
		_camera.focus = null
	_player.hold(false)
	_clone.fight()
	finished.emit()


func _bars(from: float, to: float) -> void:
	_tween.tween_method(_set_bars, from, to, 0.4).set_trans(Tween.TRANS_SINE)


func _set_bars(height: float) -> void:
	_top.size.y = height
	_bottom.position.y = get_viewport().get_visible_rect().size.y - height


## One of the last turns of the barrel (0 = it stands still again).
func _shiver(step: int) -> void:
	_barrel.offset.x = 0.0 if step == 0 else (1.0 if step % 2 == 0 else -1.0)
	_barrel.frame = step % 4


func _sound(sound: StringName) -> void:
	_tween.tween_callback(func() -> void:
		if not _skipping:
			AudioManager.play(sound, -2.0))


## The player makes room if they stand where the clone comes out.
func _clear_spot() -> Vector2:
	var exit: Vector2 = _clone.exit_point()
	var away: Vector2 = _player.global_position - exit
	if away.length() >= CLEARANCE:
		return _player.global_position
	away.y = maxf(away.y, 40.0)
	return exit + away.normalized() * CLEARANCE
