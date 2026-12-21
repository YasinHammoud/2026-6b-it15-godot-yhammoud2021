extends Control
## Title screen: Play goes to the watchmaker's workshop (the hub between runs;
## story parts not seen yet come first),
## Tutorial replays the flashback, Settings opens the SettingsPanel, Collectibles opens the
## CollectiblesPanel, Quit closes the game. Behind it stands the tower: at night, or in the
## morning once the ending was seen (menu_night.tscn, menu_dawn.tscn).

@onready var _play: Button = $Buttons/Play


func _ready() -> void:
	GameState.enter_menu()
	var won: bool = Unlocks.has_seen(&"ending")
	$Night.visible = not won
	$Dawn.visible = won
	$Buttons/Play.pressed.connect(GameState.play_from_menu)
	$Buttons/Tutorial.pressed.connect(GameState.go_to_flashback)
	_link($Buttons/Settings, $SettingsPanel)
	_link($Buttons/Collectibles, $CollectiblesPanel)
	# The test arena (DevPanel) only exists in debug builds and the editor.
	if OS.is_debug_build():
		_link($Buttons/TestArena, $DevPanel)
		$DevPanel.closed.connect(_show_dev_state)
		_show_dev_state()
	else:
		var test_button: Button = $Buttons/TestArena
		$Buttons.remove_child(test_button)  # out of the loop below too
		test_button.queue_free()
		$DevPanel.queue_free()
	$Buttons/Quit.pressed.connect(AudioManager.quit_game)
	for button: Button in $Buttons.get_children():
		button.pressed.connect(AudioManager.play.bind(&"menu_click"))
	_play.grab_focus()


## A run played now would not be saved: the button says so.
func _show_dev_state() -> void:
	$Buttons/TestArena.text = "Dev: all unlocked" if Unlocks.dev_unlocked else "Test Arena (dev)"


## The button opens the panel; closing the panel gives focus back to the button.
func _link(button: Button, panel: Control) -> void:
	button.pressed.connect(panel.open)
	panel.closed.connect(button.grab_focus)
