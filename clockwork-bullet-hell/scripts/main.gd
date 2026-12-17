extends Node2D
## Root of a stage's game scene: `main.tscn` (stage 1) and `main_2.tscn` (stage 2)
## each hold one placed Stage. Stage 1 starts a run; a later stage goes on with the
## run that rode the lift into it (GameState.carry).

## Off for every stage after the first. Played on its own (F6 in the editor) with
## nothing carried, a later stage starts a fresh run.
@export var first_stage: bool = true


func _ready() -> void:
	if first_stage or GameState.carry == null:
		GameState.start_game()
	else:
		GameState.continue_run()
