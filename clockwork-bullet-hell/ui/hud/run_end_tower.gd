class_name RunEndTower
extends Control
## The small tower on the win and death screen: a lit window (placed: Floors/Floor1..4) for
## every floor reached and an arrow at the one where the run ended.


func show_floor(number: int, won: bool) -> void:
	visible = GameState.practice == null
	var floors: Array[Node] = $Floors.get_children()
	for i in floors.size():
		(floors[i] as Sprite2D).visible = won or i < number
	var here := floors[floors.size() - 1 if won else clampi(number, 1, floors.size()) - 1] as Sprite2D
	$Here.position.y = here.position.y
