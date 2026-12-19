class_name CloneDuelist
extends Boss
## PROTOTYPE (test arena only): the duel planned as the final boss's last phase. A copy of
## the player with their gun and watch, and from half health a second, borrowed watch.
## CloneBrain decides, CloneGun and CloneWatch act, every dash leaves a CloneAfterimage.

@export var stats: CloneStats
@export var afterimage_scene: PackedScene

var brain: CloneBrain

var _move: Vector2 = Vector2.ZERO
var _dash_dir: Vector2 = Vector2.ZERO
var _dash_left: float = 0.0
var _iframes: float = 0.0
var _dash_cooldown: float = 0.0
## Seconds before it starts (and after each phase change) without shooting.
var _hold: float = 1.5
var _frame_time: float = 0.0

@onready var gun: CloneGun = $Gun
@onready var watch: CloneWatch = $Watch
@onready var _sprite: Sprite2D = $Body


func _ready() -> void:
	gun.stats = stats
	watch.stats = stats
	brain = CloneBrain.new(self)
	phase_changed.connect(_on_phase_changed)
	super._ready()


func is_reloading() -> bool:
	return gun.is_reloading()


func walk_speed() -> float:
	return stats.move_speed * (gun.style.burst_walk if gun.is_bursting() else 1.0)


func take_hit(amount: int) -> bool:
	return false if _iframes > 0.0 else super.take_hit(amount)


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null or not player.visible:
		return
	if gun.data == null:
		gun.equip(player.gun.data)
		watch.wear(player.watch_slot.watch, gun)
	var warp: float = TimeWarp.enemy_scale()
	delta *= warp
	_iframes -= delta
	_dash_cooldown -= delta
	_dash_left -= delta
	_hold -= delta
	var walk: Vector2 = brain.walk(delta, player)
	if _dash_left > 0.0:
		_move = _dash_dir * stats.dash_speed
	else:
		var speed: float = walk_speed()
		_move = _move.limit_length(stats.move_speed).move_toward(walk * speed, stats.acceleration * delta)
		if _dash_cooldown <= 0.0:
			_try_dash()
	velocity = _move * warp
	move_and_slide()
	gun.look(player)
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
	_iframes = stats.dash_time + stats.dash_iframes_extra
	_dash_cooldown = stats.dash_time + stats.dash_cooldown
	var image: CloneAfterimage = afterimage_scene.instantiate()
	add_sibling(image)
	image.setup(_sprite, stats, stats.image_shots.x if phase_index == 0 else stats.image_shots.y)
	AudioManager.play(&"dash", -5.0)


## The player's sheet: row 0 idle, row 1 walk, row 2 dash (sideways, then up or down).
func _animate(delta: float, player: Player) -> void:
	_sprite.flip_h = player.global_position.x > global_position.x
	if _dash_left > 0.0:
		var step: int = clampi(int((1.0 - _dash_left / stats.dash_time) * 3.0), 0, 2)
		_sprite.frame = (12 if absf(_dash_dir.x) > 0.5 else 15) + step
		return
	var walking: bool = _move.length() > 20.0
	_frame_time += delta / (0.08 if walking else 0.3)
	_sprite.frame = (6 if walking else 0) + int(_frame_time) % 6


func _on_phase_changed(index: int) -> void:
	if index > 0:
		_hold = data.phase_change_pause
		watch.borrow()
