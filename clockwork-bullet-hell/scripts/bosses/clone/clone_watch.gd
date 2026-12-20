class_name CloneWatch
extends Node2D
## The clone's watches: a copy of the one the player wears, and from half health a second,
## borrowed one. The icon over its head warns before each use. Every watch does to the
## player what it would do to the enemies.

## The Master's Watch: the clone calls nobody, it only leaves an afterimage.
signal split
## The Gauntlet Watch: the clone lunges at the player.
signal lunge(direction: Vector2)

const POOL: Array[WatchData] = [
	preload("res://data/watches/pocket_bellows.tres"), preload("res://data/watches/tempo_regulator.tres"),
	preload("res://data/watches/gearheart.tres"), preload("res://data/watches/mainspring_heart.tres"),
	preload("res://data/watches/vitruvian_gyro.tres"), preload("res://data/watches/castle_chime.tres"),
	preload("res://data/watches/orrery.tres"), preload("res://data/watches/gauntlet_watch.tres"),
	preload("res://data/watches/runaway_gear.tres"), preload("res://data/watches/drafting_watch.tres"),
	preload("res://data/watches/floodgate.tres")]
const LUNGE_FROM: float = 140.0
const SLOWED: StringName = &"clone_slowed"

@export var wave_textures: Dictionary[StringName, Texture2D] = {}

var stats: CloneStats
var watches: Array[WatchData] = []

var _gun: CloneGun
var _next: int = 0
var _wait: float = 0.0
var _windup: float = 0.0
var _slow_left: float = 0.0
var _drone_left: float = 0.0
var _drone_shot: float = 0.0
var _drone_angle: float = 0.0

@onready var _icon: Sprite2D = $Icon
@onready var _wave: Sprite2D = $Wave
@onready var _drone: Sprite2D = $Drone
@onready var _tricks: CloneTricks = $Tricks


func wear(watch: WatchData, gun: CloneGun) -> void:
	_gun = gun
	_tricks.stats = stats
	watches = [watch]
	_wait = stats.watch_first


## A second watch the player isn't wearing, used next.
func borrow() -> void:
	watches.append(POOL.filter(func(w: WatchData) -> bool: return w not in watches).pick_random())
	_next = watches.size() - 1
	_windup = 0.0
	_icon.hide()
	_wait = 1.0


func is_winding() -> bool:
	return _windup > 0.0


func tick(delta: float, player: Player) -> void:
	_slow_bullets(delta)
	_fly_drone(delta, player)
	_tricks.tick(delta, player)
	if watches.is_empty():
		return
	var watch: WatchData = watches[_next % watches.size()]
	if is_winding():
		_windup -= delta
		_icon.scale = Vector2.ONE * (1.0 + 0.5 * (1.0 - _windup / stats.watch_windup))
		if not is_winding():
			_icon.hide()
			_use(watch, player)
			_next += 1
			_wait = stats.watch_every.x if watches.size() == 1 else stats.watch_every.y
		return
	_wait -= delta
	if _wait <= 0.0 and (_wait < -stats.watch_patience or _is_good_moment(watch, player)):
		_windup = stats.watch_windup
		_icon.texture = watch.icon
		_icon.show()
		AudioManager.play(&"chime", -10.0)


func _is_good_moment(watch: WatchData, player: Player) -> bool:
	if _kind(watch) in CloneTricks.KINDS:
		return _tricks.is_good_moment(_kind(watch))
	match _kind(watch):
		&"gauntlet_watch":
			return global_position.distance_to(player.global_position) < LUNGE_FROM
		&"pocket_bellows", &"castle_chime":
			return _bullets_within(watch.radius).size() >= 2
		&"gearheart":
			return not _gun.is_reloading()
	return true


