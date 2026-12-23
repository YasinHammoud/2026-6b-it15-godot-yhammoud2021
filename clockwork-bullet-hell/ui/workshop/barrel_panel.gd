class_name BarrelPanel
extends Control
## The pin barrel's report in the workshop of The Tower Remembers: the strongest things the tower
## knows about the player, one placed FindingRow each. While the tower still thinks it says so
## and fills in by itself. Esc or Back closes it.
## Debug builds also have marks in the rows and "Details", everything behind the sentences
## (TowerDetails); from there Esc and Back lead to the report first.

signal closed

## Px per second the details scroll with the arrow keys or a stick.
const SCROLL_SPEED: float = 240.0

## Part of a pixel left over from scrolling.
var _scroll_rest: float = 0.0

@onready var _rows: Container = $Rows
@onready var _status: Label = $Status
@onready var _back: Button = $Back
## Both are null in release builds.
@onready var _details: Button = $Details
@onready var _details_text: ScrollContainer = $DetailsText


func _ready() -> void:
	hide()
	_back.pressed.connect(_go_back)
	_details.pressed.connect(_show_details.bind(true))
	TowerMemory.thought.connect(_refresh)
	if not OS.is_debug_build():
		remove_debug()


func open() -> void:
	if _details:
		_show_details(false)
	_refresh()
	show()
	_back.grab_focus()


func close() -> void:
	hide()
	closed.emit()


## What release builds don't have.
func remove_debug() -> void:
	_details.free()
	_details = null
	_details_text.free()
	_details_text = null
	for row: FindingRow in _rows.get_children():
		row.remove_marks()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel")):
		get_viewport().set_input_as_handled()
		_go_back()
	elif visible and _in_details() and (event.is_action_pressed(&"ui_page_down") or event.is_action_pressed(&"ui_page_up")):
		get_viewport().set_input_as_handled()
		_details_text.scroll_vertical += int(_details_text.size.y * Input.get_axis(&"ui_page_up", &"ui_page_down"))


## The details scroll with the arrow keys and both sticks; the mouse wheel works by itself.
func _process(delta: float) -> void:
	if not visible or not _in_details():
		return
	var way := clampf(Input.get_axis(&"ui_up", &"ui_down") + Pad.aim_stick().y, -1.0, 1.0)
	_scroll_rest += way * SCROLL_SPEED * delta
	_details_text.scroll_vertical += int(_scroll_rest)
	_scroll_rest -= int(_scroll_rest)


func _go_back() -> void:
	if _in_details():
		_show_details(false)
		_details.grab_focus()
	else:
		close()


func _in_details() -> bool:
	return _details_text != null and _details_text.visible


func _show_details(on: bool) -> void:
	_details_text.visible = on
	_details_text.scroll_vertical = 0
	_details.visible = not on
	_refresh()
	if on:
		_back.grab_focus()


## Builds every text again: also after a language switch and when the tower is done thinking.
func _refresh() -> void:
	var known: Array[TowerFinding] = []
	if not TowerMemory.is_thinking():
		known = TowerMemory.findings.filter(func(finding: TowerFinding) -> bool: return not TowerWords.sentence(finding).is_empty())
	for i in _rows.get_child_count():
		(_rows.get_child(i) as FindingRow).show_finding(known[i] if i < known.size() else null)
	_rows.visible = not _in_details()
	_status.visible = known.is_empty() and not _in_details()
	_status.text = "The tower is still thinking..." if TowerMemory.is_thinking() else "The tower doesn't know you yet."
	if _in_details():
		($DetailsText/Margin/Text as Label).text = TowerDetails.text()
