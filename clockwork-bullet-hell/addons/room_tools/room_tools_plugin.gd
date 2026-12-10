@tool
extends EditorPlugin
## Adds the Rooms dock (room_dock.tscn) to the editor.

const DOCK := preload("res://addons/room_tools/room_dock.tscn")

var _dock: Control


func _enter_tree() -> void:
	_dock = DOCK.instantiate()
	add_control_to_dock(DOCK_SLOT_RIGHT_UL, _dock)


func _exit_tree() -> void:
	if _dock:
		remove_control_from_docks(_dock)
		_dock.queue_free()
		_dock = null
