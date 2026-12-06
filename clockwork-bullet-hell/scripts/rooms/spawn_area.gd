class_name SpawnArea
extends Area2D
## A rectangle where enemies may appear. Place it in a room under SpawnAreas
## and resize its RectangleShape2D in the editor. It never collides.


func _ready() -> void:
	collision_layer = 0
	collision_mask = 0
	monitoring = false
	monitorable = false


func get_rect() -> Rect2:
	var shape := $CollisionShape2D as CollisionShape2D
	var size: Vector2 = (shape.shape as RectangleShape2D).size
	return Rect2(shape.global_position - size / 2.0, size)


func random_point(rng: RandomNumberGenerator) -> Vector2:
	var rect := get_rect()
	return Vector2(rng.randf_range(rect.position.x, rect.end.x), rng.randf_range(rect.position.y, rect.end.y))


func area() -> float:
	return get_rect().get_area()