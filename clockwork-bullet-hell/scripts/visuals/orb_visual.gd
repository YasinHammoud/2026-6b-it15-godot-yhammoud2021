@tool
class_name OrbVisual
extends Node2D
## Placeholder bullet art: a glowing orb with a bright core.

@export var radius: float = 3.0:
	set(value):
		radius = value
		queue_redraw()
@export var color: Color = Color("d9632b"):
	set(value):
		color = value
		queue_redraw()
@export var core_color: Color = Color("ffd98a"):
	set(value):
		core_color = value
		queue_redraw()


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, color)
	draw_circle(Vector2.ZERO, radius * 0.45, core_color)
