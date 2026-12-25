class_name DevPanel
extends Control
## Dev builds only (main menu "Test Arena", removed in release builds): pick
## enemies and bosses with how many of each, a watch and god mode, then Fight
## drops you into scenes/dev/test_arena.tscn. One placed DevPickRow per type.

signal closed

## Same order as the items of `Watch` (an OptionButton); item 0 is "Workshop pick" (null).
@export var watches: Array[Resource] = []
## Same order as the items of `Gun`; item 0 is "Workshop gun" (null).
@export var guns: Array[Resource] = []
## Same order as the items of `Fitting` after item 0 ("No fittings"); then "All", then "All, tuned".
@export var fittings: Array[FittingData] = []

@onready var _fight: Button = $Buttons/Fight
@onready var _watch: OptionButton = $Watch
@onready var _gun: OptionButton = $Gun
@onready var _fitting: OptionButton = $Fitting
@onready var _god: CheckBox = $GodMode
@onready var _overwound: CheckBox = $Overwound
@onready var _unlock_all: CheckBox = $Buttons/UnlockAll


func _ready() -> void:
	_fight.pressed.connect(_on_fight)
	$Buttons/Clear.pressed.connect(_clear)
	$Buttons/Back.pressed.connect(close)
	_unlock_all.toggled.connect(Unlocks.dev_unlock_all)


func open() -> void:
	var last: PracticeSetup = GameState.last_practice
	if last:
		for row: DevPickRow in _rows():
			var counts: Dictionary = last.bosses if row.boss else last.enemies
			row.count = counts.get(row.scene, 0) if row.arena == "" else int(row.arena == last.arena)
		_watch.selected = maxi(watches.find(last.watch), 0)
		_gun.selected = maxi(guns.find(last.gun), 0)
		_fitting.selected = last.fitting_choice
		_god.button_pressed = last.god_mode
		_overwound.button_pressed = last.overwound
	_unlock_all.set_pressed_no_signal(Unlocks.dev_unlocked)
	show()
	_fight.grab_focus()


func close() -> void:
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		close()


func _on_fight() -> void:
	var setup := PracticeSetup.new()
	for row: DevPickRow in _rows():
		if row.arena != "" and row.count > 0:
			setup.arena = row.arena
		elif row.scene and row.count > 0:
			(setup.bosses if row.boss else setup.enemies)[row.scene] = row.count
	setup.watch = watches[_watch.selected] as WatchData if _watch.selected < watches.size() else null
	setup.gun = guns[_gun.selected] as GunData if _gun.selected < guns.size() else null
	setup.fitting_choice = _fitting.selected
	if _fitting.selected > fittings.size() + 1:
		setup.fittings = Array(fittings.map(func(f: FittingData) -> FittingData: return f.tuned if f.tuned else f), TYPE_OBJECT, &"Resource", FittingData)
	elif _fitting.selected > fittings.size():
		setup.fittings = fittings.duplicate()
	elif _fitting.selected > 0:
		setup.fittings = [fittings[_fitting.selected - 1]]
	setup.god_mode = _god.button_pressed
	setup.overwound = _overwound.button_pressed
	GameState.go_to_arena(setup)


func _clear() -> void:
	for row: DevPickRow in _rows():
		row.count = 0


func _rows() -> Array[DevPickRow]:
	var rows: Array[DevPickRow] = []
	for node in find_children("*", "", true, false):
		if node is DevPickRow:
			rows.append(node)
	return rows
