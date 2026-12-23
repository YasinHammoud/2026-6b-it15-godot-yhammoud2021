class_name ScythedChariot
extends TimedEnemy
## Scythed Chariot: a small cart with spinning scythes. It skirmishes, then stops and points
## its Arrow at the player (the aim locks for the last `lock_time`, the arrow blinks), then
## charges in a straight line at `charge_speed` for `charge_time` or until it hits a wall.
## While charging its blades throw a pair of slow bullets to both sides every
## `repeat_interval`, leaving a lane of bullets behind it. No contact damage.

var _dir: Vector2 = Vector2.RIGHT
var _charge_left: float = 0.0
var _shot_timer: float = 0.0

@onready var _arrow: Sprite2D = $Arrow


func _ready() -> void:
	super()
	_arrow.visible = false


func is_charging() -> bool:
	return _charge_left > 0.0


func _move(player: Node2D) -> Vector2:
	if _charge_left > 0.0:
		velocity = _dir * data.charge_speed * TimeWarp.enemy_scale()  # full speed at once
		return _dir * data.charge_speed
	return _steer(player) if phase == Phase.WAIT else Vector2.ZERO


func _on_windup() -> void:
	_arrow.visible = true


func _on_attack() -> void:
	_arrow.visible = false
	_charge_left = data.charge_time
	_shot_timer = 0.0
	AudioManager.play(&"ram")


func _update(delta: float, player: Node2D) -> void:
	if phase == Phase.WINDUP:
		if not is_locked():
			_dir = global_position.direction_to(player.global_position)
		_arrow.rotation = _dir.angle()
		_arrow.modulate.a = 0.4 if is_locked() and fmod(_timer, 0.1) < 0.05 else 1.0
	if _charge_left <= 0.0:
		return
	_charge_left -= delta
	if _hit_wall():
		_charge_left = 0.0
		return
	_shot_timer -= delta
	while _shot_timer <= 0.0:
		_shot_timer += maxf(data.attack.repeat_interval, 0.05)
		emitter.fire(_dir.angle() + PI / 2.0)
		emitter.fire(_dir.angle() - PI / 2.0)


func _hit_wall() -> bool:
	for i in get_slide_collision_count():
		if not get_slide_collision(i).get_collider() is CharacterBody2D:
			return true
	return false
