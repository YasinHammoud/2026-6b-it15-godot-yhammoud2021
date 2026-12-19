class_name HourStrike
extends MechanismAttack
## The numerals light up one after another, clockwise, and each fires a small fan at the
## player. The thirteenth place (`Empty`) strikes in its turn without any light, but never
## at someone standing next to it. The numerals are placed in order: XII, I, II ... XI.

const PLACES: int = 13
const EMPTY: int = 12
const EMPTY_REACH: float = 60.0

var _place: int = 0
var _left: int = 0
var _next: float = 0.0
## Places about to fire, and the seconds left for each.
var _waiting: Dictionary[int, float] = {}

@onready var _numerals: Array[Node] = $Numerals.get_children()
@onready var _empty: Marker2D = $Empty


func start(new_phase: MechanismPhase, _player: Player) -> void:
	super(new_phase, _player)
	_place = randi() % PLACES
	_left = phase.strike_count
	_next = 0.0


func is_busy() -> bool:
	return _left > 0 or not _waiting.is_empty()


func tick(delta: float, player: Player) -> void:
	if not is_busy():
		return
	_next -= delta
	if _left > 0 and _next <= 0.0:
		_next += phase.strike_every
		_left -= 1
		_waiting[_place] = phase.strike_warning
		_light(_place, true)
		_place = (_place + 1) % PLACES
	for place: int in _waiting.keys():
		_waiting[place] -= delta
		if _waiting[place] <= 0.0:
			_waiting.erase(place)
			_light(place, false)
			_fire(place, player)


func stop() -> void:
	_left = 0
	_waiting.clear()
	for place in EMPTY:
		_light(place, false)


func _light(place: int, on: bool) -> void:
	if place == EMPTY:
		return
	var numeral := _numerals[place] as Sprite2D
	numeral.frame_coords.y = 1 if on else 0
	if on:
		AudioManager.play(&"mechanism_hand", -8.0)


func _fire(place: int, player: Player) -> void:
	var from: Vector2 = _empty.global_position if place == EMPTY else (_numerals[place] as Node2D).global_position
	if place == EMPTY and from.distance_to(player.global_position) < EMPTY_REACH:
		return
	var center: float = from.angle_to_point(player.global_position)
	var spread: float = deg_to_rad(phase.strike_spread_degrees)
	for i in phase.strike_shots:
		var angle: float = center + spread * (float(i) / maxi(phase.strike_shots - 1, 1) - 0.5)
		shoot(from, Vector2.from_angle(angle) * phase.strike_speed)
	AudioManager.play(&"chime", -14.0)
