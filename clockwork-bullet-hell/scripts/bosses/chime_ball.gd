class_name ChimeBall
extends CharacterBody2D
## A falcon ball the Elephant Clock threw into the room. It rolls on, bounces off walls and
## water, hurts the player it rolls into, and rings with every chime of the clock (`ring()`,
## warned by its glow). Player bullets break it after `hp` damage. It isn't in the group
## `enemies`: the room only waits for the boss. Numbers: BossPhase "Chime balls".

const TOUCH_DISTANCE: float = 14.0
const ROLL_FPS: float = 0.12  # frames per px rolled
const FLASH_TIME: float = 0.07

var hp: int = 8
var _velocity: Vector2 = Vector2.ZERO
var _rolled: float = 0.0
var _flash: float = 0.0

@onready var _sprite: Sprite2D = $Sprite
@onready var _glow: Sprite2D = $Glow


func launch(from: Vector2, direction: Vector2, speed: float, health: int) -> void:
	global_position = from
	_velocity = direction * speed
	hp = health


func _physics_process(delta: float) -> void:
	delta *= TimeWarp.enemy_scale()
	var motion: Vector2 = _velocity * delta
	var hit := move_and_collide(motion)
	if hit:
		_velocity = _velocity.bounce(hit.get_normal())
	_rolled += motion.length() * ROLL_FPS
	_sprite.frame = int(_rolled) % _sprite.hframes
	var player := get_tree().get_first_node_in_group("player") as Player
	if player and player.visible and global_position.distance_to(player.global_position) < TOUCH_DISTANCE:
		if player.take_hit(1):
			_velocity = player.global_position.direction_to(global_position) * _velocity.length()


func _process(delta: float) -> void:
	_flash = maxf(_flash - delta, 0.0)
	_sprite.modulate = Fx.hit_flash_color() if _flash > 0.0 else Color.WHITE


## Called by player bullets.
func take_hit(amount: int) -> bool:
	if hp <= 0:
		return false
	hp -= amount
	_flash = FLASH_TIME
	AudioManager.play(&"hit_enemy")
	if hp <= 0:
		burst()
	return true


## Glows with the boss's warning, `share` 0 to 1.
func warn(share: float) -> void:
	_glow.modulate.a = share


## One ring of bullets, shot through the boss's emitter (so with its attack's numbers).
func ring(emitter: BulletEmitter, count: int, speed: float) -> void:
	var start: float = randf() * TAU
	for i in count:
		emitter.fire(start + TAU * i / count, global_position, speed)


func burst() -> void:
	hp = 0
	Fx.spawn(self, Fx.DEATH_PUFF, global_position)
	queue_free()
