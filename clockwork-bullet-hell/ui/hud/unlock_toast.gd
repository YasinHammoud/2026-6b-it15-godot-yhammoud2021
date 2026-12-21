class_name UnlockToast
extends CenterContainer
## Banner at the top of the screen for watch collection news from the Unlocks
## autoload: a watch unlocked, a folio, boss part or feat gained, a recipe
## complete, a new codex page (an enemy, boss or fitting met for the first time). Several in a row queue up. Placed in the HUD and in the workshop.
## The frame is a PanelContainer, so it grows to fit the text and stays centred.

@export var show_time: float = 2.5
@export var fade_time: float = 0.3

var _queue: Array[Array] = []
var _busy: bool = false

@onready var _icon: TextureRect = $Frame/Row/Icon
@onready var _title: Label = $Frame/Row/Text/Title
@onready var _name: Label = $Frame/Row/Text/Name
@onready var _frame: Control = $Frame


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	Unlocks.unlocked.connect(func(u: WatchUnlock) -> void:
		_push(u.watch.icon, "WATCH UNLOCKED", u.watch.display_name))
	Unlocks.folio_found.connect(func(u: WatchUnlock) -> void:
		_push(null, "CODEX FOLIO FOUND", tr("\"%s\"") % tr(u.hint)))
	Unlocks.page_found.connect(func(p: StoryEntry) -> void:
		_push(p.icon, tr(p.title).to_upper(), "Read it in the codex"))
	Unlocks.codex_entry_found.connect(func(subject: Resource) -> void:
		_push(CodexInfo.picture(subject), "NEW CODEX PAGE", tr(CodexInfo.title(subject))))
	Unlocks.part_found.connect(func(p: PartData) -> void:
		_push(p.icon, "BOSS PART", p.display_name))
	Unlocks.feat_done.connect(func(u: WatchUnlock) -> void:
		if u.is_crafted():  # a tier 1 feat unlocks the watch, which has its own toast
			_push(null, "FEAT DONE", tr("\"%s\"") % tr(u.hint)))
	Unlocks.ready_to_craft.connect(func(_u: WatchUnlock) -> void:
		_push(null, "A RECIPE IS COMPLETE", "Assemble it at the workshop bench"))


func _push(icon: Texture2D, title: String, text: String) -> void:
	_queue.append([icon, title, text])
	if not _busy:
		_next()


func _next() -> void:
	if _queue.is_empty():
		_busy = false
		hide()
		return
	_busy = true
	var item: Array = _queue.pop_front()
	_icon.texture = item[0]
	_icon.visible = item[0] != null
	_title.text = item[1]
	_name.text = item[2]
	_frame.reset_size()  # shrink back after a longer banner
	modulate.a = 0.0
	show()
	AudioManager.play(&"unlock")
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, fade_time)
	tween.tween_interval(show_time)
	tween.tween_property(self, "modulate:a", 0.0, fade_time)
	tween.tween_callback(_next)
