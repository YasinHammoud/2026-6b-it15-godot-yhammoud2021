class_name Hud
extends CanvasLayer
## In-game HUD: wristwatch health, equipped watch and centre messages.

@onready var _wristwatch: Wristwatch = $Wristwatch
@onready var _watch_label: Label = $WatchLabel
@onready var _message: Label = $Message


func bind(player: Player) -> void:
	_wristwatch.bind(player.health)
	var watch: WatchData = player.watch_slot.watch
	if watch:
		_watch_label.text = "[Q] %s  -%d tick\n%s" % [watch.display_name, watch.tick_cost, watch.description]
	player.watch_slot.failed.connect(_on_watch_failed)
	_message.hide()


func show_message(text: String) -> void:
	_message.text = text
	_message.show()


func _on_watch_failed() -> void:
	var tween := create_tween()
	_watch_label.modulate = Color(1.0, 0.3, 0.2)
	tween.tween_property(_watch_label, "modulate", Color.WHITE, 0.4)
