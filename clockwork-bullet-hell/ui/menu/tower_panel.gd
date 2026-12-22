class_name TowerPanel
extends Control
## Main menu panel of The Tower Remembers (the second save file, see TowerSave). Without
## such a save it explains the mode; for "Start over" it asks first. Start copies the normal
## save and leads to its workshop; if that fails, a line says so. Esc or Back closes the panel.

signal closed

@onready var _explain: Label = $Explain
@onready var _confirm: Label = $Confirm
@onready var _failed: Label = $Failed
@onready var _start: Button = $Buttons/Start
@onready var _back: Button = $Buttons/Back


func _ready() -> void:
	hide()
	_start.pressed.connect(_on_start)
	_back.pressed.connect(close)


## `start_over`: there is a save already, and Start would delete it.
func open(start_over: bool) -> void:
	_explain.visible = not start_over
	_confirm.visible = start_over
	_failed.hide()
	_start.text = "Start over" if start_over else "Start"
	show()
	if start_over:
		_back.grab_focus()
	else:
		_start.grab_focus()


func close() -> void:
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel")):
		get_viewport().set_input_as_handled()
		close()


func _on_start() -> void:
	if Unlocks.start_tower_save():
		GameState.go_to_workshop()
	else:
		var unread: bool = Unlocks.start_error == ERR_FILE_CANT_READ
		_failed.text = "Started, but the save can't be read yet. Try again." if unread else "That didn't work. Everything is as it was before."
		_failed.show()
