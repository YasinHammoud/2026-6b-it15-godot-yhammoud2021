@tool
class_name SteamVent
extends Hazard
## Floor grate that blasts a short column of steam on its beat. The grate glows red one beat
## before (WARN) and the `Steam` sprite shows while it hurts.

@onready var _steam: CanvasItem = $Steam


func _show_state(s: State) -> void:
	super(s)
	_steam.visible = s == State.ACTIVE
