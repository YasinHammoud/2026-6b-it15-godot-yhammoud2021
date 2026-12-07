class_name UnlockToast
extends Control
## Banner at the top of the screen when a watch unlocks or a sealed case is
## found (from the Unlocks autoload). Several in a row queue up.

@export var show_time: float = 2.5
@export var fade_time: float = 0.3

var _queue: Array[Array] = []
var _busy: bool = false

@onready var _icon: TextureRect = $Icon
@onready var _title: Label = $Title
@onready var _name: Label = $Name


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	Unlocks.unlocked.connect(func(u: WatchUnlock) -> void:
		_push(u.watch.icon, "WATCH UNLOCKED", u.watch.display_name))
	Unlocks.case_found.connect(func(_u: WatchUnlock) -> void:
		_push(null, "SEALED WATCH CASE", "Win the run to open it"))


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
	modulate.a = 0.0
	show()
	AudioManager.play(&"unlock")
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, fade_time)
	tween.tween_interval(show_time)
	tween.tween_property(self, "modulate:a", 0.0, fade_time)
	tween.tween_callback(_next)
