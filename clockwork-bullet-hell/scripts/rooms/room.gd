class_name Room
extends Node2D
## One room of a stage. The exit door stays locked until every node under
## Enemies has emitted `died`. Rooms with no enemies open at once.

## Emitted once when the last enemy dies (not for empty rooms).
signal cleared
## Emitted when the player walks through the open exit door.
signal exited

var enemies_left: int = 0

@onready var spawn: Marker2D = $PlayerSpawn
@onready var _enemies: Node2D = $Enemies
@onready var _door: Door = $Door


func _ready() -> void:
	_door.entered.connect(exited.emit)
	for child in _enemies.get_children():
		if child.has_signal("died"):
			enemies_left += 1
			child.died.connect(_on_enemy_died)
	if enemies_left == 0:
		_door.open()


## Enemies (and bosses) in this room, for the HUD.
func get_enemies() -> Array[Node]:
	return _enemies.get_children()


func _on_enemy_died(_enemy: Node) -> void:
	enemies_left -= 1
	if enemies_left == 0:
		_door.open()
		cleared.emit()
