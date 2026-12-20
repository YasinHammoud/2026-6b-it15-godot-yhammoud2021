class_name DrumMajor
extends TimedEnemy
## Drum Major: a marching war drum. Every beat sends out a ring of `ring_count` slow bullets,
## turned half a gap each time; its sticks go up as the warning. Enemies within
## `boost_radius` (the placed Reach ring) wait `boost_rate` times faster between their attacks; their warnings keep their full length.
## Drums don't hurry each other, and two don't add up.

var _angle: float = 0.0
var _pulse: float = 0.0

@onready var _reach: Sprite2D = $Reach
@onready var _sticks: Sprite2D = $Sticks


func _ready() -> void:
	super()
	_angle = randf() * TAU
	_reach.scale = Vector2.ONE * data.boost_radius * 2.0 / _reach.texture.get_width()


func _move(player: Node2D) -> Vector2:
	return _steer(player) if phase == Phase.WAIT else Vector2.ZERO


func _on_attack() -> void:
	_pulse = 1.0
	AudioManager.play(&"note_drum", -8.0)
	for i in data.attack.ring_count:
		emitter.fire(_angle + TAU * i / data.attack.ring_count)
	_angle += PI / maxi(data.attack.ring_count, 1)


func _update(delta: float, _player: Node2D) -> void:
	_pulse = maxf(_pulse - delta * 3.0, 0.0)
	_body.scale = Vector2(1.0 + 0.12 * _pulse, 1.0 + 0.15 * windup_progress() - 0.12 * _pulse)
	_sticks.frame = 1 if phase == Phase.WINDUP else 0
	_sticks.scale = _body.scale
	_reach.modulate.a = 0.35 + 0.5 * _pulse
	for enemy in get_tree().get_nodes_in_group(&"enemies"):
		if enemy is TimedEnemy and not enemy is DrumMajor \
				and global_position.distance_to(enemy.global_position) <= data.boost_radius:
			(enemy as TimedEnemy).hurry(data.boost_rate)
