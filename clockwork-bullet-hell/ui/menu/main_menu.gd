extends Control
## Title screen: Play starts a run, Settings opens the placed SettingsPanel,
## Collectibles is a placeholder for later, Quit closes the game.

@onready var _coming_soon: Label = $ComingSoon
@onready var _play: Button = $Buttons/Play

var _tween: Tween


func _ready() -> void:
	GameState.enter_menu()
	$Buttons/Play.pressed.connect(GameState.play)
	$Buttons/Settings.pressed.connect($SettingsPanel.open)
	$SettingsPanel.closed.connect($Buttons/Settings.grab_focus)
	$Buttons/Collectibles.pressed.connect(_coming.bind("Collectibles"))
	$Buttons/Quit.pressed.connect(get_tree().quit)
	for button: Button in $Buttons.get_children():
		button.pressed.connect(AudioManager.play.bind(&"menu_click"))
	_coming_soon.hide()
	_play.grab_focus()


func _coming(what: String) -> void:
	_coming_soon.text = "%s: coming soon" % what
	_coming_soon.modulate.a = 1.0
	_coming_soon.show()
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_interval(1.2)
	_tween.tween_property(_coming_soon, "modulate:a", 0.0, 0.4)