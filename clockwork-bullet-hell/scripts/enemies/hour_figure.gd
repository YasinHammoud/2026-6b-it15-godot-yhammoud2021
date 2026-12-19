class_name HourFigure
extends TimedEnemy
## Hour Figure: a walking clock face. It only moves in steps on the room's shared TowerClock:
## one quick step per beat, then it stands still. Every `beat_interval` beats it raises its
## hammer (wind-up) and strikes the hour: `ring_count` bullets clockwise from twelve,
## `repeat_count` times round, every other round half an hour on. All figures in a room step
## and strike together.

## Share of every beat it spends stepping.
const STEP_SHARE: float = 0.4
## Hammer angles (radians, 0 = upright): carried, raised and struck.
const HAMMER_REST: float = 0.9
const HAMMER_UP: float = -0.5
const HAMMER_DOWN: float = 2.2

var _last_strike: int = 0
var _shots_left: int = 0
var _shot: int = 0
var _shot_timer: float = 0.0

@onready var _hammer: Sprite2D = $Hammer


func _ready() -> void:
	super()
	_last_strike = _strike_index()


## Which strike of the clock it is now (goes up by one every `beat_interval` beats).
func _strike_index() -> int:
	return floori(TowerClock.beats() / maxi(data.beat_interval, 1))


## Only on the strike itself. No gap to other enemies: all figures answer the same clock.
func _can_start_attack(player: Node2D) -> bool:
	return _strike_index() != _last_strike and _in_range(player) and can_see_player()


## One step at the start of every beat; it never moves while it strikes.
func _move(player: Node2D) -> Vector2:
	var stepping: bool = fposmod(TowerClock.beats(), 1.0) < STEP_SHARE
	return _steer(player) if phase == Phase.WAIT and stepping else Vector2.ZERO


func _on_attack() -> void:
	_shot = 0
	_shot_timer = 0.0
	_shots_left = data.attack.ring_count * data.attack.repeat_count


func _update(delta: float, _player: Node2D) -> void:
	_last_strike = _strike_index()
	_hammer.modulate = _body.modulate
	if phase == Phase.WINDUP:
		_hammer.rotation = lerpf(HAMMER_REST, HAMMER_UP, windup_progress())
	else:
		var target: float = HAMMER_DOWN if _shots_left > 0 else HAMMER_REST
		_hammer.rotation = rotate_toward(_hammer.rotation, target, 25.0 * delta)
	if _shots_left <= 0:
		return
	var hours: int = maxi(data.attack.ring_count, 1)
	_shot_timer -= delta
	while _shot_timer <= 0.0 and _shots_left > 0:
		_shot_timer += data.attack.repeat_interval
		var half_hour: float = 0.5 * ((_shot / hours) % 2)
		emitter.fire(-PI / 2.0 + TAU * (_shot + half_hour) / hours)
		_shot += 1
		_shots_left -= 1