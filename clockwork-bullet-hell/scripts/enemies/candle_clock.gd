class_name CandleClock
extends TimedEnemy
## Candle Clock, after al-Jazari: it never moves and fires aimed fans. From the first time it
## sees the player its candle burns down in `burn_time` s, and the pause between two fans
## shrinks from `cooldown` to `burnt_cooldown`. The warning before a fan stays the same.
## The Body sheet's rows are the candle's height: new, then shorter and shorter; its columns
## are the flickering flame.
## Overwound: it burns down twice as fast, and a second fan follows where you are heading.

const FLICKER: float = 7.0

var _burnt: float = 0.0
var _lit: bool = false
var _time: float = 0.0
var _second_left: float = 0.0


func _on_wait() -> void:
	if _lit:
		_timer = lerpf(data.cooldown, data.burnt_cooldown, _burnt)


func _on_attack() -> void:
	emitter.perform(BulletEmitter.Pattern.FAN)
	if overwound:
		_second_left = OverwindData.shared().second_fan_delay


func _update(delta: float, player: Node2D) -> void:
	_lit = _lit or can_see_player()
	if _lit:
		_burnt = minf(_burnt + delta * (OverwindData.shared().burn_speed if overwound else 1.0) / data.burn_time, 1.0)
	var glow: float = windup_progress()
	if _second_left > 0.0:
		glow = 1.0 - _second_left / OverwindData.shared().second_fan_delay
		_second_left -= delta
		if _second_left <= 0.0:
			emitter.fire_fan(_heading_angle(player))
	var sprite := _body as Sprite2D
	_time += delta
	sprite.frame_coords = Vector2i(int(_time * FLICKER) % sprite.hframes, mini(int(_burnt * sprite.vframes), sprite.vframes - 1))
	sprite.self_modulate = Color.WHITE.lerp(Color(1.5, 1.35, 1.1), glow)


## Where the player will be when a bullet gets there, if they keep going.
func _heading_angle(player: Node2D) -> float:
	var flight: float = global_position.distance_to(player.global_position) / data.attack.bullet_speed
	var way: Vector2 = (player as CharacterBody2D).velocity if player is CharacterBody2D else Vector2.ZERO
	return global_position.angle_to_point(player.global_position + way * flight)
