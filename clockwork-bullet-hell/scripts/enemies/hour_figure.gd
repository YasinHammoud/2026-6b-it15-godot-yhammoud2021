class_name HourFigure
extends TimedEnemy
## Hour Figure: a door of al-Jazari's castle clock. It opens on the room's shared TowerClock
## (every `beat_interval` beats), so every figure in a room steps out together. Then it
## strikes the hours: `ring_count` bullets clockwise from twelve, `repeat_count` times round,
## every other round half an hour on. Behind its closed door bullets pass through it.

var _last_strike: int = 0
var _shots_left: int = 0
var _shot: int = 0
var _shot_timer: float = 0.0

@onready var _figure: Sprite2D = $Figure


func _ready() -> void:
	super()
	_last_strike = _strike_index()


## Hidden behind the door: the hit is ignored and the bullet flies on.
func take_hit(amount: int) -> bool:
	if phase == Phase.WAIT:
		return false
	return super(amount)


## Which strike of the clock it is now (goes up by one every `beat_interval` beats).
func _strike_index() -> int:
	return floori(TowerClock.beats() / maxi(data.beat_interval, 1))


## Only on the strike itself. No gap to other enemies: all figures answer the same clock.
func _can_start_attack(player: Node2D) -> bool:
	return _strike_index() != _last_strike and _in_range(player) and can_see_player()


func _on_wait() -> void:
	_figure.visible = false


func _on_windup() -> void:
	_figure.visible = true


func _on_attack() -> void:
	_shot = 0
	_shot_timer = 0.0
	_shots_left = data.attack.ring_count * data.attack.repeat_count


func _update(delta: float, _player: Node2D) -> void:
	_last_strike = _strike_index()
	_figure.scale = Vector2.ONE * (0.6 + 0.4 * windup_progress() if phase == Phase.WINDUP else 1.0)
	_figure.modulate = _body.modulate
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