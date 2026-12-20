class_name KnightCart
extends Node2D
## The Mechanical Knight's self-propelled cart. It stands in the room from the start, as cover
## (`Block`), until the knight climbs on; then it drives under it.

const HALF: Vector2 = Vector2(40, 27)
## Extra distance to the player's middle that still counts as a touch.
const TOUCH: float = 5.0
const ROLL_FPS: float = 0.2  # frames per px

## Where it hangs under the knight's middle once ridden.
@export var seat: Vector2 = Vector2(0, 22)

var parked_at: Vector2 = Vector2.ZERO
var _rolled: float = 0.0
var _turn_from: float = 0.0
var _turned: float = 1.0

@onready var _sprite: Sprite2D = $Sprite
@onready var _block: CollisionShape2D = $Block/CollisionShape2D
@onready var _wreck: Sprite2D = $Wreck
@onready var _wheels: Array[Sprite2D] = [$WheelA, $WheelB]


func _ready() -> void:
	parked_at = global_position
	top_level = true
	global_position = parked_at


## The knight is on its way: no longer a wall.
func free_way() -> void:
	_block.set_deferred(&"disabled", true)


func carry() -> void:
	top_level = false
	position = seat
	_turned = 1.0


## Turns to `angle`, `share` of the whole turn per call.
func turn_to(angle: float, share: float) -> void:
	if _turned >= 1.0:
		_turned = 0.0
		_turn_from = _sprite.rotation
	_turned = minf(_turned + share, 1.0)
	_sprite.rotation = lerp_angle(_turn_from, angle, smoothstep(0.0, 1.0, _turned))
	roll(0.6)


func roll(distance: float) -> void:
	_rolled += distance * ROLL_FPS
	_sprite.frame = int(_rolled) % _sprite.hframes


## Falls apart where it is. The wreck stays on the floor, flat, and two wheels roll off.
func break_apart() -> void:
	var at: Vector2 = global_position
	top_level = true
	global_position = at
	_block.set_deferred(&"disabled", true)
	_sprite.hide()
	_wreck.rotation = _sprite.rotation
	_wreck.show()
	Fx.spawn(self, Fx.DEATH_PUFF, at)
	for i in _wheels.size():
		var wheel: Sprite2D = _wheels[i]
		wheel.show()
		var way := Vector2.from_angle(_sprite.rotation + PI / 2.0 + PI * i + 0.4) * 95.0
		var tween := wheel.create_tween()
		tween.tween_property(wheel, ^"position", way, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(wheel, ^"rotation", 9.0, 0.9).set_ease(Tween.EASE_OUT)
		tween.tween_property(wheel, ^"modulate:a", 0.0, 0.4)


func touches(player: Node2D) -> bool:
	var at: Vector2 = (player.global_position - global_position).rotated(-_sprite.rotation).abs()
	return at.x < HALF.x + TOUCH and at.y < HALF.y + TOUCH
