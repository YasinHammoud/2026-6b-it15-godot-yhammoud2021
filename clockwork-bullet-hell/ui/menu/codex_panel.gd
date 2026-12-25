class_name CodexPanel
extends Control
## The codex ("Collectibles" in the main menu, the lectern in the workshop): one tab
## per kind of find, each a scrolling grid of placed CodexSlots, and a page on the
## right for the slot that is pointed at. Esc or Back closes it.

signal closed

## Where the page starts and ends for a long read (no picture, no button).
const LONG_NAME_TOP: float = 0.0
const LONG_TOP: float = 28.0
const LONG_BOTTOM: float = 240.0
## Px per second the right stick scrolls the page.
const SCROLL_SPEED: float = 220.0

## The slot whose page has the "Replay intro" button.
@export var replay_slot: CodexSlot
## The same for the ending.
@export var ending_slot: CodexSlot
## Off in the pause menu: a replay would leave the run.
@export var can_replay: bool = true

var _slots: Array[CodexSlot] = []
var _shown: CodexSlot
## Part of a pixel left over from scrolling with the stick.
var _scroll_rest: float = 0.0

@onready var _tabs: TabContainer = $Tabs
@onready var _page_box: Control = $Page
@onready var _picture: CodexPicture = $Page/PictureBox/Picture
@onready var _name: Label = $Page/Name
@onready var _scroll: ScrollContainer = $Page/Scroll
@onready var _info: Label = $Page/Scroll/Text/Info
@onready var _lore: Label = $Page/Scroll/Text/Lore
@onready var _replay: Button = $Page/Replay
@onready var _stats: Label = $Stats
## The placed page: top of the name, top and bottom of the text.
@onready var _name_top: float = _name.position.y
@onready var _text_top: float = _scroll.position.y
@onready var _text_bottom: float = _scroll.position.y + _scroll.size.y


func _ready() -> void:
	$Back.pressed.connect(close)
	_replay.pressed.connect(_on_replay)
	_tabs.tab_changed.connect(func(_tab: int) -> void: _show_first())
	for node in _tabs.find_children("*", "CodexSlot"):
		_slots.append(node)
		(node as CodexSlot).shown.connect(_show_page)


func open() -> void:
	for slot in _slots:
		slot.refresh()
	_stats.text = _stats_text()
	show()
	_show_first()


func close() -> void:
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and Pad.switch_tab(event, _tabs):
		get_viewport().set_input_as_handled()
		return
	if visible and (event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel")):
		get_viewport().set_input_as_handled()
		close()


## A controller reads on with the right stick (the left one picks the slots).
func _process(delta: float) -> void:
	if not is_visible_in_tree() or not Pad.active:
		return
	_scroll_rest += Pad.aim_stick().y * SCROLL_SPEED * delta
	_scroll.scroll_vertical += int(_scroll_rest)
	_scroll_rest -= int(_scroll_rest)


func _show_first() -> void:
	if not is_visible_in_tree():
		return
	for slot in _slots:
		if _tabs.get_current_tab_control().is_ancestor_of(slot):
			slot.grab_focus()
			_show_page(slot)
			return


func _show_page(slot: CodexSlot) -> void:
	var subject := slot.subject
	var known := CodexInfo.is_known(subject)
	_picture.show_texture(CodexInfo.picture(subject), known)
	_name.text = CodexInfo.title(subject) if known else "???"
	_info.text = CodexInfo.info(subject) if known else CodexInfo.hint(subject)
	_info.visible = _info.text != ""
	_lore.text = CodexInfo.lore(subject) if known else ""
	_shown = slot
	_replay.visible = can_replay and known and slot in [replay_slot, ending_slot]
	_replay.text = "Replay ending" if slot == ending_slot else "Replay intro"
	_lay_out(known and subject is StoryEntry and (subject as StoryEntry).long_read)
	_scroll.scroll_vertical = 0


func _lay_out(long: bool) -> void:
	($Page/PictureBox as Control).visible = not long
	_name.position.y = LONG_NAME_TOP if long else _name_top
	_scroll.position.y = LONG_TOP if long else _text_top
	_scroll.size.y = (LONG_BOTTOM if long else _text_bottom) - _scroll.position.y
	_lore.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if long else HORIZONTAL_ALIGNMENT_CENTER


func _on_replay() -> void:
	if _shown == ending_slot:
		GameState.replay_ending()
	else:
		GameState.go_to_intro()


func _stats_text() -> String:
	var s: Dictionary = Unlocks.stats
	var known: int = _slots.filter(func(slot: CodexSlot) -> bool: return CodexInfo.is_known(slot.subject)).size()
	var fastest: String = "-" if s.fastest_room <= 0.0 else "%.1f s" % s.fastest_room
	if TranslationServer.get_locale() == "de":
		fastest = fastest.replace(".", ",")
	return tr("Found %d / %d    Runs %d    Wins %d    Bosses %d\nBest score %d    Fastest room %s    Cogs %d") % [
		known, _slots.size(), s.runs, s.wins, s.bosses_beaten, s.best_score, fastest, Unlocks.banked]
