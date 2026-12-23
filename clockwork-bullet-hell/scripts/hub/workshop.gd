class_name Workshop
extends Room
## The watchmaker's workshop: the hub between runs (menu Play and the run-end
## screen lead here). A placed room you walk around in. Its stations open the
## placed panels: Bench (craft tier 2-3 watches), Rack (pick the one watch for
## the run) and Lectern (the codex: every watch, hints and stats). Walking
## through the top door (the tower) starts a run. In The Tower Remembers there is also the pin
## Barrel, which tells what the tower knows about the player. After the intro the master's note
## (NotePanel) opens first. Esc goes back to the menu.

@onready var _player: Player = $Player
@onready var _panels: Array[Control] = [$UI/BenchPanel, $UI/RackPanel, $UI/CodexPanel, $UI/NotePanel, $UI/BarrelPanel]
@onready var _drawer: Label = $UI/Drawer
@onready var _hint: Label = $UI/Hint
## The hint as written in the scene, with {pause} for the key.
@onready var _hint_text: String = _hint.text


func _ready() -> void:
	super()
	GameState.enter_menu()
	GameState.load_ahead(GameState.GAME_SCENE)
	use_doors(RoomWalls.bit(RoomWalls.WallSide.TOP))
	set_active(true)
	exited.connect(func(_side: int) -> void: GameState.play())
	$Props/Bench.used.connect($UI/BenchPanel.open)
	$Props/Rack.used.connect($UI/RackPanel.open)
	$Props/Lectern.used.connect($UI/CodexPanel.open)
	if Unlocks.is_tower_save():
		$Props/Barrel.used.connect($UI/BarrelPanel.open)
	else:
		$Props/Barrel.free()
	for panel in _panels:
		panel.closed.connect(_update_drawer)
	Unlocks.banked_changed.connect(func(_c: int) -> void: _update_drawer())
	_update_drawer()
	_update_hint()
	Pad.changed.connect(_update_hint)
	if GameState.note_pending:  # straight from the intro
		GameState.note_pending = false
		$UI/NotePanel.open()


func _process(_delta: float) -> void:
	# The player stands still while a panel is open (its keys move the focus).
	_player.process_mode = Node.PROCESS_MODE_DISABLED if _panel_open() else Node.PROCESS_MODE_INHERIT
	_hint.visible = not _panel_open()
	_drawer.visible = not _panel_open()


func _unhandled_input(event: InputEvent) -> void:
	var cancel: bool = event.is_action_pressed(&"ui_cancel") and not Pad.is_pad(event)
	if not _panel_open() and (event.is_action_pressed(&"pause") or cancel):
		get_viewport().set_input_as_handled()
		GameState.go_to_menu()


func _panel_open() -> bool:
	return _panels.any(func(p: Control) -> bool: return p.visible)


func _update_hint() -> void:
	_hint.text = Settings.fill_keys(_hint_text)


func _update_drawer() -> void:
	var watch := Unlocks.selected_watch()
	_drawer.text = tr("Parts drawer: %d cogs     Worn: %s") % [Unlocks.banked, tr(watch.display_name) if watch else "-"]
