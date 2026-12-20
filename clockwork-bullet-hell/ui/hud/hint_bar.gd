class_name HintBar
extends CenterContainer
## Low on the screen: explains a thing the first time you ever meet it in a run (the shop,
## the stopped clock, a full watch...). Every HintData of `hints` shows once per save
## (Unlocks, "hint_<id>") and waits until the fight is over, unless it helps in one.

@export var hints: Array[HintData] = []
## It stays this long, plus `time_per_letter` for every letter.
@export var show_time: float = 2.5
@export var time_per_letter: float = 0.05
@export var fade_time: float = 0.3
## Its top edge when the player stands low on the screen, so it never covers them.
@export var high: float = 44.0

var _player: Player
var _room: Room
var _rooms_entered: int = 0
var _queue: Array[HintData] = []
var _shown: HintData

@onready var _text: Label = $Frame/Text
@onready var _low: float = position.y


func _ready() -> void:
	hide()
	Pad.changed.connect(_write)
	Settings.changed.connect(_write)  # another key or language
	GameState.state_changed.connect(_on_state_changed)


func bind(player: Player) -> void:
	_player = player
	player.watch_slot.wind_changed.connect(func(wind: float) -> void:
		if wind >= 1.0:
			give(&"wound"))
	GameState.cogs_changed.connect(func(cogs: int) -> void:
		if cogs > 0:
			give(&"cogs"))


## The player came into `room` (Stage): what there is to know about it.
func enter_room(room: Room) -> void:
	_room = room
	_rooms_entered += 1
	if _rooms_entered == 2:
		give(&"map")
	if room is BellRoom:
		give(&"bell")
	elif room.has_node(^"Props/TimeLender"):
		give(&"lender")
	elif room.has_node(^"Props/StoppedClock"):
		give(&"clock")
	elif not room.find_children("*", "ShopPedestal").is_empty():
		give(&"shop")


## Shows hint `id` as soon as it fits, unless it was ever shown.
func give(id: StringName) -> void:
	if GameState.practice != null or Unlocks.has_seen(_key(id)):
		return
	for hint in hints:
		if hint.id == id and hint != _shown and not hint in _queue:
			_queue.append(hint)


func _process(_delta: float) -> void:
	if _player == null:
		return
	var near: Variant = (_player.get_node(^"Interactor") as Interactor).target
	if is_instance_valid(near) and near is FittingPickup and near.loan == 0:  # the lender explains his own
		give(&"fitting")
	if _shown == null:
		_next()


## Out of the way of the pause menu and the run's end.
func _on_state_changed(state: int) -> void:
	visible = _shown != null and state == GameState.State.PLAYING


func _next() -> void:
	var fighting: bool = _room != null and _room.enemies_left > 0
	for hint in _queue:
		if fighting and not hint.in_fights:
			continue
		_queue.erase(hint)
		_show_hint(hint)
		return


func _show_hint(hint: HintData) -> void:
	_shown = hint
	Unlocks.mark_seen(_key(hint.id))
	_write()
	position.y = high if _player.get_global_transform_with_canvas().origin.y > _low - 60.0 else _low
	modulate.a = 0.0
	show()
	var tween := create_tween()
	tween.tween_property(self, ^"modulate:a", 1.0, fade_time)
	tween.tween_interval(show_time + _text.text.length() * time_per_letter)
	tween.tween_property(self, ^"modulate:a", 0.0, fade_time)
	tween.tween_callback(_done)


func _done() -> void:
	_shown = null
	hide()


func _write() -> void:
	if _shown == null:
		return
	_text.text = Settings.fill_keys(_shown.text)


static func _key(id: StringName) -> StringName:
	return StringName("hint_" + id)
