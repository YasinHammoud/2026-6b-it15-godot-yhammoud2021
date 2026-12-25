extends Control
## Title screen: Play goes to the watchmaker's workshop (the hub between runs;
## story parts not seen yet come first),
## Tutorial replays the flashback, Settings opens the SettingsPanel, Collectibles opens the
## CollectiblesPanel, Quit closes the game. Behind it stands the tower: at night, or in the
## morning once the ending was seen (menu_night.tscn, menu_dawn.tscn).
## The Tower Remembers (after the final boss) plays in a second save file (TowerSave). The
## menu itself always shows the normal one, so coming here switches back.

@onready var _play: Button = $Buttons/Play
@onready var _tower: Button = $Buttons/Tower
@onready var _start_over: Button = $StartOver


func _ready() -> void:
	GameState.enter_menu()
	Unlocks.use_normal_save()
	_show_save_note()
	var won: bool = Unlocks.has_seen(&"ending")
	$Night.visible = not won
	$Dawn.visible = won
	$Buttons/Play.pressed.connect(GameState.play_from_menu)
	$Buttons/Tutorial.pressed.connect(GameState.go_to_flashback)
	_link($Buttons/Settings, $SettingsPanel)
	_link($Buttons/Collectibles, $CollectiblesPanel)
	_set_up_tower()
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
	$Buttons/Quit.pressed.connect(get_tree().quit)
	for button: Button in $Buttons.get_children() + [_start_over]:
		button.pressed.connect(AudioManager.play.bind(&"menu_click"))
	_play.grab_focus()


## Debug builds only until the enemies react to what the tower knows, and there from the start,
## so it can be tested. For players it opens with TowerSave.is_unlocked() (the final boss).
func _set_up_tower() -> void:
	_tower.visible = OS.is_debug_build()
	_start_over.visible = _tower.visible and TowerSave.exists()
	_tower.pressed.connect(_on_tower)
	_start_over.pressed.connect($TowerPanel.open.bind(true))
	# With a save only Start over opens the panel, without one only the tower's button.
	$TowerPanel.closed.connect((_start_over if _start_over.visible else _tower).grab_focus)


func _on_tower() -> void:
	if not TowerSave.exists():
		$TowerPanel.open(false)
		return
	Unlocks.use_tower_save()
	if Unlocks.save_unreadable:
		Unlocks.use_normal_save()
		_show_save_note(true)
	else:
		GameState.go_to_workshop()


## Nobody should start playing without knowing that a save can't be read.
func _show_save_note(tower: bool = false) -> void:
	$SaveNote.visible = Unlocks.save_unreadable or tower
	$SaveNote/Lines/Path.hide()
	if Unlocks.save_unreadable:
		$SaveNote/Lines/Text.text = "Your save can't be read right now. Nothing will be saved until it can.\nIf it stays like this, close the game and move or delete save.cfg."
		show_path(ProjectSettings.globalize_path(Unlocks.SAVE_PATH))
	elif tower:
		$SaveNote/Lines/Text.text = "The tower's save can't be read right now. Try again, or start over."


## Where that file is, if it fits on one line (the text above names the file anyway).
func show_path(path: String) -> void:
	var line: Label = $SaveNote/Lines/Path
	line.text = path
	line.visible = line.get_minimum_size().x <= $SaveNote/Lines.custom_minimum_size.x


## A run played now would not be saved: the button says so, and the tower's save stays shut.
func _show_dev_state() -> void:
	$Buttons/TestArena.text = "Dev: all unlocked" if Unlocks.dev_unlocked else "Test Arena (dev)"
	_tower.disabled = Unlocks.dev_unlocked
	_start_over.disabled = Unlocks.dev_unlocked
	_show_save_note()  # switching it off reads the save again


## The button opens the panel; closing the panel gives focus back to the button.
func _link(button: Button, panel: Control) -> void:
	button.pressed.connect(panel.open)
	panel.closed.connect(button.grab_focus)
