class_name CloneDuelist
extends CharacterBody2D
## The recorded copy of the player, the Master Mechanism's last phase: their gun and watch,
## and from half of its health a second, borrowed watch. CloneBrain decides, CloneGun and
## CloneWatch act, every dash leaves a CloneAfterimage. It sleeps inside the barrel until the
## DuelEntrance walks it out; `on_hit` takes its damage (the boss owns the health bar).

## From the doorway to where it stands when the duel starts.
const STEP_OUT: Vector2 = Vector2(0, 52)
const BORROW_PAUSE: float = 0.8

@export var stats: CloneStats
@export var afterimage_scene: PackedScene
## Its poses after the last hit, one row (DuelEnd picks the frames).
@export var end_sheet: Texture2D
@export var end_frames: int = 11

## Called with the damage of every hit; returns whether it landed.
var on_hit: Callable
var brain: CloneBrain

var _move: Vector2 = Vector2.ZERO
var _dash_dir: Vector2 = Vector2.ZERO
var _dash_left: float = 0.0
var _iframes: float = 0.0
var _dash_cooldown: float = 0.0
## Seconds it doesn't shoot (stepping out, winding up the borrowed watch).
var _hold: float = 0.0
var _fighting: bool = false
var _doorway: Vector2 = Vector2.ZERO
var _borrowed: bool = false
var _frame_time: float = 0.0
## Gauntlet Watch: a dash at the player that hurts on touch.
var _lunging: bool = false

@onready var gun: CloneGun = $Gun
@onready var watch: CloneWatch = $Watch
@onready var sprite: Sprite2D = $Body
@onready var gear_spot: GearSpot = $GearSpot
## Stands in for the player while they take the gear.
@onready var taker: Sprite2D = $Taker


func _ready() -> void:
	gun.stats = stats
	watch.stats = stats
	watch.split.connect(_leave_image.bind(stats.image_shots.y))
	watch.lunge.connect(_lunge)
	brain = CloneBrain.new(self)
	hide()
	process_mode = PROCESS_MODE_DISABLED


## Takes the player's gun and watch; still a shadow in the doorway.
func prepare(player: Player) -> void:
	_doorway = position
	gun.equip(player.gun.data)
	gun.hide()
	watch.wear(player.watch_slot.watch, gun)
	gun.look(player)
	sprite.flip_h = player.global_position.x > global_position.x
	step_out(0.0)
	show()


## `share` 0 to 1: from the dark doorway into the light.
func step_out(share: float) -> void:
	position = _doorway + STEP_OUT * share
	modulate = Color.BLACK.lerp(Color.WHITE, clampf(share * 1.6 - 0.3, 0.0, 1.0))
	sprite.frame = 6 + int(share * 9.0) % 6 if share < 1.0 else 0


func draw_gun() -> void:
	gun.show()
	AudioManager.play(&"menu_click")


func exit_point() -> Vector2:
	return (get_parent() as Node2D).to_global(position + STEP_OUT)


func fight() -> void:
	_fighting = true
	_hold = 0.4
	process_mode = PROCESS_MODE_INHERIT
	add_to_group(&"enemies")


## Beaten: it stops where it is, in its first broken pose.
func break_down(player: Player) -> void:
	_fighting = false
	process_mode = PROCESS_MODE_DISABLED
	remove_from_group(&"enemies")
	watch.hide()
	sprite.texture = end_sheet
	sprite.hframes = end_frames
	sprite.vframes = 1
	sprite.frame = 0
	sprite.flip_h = player.global_position.x > global_position.x


func facing() -> Vector2:
	return Vector2.RIGHT if sprite.flip_h else Vector2.LEFT


func drop_gun() -> void:
	var tween := gun.create_tween().set_parallel()
	gun.process_mode = PROCESS_MODE_PAUSABLE  # the rest of it stands still
	tween.tween_property(gun, ^"position", gun.position + facing() * 12.0 + Vector2(0, 11), 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(gun, ^"rotation", 0.15 if gun.scale.y > 0.0 else PI - 0.15, 0.3)
	AudioManager.play(&"gun_drop")


## Half of its health is gone: a second watch, after a short untouchable moment.
func borrow_watch() -> void:
	if _borrowed:
		return
	_borrowed = true
	_hold = BORROW_PAUSE
	_iframes = BORROW_PAUSE
	AudioManager.play(&"boss_phase", -4.0)
	watch.borrow()


func is_reloading() -> bool:
	return gun.is_reloading()


func walk_speed() -> float:
	return stats.move_speed * (gun.style.burst_walk if gun.is_bursting() else 1.0)


func take_hit(amount: int) -> bool:
	return false if _iframes > 0.0 or not _fighting else on_hit.call(amount)


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null or not player.visible:
		return
	var warp: float = TimeWarp.enemy_scale()
	delta *= warp
	gun.look(player)
	_iframes -= delta
	_dash_cooldown -= delta
	_dash_left -= delta
	_hold -= delta
	var walk: Vector2 = brain.walk(delta, player)
	if _dash_left > 0.0:
		_move = _dash_dir * (stats.lunge_reach / stats.lunge_time if _lunging else stats.dash_speed)
		if _lunging and global_position.distance_to(player.global_position) < 16.0:
			_lunging = false
			player.take_hit(1)
	else:
		_lunging = false
		_move = _move.limit_length(stats.move_speed).move_toward(walk * walk_speed(), stats.acceleration * delta)
		if _dash_cooldown <= 0.0:
			_try_dash()
	velocity = _move * warp
	move_and_slide()
	_animate(delta, player)
	if _hold > 0.0:
		return
	watch.tick(delta, player)
	gun.tick(delta, player, brain, brain.sees_player and _dash_left <= 0.0 and not watch.is_winding())


func _try_dash() -> void:
	_dash_dir = brain.dash()
	if _dash_dir == Vector2.ZERO:
		return
	_dash_left = stats.dash_time
	_iframes = maxf(_iframes, stats.dash_time + stats.dash_iframes_extra)
	_dash_cooldown = stats.dash_time + stats.dash_cooldown
	_leave_image(stats.image_shots.y if _borrowed else stats.image_shots.x)
	AudioManager.play(&"dash", -5.0)


func _lunge(direction: Vector2) -> void:
	_dash_dir = direction
	_dash_left = stats.lunge_time
	_lunging = true
	_iframes = maxf(_iframes, stats.lunge_time)
	AudioManager.play(&"sword_thrust")


func _leave_image(shots: int) -> void:
	var image: CloneAfterimage = afterimage_scene.instantiate()
	add_sibling(image)
	image.setup(sprite, stats, shots)


## The player's sheet: row 0 idle, row 1 walk, row 2 dash (sideways, then up or down).
func _animate(delta: float, player: Player) -> void:
	sprite.flip_h = player.global_position.x > global_position.x
	if _dash_left > 0.0:
		var step: int = clampi(int((1.0 - _dash_left / stats.dash_time) * 3.0), 0, 2)
		sprite.frame = (12 if absf(_dash_dir.x) > 0.5 else 15) + step
		return
	var walking: bool = _move.length() > 20.0
	_frame_time += delta / (0.08 if walking else 0.3)
	sprite.frame = (6 if walking else 0) + int(_frame_time) % 6