func _use(watch: WatchData, player: Player) -> void:
	AudioManager.play(&"watch_ability")
	_show_wave(watch)
	if _kind(watch) in CloneTricks.KINDS:
		_tricks.use(_kind(watch), player)
		return
	match _kind(watch):
		&"gauntlet_watch":
			lunge.emit(global_position.direction_to(player.global_position))
		&"pocket_bellows":
			for b in _bullets_within(watch.radius):
				b.queue_free()
			_ring(stats.ring_shots, stats.ring_speed)
		&"tempo_regulator":
			_slow_left = stats.slow_time
		&"gearheart":
			_gun.charged = stats.charged_shots
		&"mainspring_heart":
			_ring(stats.spring_shots, stats.ring_speed * 1.25)
			_ring(stats.spring_shots, stats.ring_speed * 0.8)
		&"vitruvian_gyro":
			_drone_left = stats.drone_time
		&"castle_chime":
			_turn_bullets(watch.radius, player)
		&"masters_watch":
			split.emit()


func _turn_bullets(radius: float, player: Player) -> void:
	var near := _bullets_within(radius)
	for i in near.size():
		if i < stats.turn_limit:
			var from: Vector2 = near[i].global_position
			CloneGun.spawn(self, CloneGun.BULLET, from, from.direction_to(player.global_position) * stats.ring_speed * 1.2)
		near[i].queue_free()
	if near.size() < 4:
		_ring(stats.ring_shots, stats.ring_speed)  # little to turn: the chime itself rings


func _ring(count: int, speed: float) -> void:
	var start: float = randf() * TAU
	for i in count:
		CloneGun.spawn(self, CloneGun.BULLET, global_position, Vector2.from_angle(start + TAU * i / count) * speed)


func _bullets_within(radius: float) -> Array[Bullet]:
	var near: Array[Bullet] = []
	for b: Bullet in get_tree().get_nodes_in_group(&"player_bullets"):
		if not b.is_queued_for_deletion() and b.global_position.distance_to(global_position) < radius:
			near.append(b)
	return near


## Tempo Regulator: the player's shots crawl, the player doesn't.
func _slow_bullets(delta: float) -> void:
	if _slow_left <= 0.0:
		return
	_slow_left -= delta
	for b: Bullet in get_tree().get_nodes_in_group(&"player_bullets"):
		if _slow_left <= 0.0:
			_release(b)
		elif not b.has_meta(SLOWED):
			b.velocity *= stats.slow_factor
			b.set_meta(SLOWED, b.velocity.length())


func _release(bullet: Bullet) -> void:
	# An Encore note released meanwhile already has its own speed again.
	if bullet.has_meta(SLOWED) and is_equal_approx(bullet.velocity.length(), bullet.get_meta(SLOWED)):
		bullet.velocity /= stats.slow_factor
	bullet.remove_meta(SLOWED)


func _fly_drone(delta: float, player: Player) -> void:
	_drone.visible = _drone_left > 0.0
	if _drone_left <= 0.0:
		return
	_drone_left -= delta
	_drone_angle += delta * 2.6
	_drone.position = Vector2.from_angle(_drone_angle) * 30.0
	_drone.frame = int(_drone_angle * 5.0) % 2
	_drone_shot -= delta
	if _drone_shot <= 0.0:
		_drone_shot = stats.drone_interval
		var from: Vector2 = _drone.global_position
		CloneGun.spawn(self, CloneGun.BULLET, from, from.direction_to(player.global_position) * stats.ring_speed * 1.2)


func _show_wave(watch: WatchData) -> void:
	var texture: Texture2D = wave_textures.get(_kind(watch))
	if texture == null:
		return
	_wave.texture = texture
	_wave.scale = Vector2.ZERO
	_wave.modulate.a = 1.0
	var size: float = maxf(watch.radius, 45.0) * 2.0 / texture.get_width()
	var tween := create_tween().set_parallel()
	tween.tween_property(_wave, ^"scale", Vector2.ONE * minf(size, 3.0), 0.35)
	tween.tween_property(_wave, ^"modulate:a", 0.0, 0.4)


func _kind(watch: WatchData) -> StringName:
	return StringName(watch.resource_path.get_file().get_basename())
