class_name CopyGun
extends Node2D
## The gun of the Master's Watch copy: the one the player carries, with its own magazine.
## Its shots are player bullets that never wind the spring. It keeps its Encore notes
## apart, so the player's reload doesn't send them off.

var stats: CopyStats
var data: GunData

var _ammo: int = 0
var _cooldown: float = 0.0
var _reload_left: float = 0.0
## Untyped: a note may have been freed since.
var _notes: Array = []

@onready var _sprite: Sprite2D = $Sprite
@onready var _muzzle: Marker2D = $Muzzle


func equip(gun: GunData) -> void:
	data = gun
	_ammo = data.magazine_size
	if data.sprite:
		_sprite.texture = data.sprite


func aim_at(point: Vector2) -> void:
	look_at(point)
	scale.y = -1.0 if absf(wrapf(rotation, -PI, PI)) > PI / 2.0 else 1.0


func tick(delta: float, target: Node2D, may_fire: bool) -> void:
	_cooldown -= delta
	if _reload_left > 0.0:
		_reload_left -= delta
		if _reload_left <= 0.0:
			_ammo = data.magazine_size
		return
	if may_fire and _cooldown <= 0.0:
		_shoot(target)


func _shoot(target: Node2D) -> void:
	_cooldown = data.fire_interval / stats.fire_rate
	var from: Vector2 = _muzzle.global_position
	var way: Vector2 = global_position.direction_to(_aim_point(target, from))
	var spread: float = deg_to_rad(randf_range(-stats.spread_degrees, stats.spread_degrees))
	var bullet: Bullet = data.bullet_scene.instantiate()
	bullet.setup(from, way.rotated(spread) * data.bullet_speed, data.damage)
	bullet.pierce = data.pierce
	bullet.winds_watch = false
	if bullet is PlayerNote:
		bullet.remove_from_group(PlayerNote.GROUP)
		(bullet as PlayerNote).hang_distance = data.hang_distance * randf_range(0.7, 1.3)
		_notes.append(bullet)
	get_tree().current_scene.add_child(bullet)
	AudioManager.play(&"shoot", -10.0)
	if data.magazine_size <= 0:
		return
	_ammo -= 1
	if _ammo <= 0:
		_reload_left = data.reload_time
		release_notes(target)


func _aim_point(target: Node2D, from: Vector2) -> Vector2:
	var at: Vector2 = target.global_position
	if target is CharacterBody2D:
		var flight: float = from.distance_to(at) / maxf(data.bullet_speed, 1.0)
		at += (target as CharacterBody2D).velocity * flight * randf_range(stats.lead.x, stats.lead.y)
	return at


## Its encore: the hanging notes fly at `target`, or straight on without one.
func release_notes(target: Node2D) -> void:
	for note in _notes:
		if is_instance_valid(note):
			var ahead: Vector2 = note.global_position + Vector2.from_angle(note.rotation) * 20.0
			note.release(target.global_position if target else ahead, data.encore_speed)
	_notes.clear()
