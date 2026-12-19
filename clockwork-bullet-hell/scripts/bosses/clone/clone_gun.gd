class_name CloneGun
extends Node2D
## The clone's copy of the gun the player carries: same magazine, reload and rhythm, with
## red bullets. Fires in bursts that lead the player, aim straight at them, or aim at the
## side they like to dash to. Encore notes hang and then all fly at the player.

enum Aim { LEAD, STRAIGHT, HABIT }

const BULLET: PackedScene = preload("res://scenes/bullets/enemy_bullet.tscn")
const BOLT: PackedScene = preload("res://scenes/bullets/ballista_bolt.tscn")
const NOTE: PackedScene = preload("res://scenes/bullets/enemy_note.tscn")
## How far to the side a HABIT burst aims, about a dash.
const DASH_OFFSET: float = 48.0
## Warning before its hanging notes fly.
const NOTE_WARNING: float = 0.5

var stats: CloneStats
var data: GunData
var style: CloneStyle = CloneStyle.new()
var charged: int = 0

var _ammo: int = 0
var _reload_left: float = 0.0
var _cooldown: float = 0.0
var _burst_left: int = 0
var _aim: Aim = Aim.LEAD
## Encore: its notes and the px each still flies before it hangs.
var _notes: Array[Bullet] = []
var _note_paths: Array[float] = []
var _notes_wait: float = 0.0

@onready var _sprite: Sprite2D = $Sprite
@onready var _muzzle: Marker2D = $Muzzle


func equip(gun: GunData) -> void:
	data = gun
	_ammo = data.magazine_size
	style = stats.styles.get(data, style)
	if data.sprite:
		_sprite.texture = data.sprite


func is_reloading() -> bool:
	return _reload_left > 0.0


## True in the middle of a burst: it walks slower then, the moment to hit it.
func is_bursting() -> bool:
	return _burst_left > 0 and not is_reloading()


func look(player: Player) -> void:
	look_at(player.global_position)
	scale.y = -1.0 if absf(wrapf(rotation, -PI, PI)) > PI / 2.0 else 1.0


## `may_fire` is false while the player is out of sight or it winds its watch.
func tick(delta: float, player: Player, brain: CloneBrain, may_fire: bool) -> void:
	_move_notes(delta, player)
	_cooldown -= delta
	if is_reloading():
		_reload_left -= delta
		if not is_reloading():
			_ammo = data.magazine_size
		return
	if not may_fire or _cooldown > 0.0:
		return
	if _burst_left <= 0:
		_start_burst(brain)
	_shoot(player, brain)


func _start_burst(brain: CloneBrain) -> void:
	_burst_left = randi_range(style.burst_shots.x, style.burst_shots.y)
	var roll: float = randf()
	_aim = Aim.LEAD if roll < style.lead_chance else Aim.STRAIGHT
	if roll > (1.0 + style.lead_chance) / 2.0 and absf(brain.habit()) > 0.3:
		_aim = Aim.HABIT


func _shoot(player: Player, brain: CloneBrain) -> void:
	_burst_left -= 1
	_ammo -= 1
	_cooldown = data.fire_interval * stats.interval_scale
	if _burst_left <= 0:
		_cooldown += style.burst_pause
	var speed: float = data.bullet_speed * stats.shot_speed
	var from: Vector2 = _muzzle.global_position
	var target: Vector2 = _target(player, brain, from.distance_to(player.global_position) / speed)
	var spread: float = deg_to_rad(randf_range(-stats.spread_degrees, stats.spread_degrees))
	var flight: Vector2 = global_position.direction_to(target).rotated(spread) * speed
	var scene: PackedScene = NOTE if data.hang_distance > 0.0 else (BOLT if data.pierce else BULLET)
	var bullet := spawn(self, scene, from, flight)
	if charged > 0:
		charged -= 1
		bullet.damage = 2
		bullet.velocity *= 1.2
		bullet.scale *= 1.8
	if data.hang_distance > 0.0:
		_notes.append(bullet)
		_note_paths.append(data.hang_distance * randf_range(0.7, 1.3))
	AudioManager.play(&"shoot", -8.0)
	if _ammo <= 0:
		_reload_left = data.reload_time
		_burst_left = 0
		_notes_wait = NOTE_WARNING if not _notes.is_empty() else 0.0


func _target(player: Player, brain: CloneBrain, flight_time: float) -> Vector2:
	var at: Vector2 = player.global_position
	match _aim:
		Aim.LEAD:
			return at + player.velocity.limit_length(player.stats.move_speed) * flight_time
		Aim.HABIT:
			return at + global_position.direction_to(at).orthogonal() * signf(brain.habit()) * DASH_OFFSET
	return at


func _move_notes(delta: float, player: Player) -> void:
	for i in range(_notes.size() - 1, -1, -1):
		if not is_instance_valid(_notes[i]):
			_notes.remove_at(i)
			_note_paths.remove_at(i)
			continue
		_note_paths[i] -= _notes[i].velocity.length() * delta
		if _note_paths[i] <= 0.0:
			_notes[i].velocity = Vector2.ZERO
	if _notes_wait <= 0.0:
		return
	_notes_wait -= delta
	NoteBullet.glow = 1.0 - clampf(_notes_wait / NOTE_WARNING, 0.0, 1.0)
	if _notes_wait > 0.0:
		return
	NoteBullet.glow = 0.0
	for bullet: Bullet in _notes:
		var way: Vector2 = bullet.global_position.direction_to(player.global_position)
		bullet.setup(bullet.global_position, way * data.encore_speed * stats.shot_speed, bullet.damage)
	_notes.clear()
	_note_paths.clear()
	AudioManager.play(&"note_harp", -4.0)


func _exit_tree() -> void:
	NoteBullet.end_song()


## Puts one of its bullets into the room.
static func spawn(by: Node, scene: PackedScene, from: Vector2, flight: Vector2) -> Bullet:
	var bullet: Bullet = scene.instantiate()
	bullet.setup(from, flight, 1)
	by.get_tree().current_scene.add_child(bullet)
	return bullet
