class_name CandleClock
extends TimedEnemy
## Candle Clock, after al-Jazari: it never moves and fires aimed fans. From the first time it
## sees the player its candle burns down in `burn_time` s, and the pause between two fans
## shrinks from `cooldown` to `burnt_cooldown`. The warning before a fan stays the same.
## The Body sheet's rows are the candle's height: new, then shorter and shorter; its columns
## are the flickering flame.

const FLICKER: float = 7.0

var _burnt: float = 0.0
var _lit: bool = false
var _time: float = 0.0


func _on_wait() -> void:
	if _lit:
		_timer = lerpf(data.cooldown, data.burnt_cooldown, _burnt)


func _on_attack() -> void:
	emitter.perform(BulletEmitter.Pattern.FAN)


func _update(delta: float, _player: Node2D) -> void:
	_lit = _lit or can_see_player()
	if _lit:
		_burnt = minf(_burnt + delta / data.burn_time, 1.0)
	var sprite := _body as Sprite2D
	_time += delta
	sprite.frame_coords = Vector2i(int(_time * FLICKER) % sprite.hframes, mini(int(_burnt * sprite.vframes), sprite.vframes - 1))
	sprite.self_modulate = Color.WHITE.lerp(Color(1.5, 1.35, 1.1), windup_progress())
