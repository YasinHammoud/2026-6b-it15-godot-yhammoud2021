extends Control
## The ending after the room behind the dial: five pictures (the placed StoryPages),
## then the result screen. The first time it can't be skipped.

const CLOCK_PAGE: int = 1
const BENCH_PAGE: int = 4
const MUSIC: StringName = &"ending"

## The music box starts when the great clock has stopped.
@export var music_wait: float = 5.6

@onready var _pages: StoryPages = $StoryPages


func _ready() -> void:
	AudioManager.base_track = &""
	GameState.enter_ending()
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
	if not _pages.skipped and GameState.practice == null:
		Unlocks.mark_seen(&"ending")
	GameState.finish_ending()
