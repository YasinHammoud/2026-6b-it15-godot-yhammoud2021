@tool
class_name PlayerVisual
extends Node2D
## Placeholder player art: a round tinkerer in a teal coat with brass goggles.

@export var coat_color: Color = Color("2f6b6b")
@export var outline_color: Color = Color("1a1410")
@export var brass_color: Color = Color("d1a24a")
@export var glass_color: Color = Color("9fe3e0")


func _draw() -> void:
	draw_circle(Vector2.ZERO, 8.0, outline_color)
	draw_circle(Vector2.ZERO, 7.0, coat_color)
	draw_rect(Rect2(-6.0, -1.0, 12.0, 2.0), brass_color)  # belt
	for x: float in [-3.0, 3.0]:
		draw_circle(Vector2(x, -4.0), 2.4, brass_color)
		draw_circle(Vector2(x, -4.0), 1.3, glass_color)
