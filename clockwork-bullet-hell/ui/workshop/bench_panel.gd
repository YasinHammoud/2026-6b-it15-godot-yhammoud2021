class_name BenchPanel
extends Control
## The watchmaker's bench in the workshop: one placed RecipeCard per tier 2-3
## watch under Grid, and the parts drawer (banked cogs). Esc or Back closes it.

signal closed

@onready var _grid: Container = $Scroll/Grid
@onready var _back: Button = $Back
@onready var _drawer: Label = $Drawer


func _ready() -> void:
	hide()
	_back.pressed.connect(close)
	Unlocks.banked_changed.connect(func(_c: int) -> void: _refresh())


func open() -> void:
	_refresh()
	show()
	_back.grab_focus()


func close() -> void:
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel")):
		get_viewport().set_input_as_handled()
		close()


func _refresh() -> void:
	_drawer.text = tr("Parts drawer: %d cogs") % Unlocks.banked
	for card in _grid.get_children():
		if card is RecipeCard:
			(card as RecipeCard).refresh()
