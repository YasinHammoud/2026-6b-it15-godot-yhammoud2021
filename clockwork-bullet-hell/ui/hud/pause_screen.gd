class_name PauseScreen
extends Control
## Placed hidden in the HUD: everything the play HUD leaves out. Menu buttons,
## run stats (score, cogs, room), the full fitting list and the controls, which
## follow the player's key bindings. The HUD shows it while paused.

signal settings_requested
signal codex_requested

## Action -> name in the controls list, in this order.
const CONTROLS: Dictionary[StringName, String] = {
	&"shoot": "Shoot", &"reload": "Reload", &"dash": "Dash",
	&"watch_ability": "Watch", &"interact": "Use", &"map": "Map",
	&"pause": "Pause", &"restart": "Restart",
}

var _room_text: String = ""

@onready var _resume: Button = $Menu/Resume
@onready var _stats: Label = $Menu/Stats
@onready var _watch_name: Label = $Fittings/List/WatchName
@onready var _watch_desc: Label = $Fittings/List/WatchDesc
@onready var _fittings: PauseFittings = $Fittings
@onready var _names: Label = $Controls/Columns/Names
@onready var _keys: Label = $Controls/Columns/Keys


func _ready() -> void:
	_resume.pressed.connect(GameState.toggle_pause)
	$Menu/Restart.pressed.connect(GameState.restart)
	$Menu/Collectibles.pressed.connect(codex_requested.emit)
	$Menu/Settings.pressed.connect(settings_requested.emit)
	$Menu/MainMenu.pressed.connect(GameState.go_to_menu)
	Settings.changed.connect(_update_controls)
	Pad.changed.connect(_update_controls)
	_update_controls()


## The language was switched: texts put together in code are built again.
func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_update_stats()


func bind(fittings: FittingSlots) -> void:
	_fittings.bind(fittings)


func set_room_text(text: String) -> void:
	_room_text = text
	_update_stats()


func set_watch(watch: WatchData) -> void:
	_watch_name.text = watch.display_name if watch else ""
	_watch_desc.text = watch.description if watch else ""


func open() -> void:
	_update_stats()
	show()
	_resume.grab_focus()


func _update_stats() -> void:
	_stats.text = tr("Score %d\nCogs %d\n%s") % [GameState.score, GameState.cogs, tr(_room_text)]


func _update_controls() -> void:
	var k: Callable = Settings.action_label
	var names: PackedStringArray = [tr("Move")]
	var keys: PackedStringArray = [k.call(&"move_up") + k.call(&"move_left") + k.call(&"move_down") + k.call(&"move_right")]
	if Pad.active:
		names.append(tr("Aim"))
		keys = [k.call(&"move_up"), k.call(&"aim_up")]
	for action: StringName in CONTROLS:
		if Pad.active and action == &"restart":
			continue  # no shortcut on a controller, see GameState
		names.append(tr(CONTROLS[action]))
		keys.append(k.call(action))
	_names.text = "\n".join(names)
	_keys.text = "\n".join(keys)
