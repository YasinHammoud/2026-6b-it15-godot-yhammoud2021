extends Control
## The ending after the room behind the dial: five pictures (the placed StoryPages), the
## credits, then the result screen. The first time it can't be skipped.

const CLOCK_PAGE: int = 1
const BENCH_PAGE: int = 4
const MUSIC: StringName = &"ending"

## The music box starts when the great clock has stopped.
@export var music_wait: float = 5.6
@export var credits_time: float = 9.0

var _leaving: bool = true

@onready var _pages: StoryPages = $StoryPages
@onready var _credits: Control = $Credits


func _ready() -> void:
	AudioManager.base_track = &""
	GameState.enter_ending()
	_credits.hide()
	_pages.can_skip = GameState.can_skip_ending()
	_pages.page_shown.connect(_on_page_shown)
	_pages.closed.connect(_on_pages_closed)
	_pages.open()


func _on_page_shown(index: int) -> void:
	if index == CLOCK_PAGE:
		await get_tree().create_timer(music_wait, false).timeout
		if _pages.visible and _pages.current_page() < BENCH_PAGE:
			AudioManager.play_music(MUSIC)
	elif index == BENCH_PAGE:
		AudioManager.stop_music(2.5)  # only ticking
	elif index > CLOCK_PAGE:
		AudioManager.play_music(MUSIC)


func _on_pages_closed() -> void:
	if _pages.skipped:
		GameState.finish_ending()
		return
	if GameState.practice == null:
		Unlocks.mark_seen(&"ending")
	AudioManager.play_music(MUSIC)
	_credits.modulate.a = 0.0
	_credits.show()
	var tween := create_tween()
	tween.tween_property(_credits, ^"modulate:a", 1.0, 1.5)
	tween.tween_callback(set.bind(&"_leaving", false))
	tween.tween_interval(credits_time)
	tween.tween_callback(_leave)


func _input(event: InputEvent) -> void:
	if not _leaving and (event.is_action_pressed(&"interact") or event.is_action_pressed(&"shoot") or event.is_action_pressed(&"ui_accept")):
		get_viewport().set_input_as_handled()
		_leave()


func _leave() -> void:
	if _leaving:
		return
	_leaving = true
	var tween := create_tween()
	tween.tween_property(_credits, ^"modulate:a", 0.0, 1.0)
	tween.tween_callback(GameState.finish_ending)
