extends WatchAbility
## Floodgate: a wave rolls out from the player where they aim until it meets a wall. It washes
## away every enemy bullet it meets and carries normal enemies along with it for `CARRY` px,
## hurting them; one carried into a wall is hurt again. Bosses are hurt more but not moved.
## WatchData: `radius` = the wave's width and `strength` = damage (both times the fittings'
## power), `charges` = speed in px/s.

const CARRY: float = 80.0
const BOSS_SHARE: float = 2.5
const DEPTH: float = 22.0  # the wave's thickness, front to back
const FADE: float = 0.3
const WORLD_LAYER: int = 1
const LIFE: float = 3.0

@export var enemy_size: float = 10.0
@export var splash_effect: PackedScene

var _dir: Vector2 = Vector2.RIGHT
var _speed: float = 260.0
var _half: float = 48.0
var _damage: int = 8
var _carried: Dictionary = {}  # enemy -> px still to carry
var _done: Array[Node] = []
var _fade: float = -1.0
var _life: float = LIFE

@onready var _wave: Sprite2D = $Wave


func activate(data: WatchData, user: Node2D) -> void:
	if user is Player:
		var to_aim: Vector2 = (user as Player).aim.point() - user.global_position
		if to_aim.length() > 1.0:
			_dir = to_aim.normalized()
	rotation = _dir.angle()
	_speed = float(data.charges)
	_half = data.radius * strength / 2.0
	_wave.scale.y = strength
	_damage = maxi(roundi(data.strength * strength), 1)
	AudioManager.play(&"wheel_wave")


func _physics_process(delta: float) -> void:
	if _fade >= 0.0:
		_fade += delta
		modulate.a = 1.0 - clampf(_fade / FADE, 0.0, 1.0)
		if _fade >= FADE:
			queue_free()
		return
	_life -= delta
	_wave.frame = int((LIFE - _life) * 8.0) % _wave.hframes
	var step: Vector2 = _dir * _speed * delta
	var query := PhysicsRayQueryParameters2D.create(global_position, global_position + step + _dir * 4.0, WORLD_LAYER)
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty() or _life <= 0.0:
		_break()
		return
	global_position += step
	_wash_bullets()
	_carry_enemies(step)


func _wash_bullets() -> void:
	for bullet: Node2D in get_tree().get_nodes_in_group(&"enemy_bullets"):
		if not bullet.is_queued_for_deletion() and _under(bullet.global_position, 4.0):
			bullet.queue_free()


func _carry_enemies(step: Vector2) -> void:
	for enemy: Node in get_tree().get_nodes_in_group(&"enemies"):
		if enemy in _done or not enemy.has_method(&"take_hit") or not _under((enemy as Node2D).global_position, enemy_size):
			continue
		_done.append(enemy)
		if enemy is Boss:
			enemy.take_hit(roundi(_damage * BOSS_SHARE))
		else:
			enemy.take_hit(_damage)
			if enemy is CharacterBody2D:
				_carried[enemy] = CARRY
	# No type here: one that died since the last step is already freed, and a typed loop fails on it.
	for enemy in _carried.keys():
		if not is_instance_valid(enemy) or _carried[enemy] <= 0.0:
			_carried.erase(enemy)
			continue
		var body := enemy as CharacterBody2D
		_carried[enemy] -= step.length()
		if body.move_and_collide(step) != null:
			body.take_hit(_damage)  # thrown against the wall
			_carried.erase(enemy)


## Is a point (with some size) inside the wave? Local x runs forward, y across.
func _under(point: Vector2, size: float) -> bool:
	var at: Vector2 = to_local(point)
	return at.x <= size and at.x >= -DEPTH - size and absf(at.y) <= _half + size


## Meets a wall: one last wash, then it breaks into foam.
func _break() -> void:
	_wash_bullets()
	_fade = 0.0
	if splash_effect:
		for y in [-_half / 2.0, 0.0, _half / 2.0]:
			var effect: Node2D = splash_effect.instantiate()
			effect.global_position = to_global(Vector2(0, y))
			get_tree().current_scene.add_child.call_deferred(effect)
