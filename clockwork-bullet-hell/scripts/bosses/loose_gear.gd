class_name LooseGear
extends CharacterBody2D
## One of the three Loose Gears. It rolls straight on and bounces off walls; its eye follows
## the player. The boss (`LooseGears`) says when it seeks another gear, locks or charges.
## A hit on it counts for all three.

enum Step { ROLL, SEEK, LOCKED, REV, CHARGE }

const FLASH_TIME: float = 0.08
## The wheel's picture repeats after a quarter turn.
const QUARTER: float = PI / 2.0
## Extra distance to the player's middle that still counts as a touch.
const TOUCH: float = 5.0

## Reach of its teeth, and how fast it rolls compared to the phase's move_speed.
@export var radius: float = 26.0
@export var pace: float = 1.0
## How far the pupil moves in the hub.
@export var eye_room: float = 4.0

var step: Step = Step.ROLL
var way: Vector2 = Vector2.DOWN
var left: float = 0.0
var _turn: float = 0.0
var _turn_sign: float = 1.0
var _flash: float = 0.0

@onready var _wheel: Sprite2D = $Wheel
@onready var _eye: Sprite2D = $Eye


func _process(delta: float) -> void:
	_flash = maxf(_flash - delta, 0.0)
	_wheel.self_modulate = Fx.hit_flash_color() if _flash > 0.0 else Color.WHITE
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	if player and player.visible:
		look(global_position.direction_to(player.global_position))


## Rolls `distance` px on its way. True if it ran into a wall (and turned round).
func roll(distance: float) -> bool:
	if absf(way.x) > 0.1:
		_turn_sign = signf(way.x)
	spin(_turn_sign * distance / radius)
	var hit := move_and_collide(way * distance)
	if hit == null:
		return false
	way = way.bounce(hit.get_normal())
	return true


func spin(angle: float) -> void:
	_turn = fposmod(_turn + angle, QUARTER)
	_wheel.frame = int(_turn / QUARTER * _wheel.hframes) % _wheel.hframes


func shake(strength: float) -> void:
	_wheel.position = Vector2(randf_range(-strength, strength), randf_range(-strength, strength)).round()


func look(direction: Vector2) -> void:
	_eye.position = (direction * eye_room).round()


func set_step(new_step: Step, time: float = 0.0) -> void:
	step = new_step
	left = time
	_wheel.position = Vector2.ZERO


func touches(other: LooseGear) -> bool:
	return global_position.distance_to(other.global_position) < radius + other.radius - 3.0


func touches_player(player: Node2D) -> bool:
	return global_position.distance_to(player.global_position) < radius + TOUCH


## Where its teeth meet those of `other`.
func contact(other: LooseGear) -> Vector2:
	return global_position + global_position.direction_to(other.global_position) * radius


## Called by player bullets.
func take_hit(amount: int) -> bool:
	var landed: bool = (owner as LooseGears).take_hit(amount)
	if landed:
		_flash = FLASH_TIME
	return landed
