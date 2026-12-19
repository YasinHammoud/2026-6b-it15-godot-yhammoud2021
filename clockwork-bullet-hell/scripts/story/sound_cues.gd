class_name SoundCues
extends Node
## Sounds of one story page, placed under it: `sound` at each of `times` after the page
## opens, or every `every` seconds for as long as it is shown. Silent when it closes.

@export var sound: StringName = &""
@export var volume_db: float = 0.0
@export var times: Array[float] = []
@export var every: float = 0.0

var _time: float = 0.0
var _next: int = 0

@onready var _page: Control = get_parent() as Control


func _process(delta: float) -> void:
	if not _page.is_visible_in_tree():
		_time = 0.0
		_next = 0
		return
	_time += delta
	if every > 0.0 and _time >= every * (_next + 1) or every <= 0.0 and _next < times.size() and _time >= times[_next]:
		_next += 1
		AudioManager.play(sound, volume_db)
