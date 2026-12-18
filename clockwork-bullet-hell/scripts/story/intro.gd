extends Control
## The intro: still pictures with a line each (the placed StoryPages), then the
## Apprentice's Bench, where the master's note opens (NotePanel in workshop.tscn).
## Plays on first launch after the flashback; replayed from Collectibles.

@onready var _pages: StoryPages = $StoryPages


func _ready() -> void:
	GameState.enter_menu()
	_pages.closed.connect(_on_closed)
	_pages.open()


func _on_closed() -> void:
	Unlocks.mark_seen(&"intro")
	GameState.note_pending = not _pages.skipped  # skipping skips the note too
	GameState.go_to_workshop()
