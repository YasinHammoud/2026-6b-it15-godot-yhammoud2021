class_name StoryPages
extends Control
## Story shown page by page: every child of the placed `Pages` node is one page
## (a picture and its text, edited in the scene). `open()` starts at the first.
## A page with an AnimationPlayer named `Anim` plays its `show` when it opens.
## Interact, shoot or Enter = next page; the menu key (M) or Esc skips the rest.

signal closed

@export var fade_time: float = 0.5

## True when the player skipped instead of reading to the end.
var skipped: bool = false
var _page: int = 0
var _tween: Tween

@onready var _pages: Array[Node] = $Pages.get_children()
@onready var _hint: Label = $Hint


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event.is_action_pressed(&"menu") or event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		skipped = true
		_close()
	elif event.is_action_pressed(&"interact") or event.is_action_pressed(&"shoot") or event.is_action_pressed(&"ui_accept"):
		get_viewport().set_input_as_handled()
		if _page + 1 < _pages.size():
			_show_page(_page + 1)
		else:
			_close()


func open() -> void:
	skipped = false
	_hint.text = "[%s] Next   [%s] Skip" % [
		Settings.event_label(Settings.primary_event(&"interact")),
		Settings.event_label(Settings.primary_event(&"menu"))]
	show()
	_show_page(0)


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


func _close() -> void:
	hide()
	closed.emit()
