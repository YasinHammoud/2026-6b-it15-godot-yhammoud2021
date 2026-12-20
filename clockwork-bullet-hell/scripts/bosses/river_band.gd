class_name RiverBand
extends Node2D
## One shallow band of the Water Wheel's river. Its sprites repeat: the water stays, the foam
## on it runs with the slanted current, arrows blink before the current turns.

const BLINK: float = 0.15

var size: Vector2 = Vector2(640, 96)
var _way_time: float = -1.0

@onready var _water: Sprite2D = $Water
@onready var _foam: Sprite2D = $Foam
@onready var _arrows: Sprite2D = $Arrows
@onready var _shores: Array[Sprite2D] = [$ShoreTop, $ShoreBottom]


func fit(new_size: Vector2) -> void:
	size = new_size
	_water.region_rect.size = size
	_foam.region_rect.size = Vector2(size.x, size.y - 12.0)
	_foam.position.y = 6.0
	_arrows.region_rect.size.x = size.x
	_arrows.position.y = roundf((size.y - _arrows.region_rect.size.y) / 2.0)
	for shore in _shores:
		shore.region_rect.size.x = size.x
	_shores[0].position.y = -4.0
	_shores[1].position.y = size.y - 4.0


## Feet count: the player stands in it, not beside it.
func holds(point: Vector2) -> bool:
	return Rect2(global_position, size).has_point(point)


func roll(distance: Vector2) -> void:
	_foam.region_rect.position -= distance
	_water.region_rect.position -= distance * 0.5


## The arrows point down and right; the other way they are turned round (up and left).
func show_way(side: float) -> void:
	_arrows.flip_h = side < 0.0
	_arrows.flip_v = side < 0.0
	_arrows.show()
	_way_time = 0.0


func hide_way() -> void:
	_arrows.hide()
	_way_time = -1.0


func _process(delta: float) -> void:
	if _way_time < 0.0:
		return
	_way_time += delta
	_arrows.modulate.a = 1.0 if Fx.reduce_flashes or fmod(_way_time, BLINK * 2.0) < BLINK else 0.55
