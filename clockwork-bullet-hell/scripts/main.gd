extends Node2D
## Root of the game (the project's Main Scene). Holds the stage and starts a run.


func _ready() -> void:
	GameState.start_game()
