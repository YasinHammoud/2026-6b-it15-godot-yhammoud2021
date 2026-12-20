class_name HalfBuilt
extends CharacterBody2D
## A helper the Toolmaker is still building on one of its plates. Shoot it to pieces before
## `finished`, or it joins the fight. Breaking it gives nothing. It is in the group `enemies`
## so aim assist and homing find it, but the room never waits for it.

signal finished(build: HalfBuilt)

const FLASH_TIME: float = 0.07
## It rattles this long before it is done.
const RATTLE_TIME: float = 0.8

## Which helper it becomes: its row on the sheet and its place in BuildYard.helpers.
var kind: int = 0
var hp: int = 10
var _time: float = 5.0
var _left: float = 5.0
var _flash: float = 0.0

@onready var _sprite: Sprite2D = $Sprite


func start(helper: int, time: float, health: int) -> void:
	kind = helper
	hp = health
	_time = time
	_left = time
	_sprite.frame = kind * _sprite.hframes


func _process(delta: float) -> void:
	_flash = maxf(_flash - delta, 0.0)
	_sprite.modulate = Fx.hit_flash_color() if _flash > 0.0 else Color.WHITE
	if hp <= 0:
		return
	_left -= delta * TimeWarp.enemy_scale()
	var column: int = clampi(int((1.0 - _left / _time) * _sprite.hframes), 0, _sprite.hframes - 1)
	if column != _sprite.frame_coords.x:
		_sprite.frame_coords.x = column
		AudioManager.play(&"gear_click")
		Fx.spawn(self, Fx.DASH_DUST, global_position + Vector2(0, 8))
	_sprite.position.x = (1.0 if fmod(_left, 0.1) > 0.05 else -1.0) if _left < RATTLE_TIME else 0.0
	if _left <= 0.0:
		hp = 0
		finished.emit(self)
		queue_free()


## Called by player bullets.
func take_hit(amount: int) -> bool:
	if hp <= 0:
		return false
	hp -= amount
	_flash = FLASH_TIME
	AudioManager.play(&"hit_enemy")
	if hp <= 0:
		fall_apart()
	return true


func fall_apart() -> void:
	hp = 0
	AudioManager.play(&"enemy_death")
	Fx.spawn(self, Fx.DEATH_PUFF, global_position)
	queue_free()
