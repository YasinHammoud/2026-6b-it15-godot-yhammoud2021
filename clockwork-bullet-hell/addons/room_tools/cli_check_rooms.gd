extends SceneTree
## Headless room check (for the room-maker skill and quick checks):
##   godot --headless --path . -s res://addons/room_tools/cli_check_rooms.gd
## Prints every room's issues and whether each floor plan can be filled.
## Exit code 1 when there is an error.

const Report := preload("res://addons/room_tools/room_report.gd")


func _initialize() -> void:
	var sections := Report.check_all()
	print(Report.to_text(sections))
	quit(1 if Report.count(sections, 2) > 0 else 0)
