class_name StoryPages
extends Control
## Story shown page by page: every child of the placed `Pages` node is one page
## (a picture and its text, edited in the scene). `open()` starts at the first.
## A page with an AnimationPlayer named `Anim` plays its `show` when it opens.
## Interact, shoot or Enter = next page; the menu key (M) or Esc skips the rest. A page
## with an is_busy() that says true can't be left yet (WindingPage).

signal closed
signal page_shown(index: int)

@export var fade_time: float = 0.5
## The pause key pauses instead of skipping (scenes with a StoryPause).
@export var pausable: bool = false

## False: the skip key does nothing (the ending, the first time).
var can_skip: bool = true

## True when the player skipped instead of reading to the end.
var skipped: bool = false
var _page: int = 0
var _tween: Tween
var _was_busy: bool = false

@onready var _pages: Array[Node] = $Pages.get_children()
@onready var _hint: Label = $Hint


func _ready() -> void:
	Pad.changed.connect(_update_hint)


func _input(event: InputEvent) -> void:
	# A trigger sends an event for every bit it moves: it would turn several pages.
	if not is_visible_in_tree() or event is InputEventJoypadMotion:
		return
	if event.is_action_pressed(&"menu") or (event.is_action_pressed(&"pause") and not pausable):
		if not can_skip:
			return
		get_viewport().set_input_as_handled()
		skipped = true
		_close()
	elif event.is_action_pressed(&"interact") or event.is_action_pressed(&"shoot") or event.is_action_pressed(&"ui_accept"):
		get_viewport().set_input_as_handled()
		if _is_busy():
			return
		if _page + 1 < _pages.size():
			_show_page(_page + 1)
		else:
			_close()


func open() -> void:
	skipped = false
	show()
	_show_page(0)


func _process(_delta: float) -> void:
	if visible and _is_busy() != _was_busy:
		_update_hint()


func current_page() -> int:
	return _page


func _is_busy() -> bool:
	return _pages[_page].has_method(&"is_busy") and _pages[_page].call(&"is_busy")


func _update_hint() -> void:
	_was_busy = _is_busy()
	var keys: PackedStringArray = []
	if not _was_busy:
		keys.append(Settings.fill_keys("{interact} Next"))
	if can_skip:
		keys.append(Settings.fill_keys("{menu} Skip"))
	_hint.text = "   ".join(keys)


func _show_page(index: int) -> void:
	_page = index
	for i in _pages.size():
		(_pages[i] as Control).visible = i == index
	if _tween:
		_tween.kill()
	var page := _pages[index] as Control
	page.modulate.a = 0.0
	_tween = create_tween()
	_tween.tween_property(page, ^"modulate:a", 1.0, fade_time)
	var anim := page.get_node_or_null(^"Anim") as AnimationPlayer
	if anim:
		anim.play(&"show")
		anim.advance(0.0)
	_update_hint()
	page_shown.emit(index)


func _close() -> void:
	hide()
	closed.emit()
