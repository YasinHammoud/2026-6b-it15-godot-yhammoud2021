@tool
class_name RoomVisual
extends Node2D
## Placeholder room art: iron floor tiles inside a riveted brass wall.

@export var room_size: Vector2 = Vector2(640, 360):
	set(value):
		room_size = value
		queue_redraw()
@export var wall: float = 16.0:
	set(value):
		wall = value
		queue_redraw()
@export var tile: float = 32.0
@export var floor_a: Color = Color("2b2420")
@export var floor_b: Color = Color("332a24")
@export var wall_color: Color = Color("6b4a26")
@export var rivet_color: Color = Color("c9a15a")


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, room_size), wall_color)
	var cols: int = ceili(room_size.x / tile)
	var rows: int = ceili(room_size.y / tile)
	for y in rows:
		for x in cols:
			var color: Color = floor_a if (x + y) % 2 == 0 else floor_b
			draw_rect(Rect2(Vector2(x, y) * tile, Vector2(tile, tile)), color)
	_draw_walls()


func _draw_walls() -> void:
	var w := room_size
	for rect: Rect2 in [Rect2(0, 0, w.x, wall), Rect2(0, w.y - wall, w.x, wall),
			Rect2(0, 0, wall, w.y), Rect2(w.x - wall, 0, wall, w.y)]:
		draw_rect(rect, wall_color)
	var half := wall * 0.5
	var x := half
	while x < w.x:
		draw_circle(Vector2(x, half), 2.0, rivet_color)
		draw_circle(Vector2(x, w.y - half), 2.0, rivet_color)
		x += tile
	var y := half + tile
	while y < w.y - wall:
		draw_circle(Vector2(half, y), 2.0, rivet_color)
		draw_circle(Vector2(w.x - half, y), 2.0, rivet_color)
		y += tile
