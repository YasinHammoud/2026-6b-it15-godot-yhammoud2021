@tool
extends EditorPlugin
## Adds the Enemies dock (enemy_dock.tscn) to the editor.

const DOCK := preload("res://addons/enemy_tools/enemy_dock.tscn")

var _dock: Control


func _enter_tree() -> void:
	# The dock is taller than most screens: wrap it so it scrolls.
	_dock = ScrollContainer.new()
	_dock.name = "Enemies"
	_dock.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var content := DOCK.instantiate() as Control
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dock.add_child(content)
	add_control_to_dock(DOCK_SLOT_RIGHT_UL, _dock)


func _exit_tree() -> void:
	if _dock:
		remove_control_from_docks(_dock)
		_dock.queue_free()
		_dock = null
