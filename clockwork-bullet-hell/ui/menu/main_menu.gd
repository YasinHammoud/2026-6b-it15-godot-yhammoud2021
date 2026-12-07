extends Control
## Title screen: Play opens the placed WatchSelectPanel (picking a watch starts
## the run), Settings opens the SettingsPanel, Collectibles opens the
## CollectiblesPanel, Quit closes the game.

@onready var _play: Button = $Buttons/Play


func _ready() -> void:
	GameState.enter_menu()
	_link($Buttons/Play, $WatchSelectPanel)
	_link($Buttons/Settings, $SettingsPanel)
	_link($Buttons/Collectibles, $CollectiblesPanel)
	$Buttons/Quit.pressed.connect(get_tree().quit)
	for button: Button in $Buttons.get_children():
		button.pressed.connect(AudioManager.play.bind(&"menu_click"))
	_play.grab_focus()


## The button opens the panel; closing the panel gives focus back to the button.
func _link(button: Button, panel: Control) -> void:
	button.pressed.connect(panel.open)
	panel.closed.connect(button.grab_focus)
