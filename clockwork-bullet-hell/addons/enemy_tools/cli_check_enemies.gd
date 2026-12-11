extends Node
## Headless enemy check (for the enemy-maker skill and quick checks):
##   godot --headless --path . res://addons/enemy_tools/cli_check_enemies.tscn
## Prints every enemy scene's issues. Exit code 1 when there is an error.

const Checker := preload("res://addons/enemy_tools/enemy_checker.gd")


func _ready() -> void:
	var sections := Checker.check_all()
	print(Checker.to_text(sections))
	get_tree().quit(1 if Checker.count(sections, Checker.ERROR) > 0 else 0)
