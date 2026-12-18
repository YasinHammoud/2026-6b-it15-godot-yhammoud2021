class_name WatchPanel
extends Control
## The workshop's watch rack: a scrolling grid with one placed WatchCard per watch.
## Pressing an unlocked card makes it the one watch worn next run; locked ones are
## disabled. Esc or Back closes it. (Every find is listed in the CodexPanel.)

signal closed

@onready var _grid: Container = $Scroll/Grid
@onready var _back: Button = $Back


func _ready() -> void:
	_back.pressed.connect(close)
	for card: WatchCard in _cards():
		card.picked.connect(_on_picked)


func open() -> void:
	var focus: Control = _back
	for card: WatchCard in _cards():
		card.refresh()
		card.disabled = not card.is_unlocked()
		if card.is_unlocked() and card.unlock.watch == Unlocks.selected_watch():
			focus = card
	show()
	focus.grab_focus()


func close() -> void:
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		close()


func _cards() -> Array[WatchCard]:
	var cards: Array[WatchCard] = []
	for child in _grid.get_children():
		if child is WatchCard:
			cards.append(child)
	return cards


func _on_picked(unlock: WatchUnlock) -> void:
	if not Unlocks.is_unlocked(unlock):
		return
	Unlocks.select(unlock)
	AudioManager.play(&"menu_click")
	close()
