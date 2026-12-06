extends Label
## Shows frames per second in a corner (Settings > Video > Show FPS).


func _process(_delta: float) -> void:
	text = "%d FPS" % Engine.get_frames_per_second()
