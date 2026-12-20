class_name TunePanel
extends Control
## The stopped clock's offer, placed hidden in the HUD: one placed `Rows/RowN` button per
## worn fitting that can still be tuned, with what it does now and what tuning adds.
## The game stands still meanwhile. Back, Esc or B leaves the clock as it is.

var _fittings: FittingSlots
var _clock: StoppedClock
var _offered: Array[FittingData] = []

@onready var _rows: Array[Node] = $Rows.get_children()
@onready var _back: Button = $Back


func _ready() -> void:
	hide()
	_back.pressed.connect(close)
	for i in _rows.size():
		(_rows[i] as Button).pressed.connect(_pick.bind(i))
	GameState.state_changed.connect(_on_state_changed)


func open(fittings: FittingSlots, clock: StoppedClock) -> void:
	_fittings = fittings
	_clock = clock
	_offered = fittings.tunable()
	if _offered.is_empty():
		return
	for i in _rows.size():
		var row := _rows[i] as Button
		row.visible = i < _offered.size()
		if row.visible:
			_fill(row, _offered[i])
	get_tree().paused = true
	show()
	(_rows[0] as Button).grab_focus()


func close() -> void:
	if visible:
		hide()
		get_tree().paused = GameState.state != GameState.State.PLAYING


func _fill(row: Button, fitting: FittingData) -> void:
	(row.get_node("Icon") as TextureRect).texture = fitting.icon
	(row.get_node("Name") as Label).text = fitting.display_name
	(row.get_node("Now") as Label).text = fitting.description
	(row.get_node("New") as Label).text = "+ " + tr(fitting.tuned.tuned_text)


func _pick(index: int) -> void:
	_fittings.tune(_offered[index])
	_clock.stop()
	close()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel")):
		get_viewport().set_input_as_handled()
		close()


## The controller was unplugged, for example: the pause menu takes over.
func _on_state_changed(new_state: int) -> void:
	if visible and new_state != GameState.State.PLAYING:
		hide()
