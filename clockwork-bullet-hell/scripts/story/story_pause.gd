class_name StoryPause
extends CanvasLayer
## The pause screen for scenes without a Hud (the ending): the placed PauseScreen and
## SettingsPanel, opened and closed with GameState like the Hud does.

@export var room_text: String = ""

@onready var _pause: PauseScreen = $PauseScreen
@onready var _settings_panel: Control = $SettingsPanel


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_pause.set_room_text(room_text)
	_pause.get_node(^"Fittings").hide()  # no watch and no fittings here
	_pause.settings_requested.connect(_open_settings)
	_settings_panel.closed.connect(_on_settings_closed)
	GameState.state_changed.connect(_on_state_changed)


func _on_state_changed(new_state: int) -> void:
	if new_state == GameState.State.PAUSED:
		_pause.open()
	else:
		_pause.hide()


func _open_settings() -> void:
	_pause.hide()
	_settings_panel.open()


func _on_settings_closed() -> void:
	if GameState.state == GameState.State.PAUSED:
		_pause.open()
