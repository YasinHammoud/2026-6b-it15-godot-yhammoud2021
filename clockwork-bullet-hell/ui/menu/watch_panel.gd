class_name WatchPanel
extends Control
## Screen that lists every watch as a WatchCard placed under Grid.
## Used by collectibles_panel.tscn (look only, with lifetime stats) and
## watch_select_panel.tscn (`picking`, the workshop's watch rack: pressing an
## unlocked card makes it the one watch worn next run).
## Esc or Back closes it.

signal closed

## True on the watch rack: locked cards are disabled, a press picks the worn watch.
@export var picking: bool = false

@onready var _grid: Container = $Grid
@onready var _back: Button = $Back
@onready var _stats: Label = get_node_or_null("Stats")


func _ready() -> void:
	_back.pressed.connect(close)
	var replay := get_node_or_null(^"ReplayIntro") as Button  # Collectibles only
	if replay:
		replay.pressed.connect(GameState.go_to_intro)
	for card: WatchCard in _cards():
		card.picked.connect(_on_picked)


func open() -> void:
	var focus: Control = _back
	for card: WatchCard in _cards():
		card.refresh()
		card.disabled = picking and not card.is_unlocked()
		if picking and card.is_unlocked() and card.unlock.watch == Unlocks.selected_watch():
			focus = card
	if _stats:
		_stats.text = _stats_text()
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
	if not picking or not Unlocks.is_unlocked(unlock):
		return
	Unlocks.select(unlock)
	AudioManager.play(&"menu_click")
	close()


func _stats_text() -> String:
	var s: Dictionary = Unlocks.stats
	var found := Unlocks.unlocked_watches().size()
	var fastest: String = "-" if s.fastest_room <= 0.0 else "%.1f s" % s.fastest_room
	return "Watches %d / %d     Runs %d     Wins %d     Bosses %d     Best score %d     Fastest room %s     Banked cogs %d" % [
		found, Unlocks.LIST.unlocks.size(), s.runs, s.wins, s.bosses_beaten, s.best_score, fastest, Unlocks.banked]
