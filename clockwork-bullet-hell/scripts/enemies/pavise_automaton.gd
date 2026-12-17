class_name PaviseAutomaton
extends TimedEnemy
## Pavise Automaton: walks behind a tall pavise shield that turns towards the player
## (`shield_turn_speed`) and blocks player bullets coming in from its front
## (`shield_arc_degrees`, see `blocks_bullet`). To fire it plants the shield: the shield
## stops turning for the wind-up and the volleys, and it fires `repeat_count` aimed fans
## over the top. Get round its side while it is planted.
## Kept simple on purpose: no melee and no turning guard while attacking (the Mechanical
## Knight boss owns those).

var _fans_left: int = 0
var _fan_timer: float = 0.0
var _block_flash: float = 0.0

@onready var _shield: Sprite2D = $Shield


func _move(player: Node2D) -> Vector2:
	return _steer(player) if phase == Phase.WAIT else Vector2.ZERO


func _on_attack() -> void:
	_fans_left = data.attack.repeat_count
	_fan_timer = 0.0


func _update(delta: float, player: Node2D) -> void:
	if phase == Phase.WAIT:
		var target: float = global_position.angle_to_point(player.global_position)
		_shield.rotation = rotate_toward(_shield.rotation, target, data.shield_turn_speed * delta)
	_body.scale = Vector2(1.0, 1.0 - 0.12 * windup_progress())  # crouches as it plants
	_block_flash = maxf(_block_flash - delta, 0.0)
	_shield.modulate = Fx.hit_flash_color() if _block_flash > 0.0 else Color.WHITE
	if _fans_left <= 0:
		return
	_fan_timer -= delta
	while _fan_timer <= 0.0 and _fans_left > 0:
		_fan_timer += data.attack.repeat_interval
		emitter.perform(BulletEmitter.Pattern.FAN)
		_fans_left -= 1


## Called by a player bullet before it hits: true (and the bullet is gone) when it
## comes in from the shield's side.
func blocks_bullet(bullet: Bullet) -> bool:
	if bullet.velocity == Vector2.ZERO:
		return false
	var facing: Vector2 = Vector2.RIGHT.rotated(_shield.rotation)
	var incoming: Vector2 = -bullet.velocity.normalized()
	if incoming.dot(facing) < cos(deg_to_rad(data.shield_arc_degrees) / 2.0):
		return false
	_block_flash = 0.08
	AudioManager.play(&"shield_block")
	return true
