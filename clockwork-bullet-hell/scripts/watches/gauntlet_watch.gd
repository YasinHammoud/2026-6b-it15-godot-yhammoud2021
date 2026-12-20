extends WatchAbility
## Gauntlet Watch: the player lunges where they aim with the Knight's blade held out
## (Player.lunge), untouchable. Enemy bullets near the path are cut, every enemy on it is hit
## once. WatchData: `radius` = reach in px (fittings stretch it, at most `MAX_STRETCH` times),
## `duration` = seconds the lunge takes, `strength` = damage (times the fittings' power).

const MAX_STRETCH: float = 1.3
## Still untouchable this long after landing.
const SAFE_AFTER: float = 0.15
const FADE: float = 0.2

## Bullets this close to the path are cut; enemies count their own size on top.
@export var cut_width: float = 14.0
@export var enemy_reach: float = 10.0
@export var cut_effect: PackedScene

var _user: Player
var _dir: Vector2 = Vector2.RIGHT
var _from: Vector2
var _last: Vector2
var _damage: int = 0
var _left: float = 0.0
var _fade: float = FADE
var _hit: Array[Node] = []

@onready var _blade: Sprite2D = $Blade
@onready var _streak: Sprite2D = $Streak


func activate(data: WatchData, user: Node2D) -> void:
	_user = user as Player
	if _user == null:
		queue_free()
		return
	var to_aim: Vector2 = _user.aim.point() - _user.global_position
	if to_aim.length() > 1.0:
		_dir = to_aim.normalized()
	var reach: float = data.radius * minf(strength, MAX_STRETCH)
	_left = maxf(data.duration, 0.05)
	_damage = maxi(roundi(data.strength * strength), 1)
	_from = _user.global_position
	_last = _from
	global_position = _from
	_streak.rotation = _dir.angle()
	_blade.rotation = _dir.angle()
	_blade.flip_v = _dir.x < 0.0  # the fist stays on top
	_user.lunge(_dir * reach / _left, _left, SAFE_AFTER)
	AudioManager.play(&"sword_thrust")


func _physics_process(delta: float) -> void:
	if not is_instance_valid(_user):
		queue_free()
		return
	var now: Vector2 = _user.global_position
	_cut(_last, now)
	_last = now
	_streak.region_rect.size.x = maxf(_from.distance_to(now), 1.0)
	if _left > 0.0:
		_left -= delta
		_blade.global_position = now + _dir * 10.0
		return
	_blade.hide()
	_fade -= delta
	_streak.modulate.a = clampf(_fade / FADE, 0.0, 1.0)
	if _fade <= 0.0:
		queue_free()


func _cut(a: Vector2, b: Vector2) -> void:
	for bullet: Node2D in get_tree().get_nodes_in_group(&"enemy_bullets"):
		if not bullet.is_queued_for_deletion() and _near(bullet.global_position, a, b) <= cut_width:
			_show_cut(bullet.global_position)
			bullet.queue_free()
	if _left <= 0.0:
		return  # landed: the blade is down
	for enemy: Node in get_tree().get_nodes_in_group(&"enemies"):
		if enemy in _hit or not enemy.has_method(&"take_hit"):
			continue
		if _near((enemy as Node2D).global_position, a, b) <= cut_width + enemy_reach:
			_hit.append(enemy)
			enemy.take_hit(_damage)
			_show_cut((enemy as Node2D).global_position)


func _near(point: Vector2, a: Vector2, b: Vector2) -> float:
	return point.distance_to(Geometry2D.get_closest_point_to_segment(point, a, b))


func _show_cut(at: Vector2) -> void:
	if cut_effect == null:
		return
	var effect: Node2D = cut_effect.instantiate()
	effect.global_position = at
	effect.rotation = _dir.angle()
	get_tree().current_scene.add_child(effect)
