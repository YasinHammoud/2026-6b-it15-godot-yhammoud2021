class_name LanternKeeper
extends TimedEnemy
## Lantern Keeper: lamps circle it (the placed sprites under `Lights`). In the wind-up the
## circle widens and spins up, then the lamps fly off one by one as bullets, each aimed from
## where it is at that moment. They are lit again when the next cycle starts.

## Lamp circle: resting and wound-up radius (px) and turning speed (radians per second).
const REST_RADIUS: float = 20.0
const WIDE_RADIUS: float = 32.0
const REST_SPIN: float = 1.2
const FAST_SPIN: float = 4.5

var _angle: float = 0.0
var _radius: float = REST_RADIUS
var _shots_left: int = 0
var _shot_timer: float = 0.0

@onready var _lights: Node2D = $Lights


func _move(player: Node2D) -> Vector2:
	return _steer(player) if phase == Phase.WAIT else Vector2.ZERO


func _on_wait() -> void:
	for light: Sprite2D in _lights.get_children():
		light.visible = true
		light.scale = Vector2.ZERO


func _on_attack() -> void:
	_shots_left = _lights.get_child_count()
	_shot_timer = 0.0


func _update(delta: float, player: Node2D) -> void:
	var wide: bool = phase == Phase.WINDUP or _shots_left > 0
	_radius = move_toward(_radius, WIDE_RADIUS if wide else REST_RADIUS, 30.0 * delta)
	_angle += (FAST_SPIN if wide else REST_SPIN) * delta
	var count: int = _lights.get_child_count()
	for i in count:
		var light := _lights.get_child(i) as Sprite2D
		light.position = Vector2.RIGHT.rotated(_angle + TAU * i / count) * _radius
		light.scale = light.scale.move_toward(Vector2.ONE, 2.5 * delta)
	if _shots_left <= 0:
		return
	_shot_timer -= delta
	while _shot_timer <= 0.0 and _shots_left > 0:
		_shot_timer += data.attack.repeat_interval
		_shots_left -= 1
		var light := _lights.get_child(_shots_left) as Sprite2D
		light.visible = false
		emitter.fire(light.global_position.angle_to_point(player.global_position), light.global_position)