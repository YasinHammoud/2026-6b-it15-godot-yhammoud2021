@tool
class_name GearVisual
extends Node2D
## Placeholder clockpunk art: a brass gear with a glowing eye, drawn in code.

@export var radius: float = 10.0:
	set(value):
		radius = value
		queue_redraw()
@export var teeth: int = 8:
	set(value):
		teeth = maxi(value, 3)
		queue_redraw()
@export var color: Color = Color("b5893b"):
	set(value):
		color = value
		queue_redraw()
@export var hub_color: Color = Color("4a3018"):
	set(value):
		hub_color = value
		queue_redraw()
@export var eye_color: Color = Color("e0552b"):
	set(value):
		eye_color = value
		queue_redraw()


func _draw() -> void:
	var points := PackedVector2Array()
	var steps: int = teeth * 4
	for i in steps:
		var r: float = radius if i % 4 < 2 else radius * 0.78
		points.append(Vector2.RIGHT.rotated(TAU * i / steps) * r)
	draw_colored_polygon(points, color)
	draw_circle(Vector2.ZERO, radius * 0.55, hub_color)
	draw_circle(Vector2.ZERO, radius * 0.25, eye_color)
