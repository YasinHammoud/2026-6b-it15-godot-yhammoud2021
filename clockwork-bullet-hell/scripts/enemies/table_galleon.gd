class_name TableGalleon
extends TimedEnemy
## Table Galleon: Schlottheim's golden table ship. It rolls through the room in slow curves
## and never cares where the player is. The guns of one side run out (the warning), then fire
## one after another from bow to stern, straight out from the hull, while it rolls on. Then it
## curves away and fires the other side. No gun points ahead or back, so bow and stern are safe.

## How fast it curves (radians per second), and how fast away from something in its way.
const CURVE: float = 0.85
const AVOID: float = 1.7
## It looks this far ahead for walls, cover and water, px.
const LOOK: float = 46.0
## Bullets start this far from the keel; the middle gun sits a little behind the middle.
const MUZZLE: float = 11.0
const MIDDLE_GUN: float = -1.5
## It rolls slower while the guns are out.
const FIRING_PACE: float = 0.6

## 1 = starboard (right of where it goes), -1 = port.
var side: int = 1
var _heading: float = 0.0
var _curve: float = 1.0
var _avoiding: bool = false
var _shots_left: int = 0
var _shot_timer: float = 0.0


func _ready() -> void:
	side = 1 if randf() < 0.5 else -1
	_curve = 1.0 if randf() < 0.5 else -1.0
	_heading = randf() * TAU
	super()


func _on_windup() -> void:
	AudioManager.play(&"gear_click")


func _on_attack() -> void:
	_shots_left = data.attack.repeat_count
	_shot_timer = 0.0


## After a broadside it shows the other side and curves the other way.
func _on_wait() -> void:
	if _timer == data.cooldown:  # not at the start, where the wait is shorter
		side = -side
		if not _avoiding:
			_curve = -_curve


func _move(_player: Node2D) -> Vector2:
	var pace: float = 1.0 if phase == Phase.WAIT else FIRING_PACE
	return Vector2.from_angle(_heading) * data.move_speed * pace


func _update(delta: float, _player: Node2D) -> void:
	_steer_ship(delta)
	while _shots_left > 0 and _shot_timer <= 0.0:
		_shot_timer += data.attack.repeat_interval
		_shots_left -= 1
		_fire_gun(_shots_left)
	_shot_timer -= delta


## Curves gently, straight while the guns are out, and turns off what is in its way. It picks
## the freer side once and keeps turning that way until the way is free, so no corner holds it.
func _steer_ship(delta: float) -> void:
	var ahead: float = _brain.free_way(_heading, LOOK)
	var left: float = _brain.free_way(_heading - 0.5, LOOK)
	var right: float = _brain.free_way(_heading + 0.5, LOOK)
	var touching: bool = _pushes_against_something()
	if touching or minf(ahead, minf(left, right)) < LOOK:
		if not _avoiding and absf(left - right) > 4.0:
			_curve = signf(right - left)
		_avoiding = true
		if touching or phase == Phase.WAIT or ahead < LOOK * 0.5:
			_heading += _curve * AVOID * delta
	else:
		_avoiding = false
		if phase == Phase.WAIT:
			_heading += _curve * CURVE * delta
	_body.rotation = _heading


## True when it touches something it is heading into: a corner the look ahead missed, or the player.
func _pushes_against_something() -> bool:
	for i in get_slide_collision_count():
		if get_slide_collision(i).get_normal().dot(Vector2.from_angle(_heading)) < -0.1:
			return true
	return false


## `gun` counts from the stern (0), so they fire from the bow backwards.
func _fire_gun(gun: int) -> void:
	var forward := Vector2.from_angle(_heading)
	var out: Vector2 = forward.rotated(PI / 2.0 * side)
	var along: float = (gun - (data.attack.repeat_count - 1) / 2.0) * data.attack.row_spacing + MIDDLE_GUN
	var from: Vector2 = global_position + forward * along + out * MUZZLE
	emitter.fire(out.angle(), from)
	Fx.spawn(self, Fx.DASH_DUST, from + out * 3.0)
	AudioManager.play(&"note_drum", -10.0)


func _animation() -> StringName:
	if phase == Phase.WAIT:
		return super()
	return &"starboard" if side > 0 else &"port"


## The whole ship turns instead.
func _faces_left(_now: bool) -> bool:
	return false
