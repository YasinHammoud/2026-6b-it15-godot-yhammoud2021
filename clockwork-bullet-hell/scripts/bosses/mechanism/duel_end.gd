class_name DuelEnd
extends CanvasLayer
## The end of the duel: the last hit freezes everything, the bullets drop as brass pins, the
## copy winds down tick by tick and kneels. Then the player walks up and takes the missing
## gear out of its chest (GearSpot). Nothing can hurt the player from the last hit on.

## The player has the gear: the boss is over.
signal gear_taken

const PIN: PackedScene = preload("res://scenes/bosses/brass_pin.tscn")
const MAX_PINS: int = 90
const FREEZE_TIME: float = 1.0
## The copy tries to raise its arm at the player: frame of clone_end.png and seconds, slower
## and slower. The same for the player's hand reaching into its chest (player_take_gear.png).
const ARM_JERKS: Array[Vector2] = [Vector2(2, 0.2), Vector2(3, 0.24), Vector2(2, 0.1), Vector2(3, 0.36), Vector2(4, 0.5), Vector2(3, 0.12), Vector2(4, 0.62), Vector2(2, 0.4)]
const LAST_TICKS: Array[float] = [0.7, 1.0, 1.5, 2.2, 3.1]
const TAKE_DISTANCE: float = 21.0
const CLOSE_UP: Vector2 = Vector2(2, 2)

var _player: Player
var _clone: CloneDuelist
var _camera: FollowCamera
var _ticking: Tween

@onready var _flash: ColorRect = $Flash


func _ready() -> void:
	hide()


func play(clone: CloneDuelist, player: Player, rail: DialRail, dawn: Callable) -> void:
	if not is_inside_tree():  # called deferred; the fight was left in that moment
		return
	_clone = clone
	_player = player
	_camera = get_viewport().get_camera_2d() as FollowCamera
	_player.hold(true)
	_clone.break_down(player)
	var hanging: Array[Node] = _freeze_bullets()
	AudioManager.stop_music(0.03)
	AudioManager.play(&"end_bell")
	Fx.shake(clone, &"boss_death")
	_white_out()
	var tween := create_tween()
	tween.tween_interval(FREEZE_TIME)
	tween.tween_callback(_drop_bullets.bind(hanging))
	tween.tween_callback(_look_at.bind(clone))
	tween.tween_callback(clone.drop_gun)
	tween.tween_property(clone.sprite, ^"frame", 1, 0.0)
	tween.tween_property(clone, ^"position", clone.position - clone.facing() * 7.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.45)
	for jerk in ARM_JERKS:
		_pose(tween, int(jerk.x), jerk.y)
	_pose(tween, 5, 1.0)  # it looks at its hands
	tween.tween_callback(rail.lower)
	tween.tween_callback(dawn)
	_pose(tween, 6, 0.28)
	_pose(tween, 7, 0.75)
	_pose(tween, 8, 0.35)
	tween.tween_callback(_let_go)


## The chest is open: the player can walk again, while the copy's last ticks run out.
func _let_go() -> void:
	_look_at(null)
	_player.hold(false)
	var spot: GearSpot = _clone.gear_spot
	spot.taken.connect(_take_gear)
	spot.monitoring = true
	_ticking = create_tween()
	for gap in LAST_TICKS:
		_ticking.tween_interval(gap)
		_ticking.tween_callback(AudioManager.play.bind(&"copy_tick", -4.0))


## The player kneels down (the copy's `taker` sprite stands in) and takes the gear out.
func _take_gear(player: Player) -> void:
	if _ticking:
		_ticking.kill()
	player.hold(true)
	_look_at(_clone)
	var left: bool = player.global_position.x < _clone.global_position.x
	var spot: Vector2 = _clone.global_position + Vector2(-TAKE_DISTANCE if left else TAKE_DISTANCE, 2.0)
	var taker: Sprite2D = _clone.taker
	var tween := create_tween()
	tween.tween_property(player, ^"global_position", spot, 0.3)
	if _camera:
		tween.parallel().tween_property(_camera, ^"zoom", CLOSE_UP, 0.5).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(_swap_in.bind(player, taker, left))
	for step: Vector2 in [Vector2(0, 0.14), Vector2(1, 0.25), Vector2(2, 0.45)]:
		tween.tween_property(taker, ^"frame", int(step.x), 0.0)
		tween.tween_interval(step.y)
	tween.tween_callback(AudioManager.play.bind(&"gear_click"))
	for step: Vector2 in [Vector2(9, 0.22), Vector2(8, 0.08), Vector2(9, 0.12)]:  # its eyes flicker once more
		tween.tween_property(_clone.sprite, ^"frame", int(step.x), 0.0)
		tween.tween_interval(step.y)
	tween.tween_callback(AudioManager.play.bind(&"copy_stops"))
	tween.tween_property(_clone.sprite, ^"frame", 10, 0.0)
	tween.tween_property(taker, ^"frame", 3, 0.0)
	tween.tween_interval(0.75)
	tween.tween_property(taker, ^"frame", 4, 0.0)
	tween.tween_callback(AudioManager.play.bind(&"pickup", -4.0))
	tween.tween_interval(0.9)
	if _camera:
		tween.tween_property(_camera, ^"zoom", Vector2.ONE, 0.4).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(_finish.bind(player, taker))


func _swap_in(player: Player, taker: Sprite2D, left: bool) -> void:
	taker.global_position = player.global_position
	taker.flip_h = left  # the art faces left
	_clone.sprite.flip_h = not left
	taker.show()
	player.hide()


func _finish(player: Player, taker: Sprite2D) -> void:
	taker.hide()
	player.show()
	player.hold(false)
	_look_at(null)
	gear_taken.emit()


func _look_at(what: Node2D) -> void:
	if _camera:
		_camera.focus = what


func _pose(tween: Tween, frame: int, seconds: float) -> void:
	tween.tween_property(_clone.sprite, ^"frame", frame, 0.0)
	tween.tween_callback(AudioManager.play.bind(&"copy_tick"))
	tween.tween_interval(seconds)


func _white_out() -> void:
	_flash.color.a = 0.35 if Fx.reduce_flashes else 0.95
	show()
	var tween := create_tween()
	tween.tween_interval(0.06)
	tween.tween_property(_flash, ^"color:a", 0.0, 0.6)
	tween.tween_callback(hide)


## Every bullet, the player's too, stops in the air.
func _freeze_bullets() -> Array[Node]:
	var hanging: Array[Node] = []
	for group: StringName in [&"enemy_bullets", &"player_bullets"]:
		for bullet in get_tree().get_nodes_in_group(group):
			if not bullet.is_queued_for_deletion():
				bullet.process_mode = Node.PROCESS_MODE_DISABLED
				hanging.append(bullet)
	return hanging


func _drop_bullets(hanging: Array[Node]) -> void:
	var count: int = 0
	for bullet in hanging:
		if not is_instance_valid(bullet):
			continue
		if count < MAX_PINS:
			count += 1
			var pin: BrassPin = PIN.instantiate()
			_clone.get_parent().add_sibling(pin)
			pin.drop((bullet as Node2D).global_position)
		bullet.queue_free()
	if count > 0:
		AudioManager.play(&"pins_fall")
