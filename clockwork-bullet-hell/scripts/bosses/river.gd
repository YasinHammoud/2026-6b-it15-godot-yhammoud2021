class_name River
extends Node2D
## The Water Wheel's river: three shallow bands across the floor, placed as `RiverBand`s with
## dry strips between them. In a band the water carries the player sideways (a dash ignores
## it) and, in the last phase, the enemy bullets too. It never hurts. `way` is 1 for right.

## Seconds until the water runs at full speed again.
const RAMP: float = 0.3
## Space between the top wall and the first dry strip: the channel and the wheel's feet.
const TOP: float = 116.0
const BAND_SHARE: float = 0.24
## Bullets the water doesn't carry: in split bands the gaps of a wave would run away from you
## as fast as you can walk.
const STRAIGHT: StringName = &"straight_drops"

var way: float = 1.0
## 0 = the water stands still, 1 = full speed.
var strength: float = 1.0
## The middle band flows the other way.
var split: bool = false
## Bullets are carried at this share of the player's speed (0 = not at all).
var bullet_share: float = 0.0
var _stopped: bool = false
var _speed: float = 0.0
var _at: Vector2
var _player: Player

@onready var _bands: Array[Node] = $Bands.get_children()
@onready var _channel: WaterChannel = $Channel


func _exit_tree() -> void:
	if is_instance_valid(_player):
		_player.drift = Vector2.ZERO


## Lays the bands over the room's floor.
func fit(floor_rect: Rect2) -> void:
	_at = floor_rect.position
	stay()
	_channel.position = Vector2(floor_rect.size.x / 2.0, 68.0)
	var space: float = floor_rect.size.y - TOP
	var height: float = snappedf(space * BAND_SHARE, 8.0)
	var dry: float = (space - height * _bands.size()) / (_bands.size() + 1)
	for i in _bands.size():
		var band := _bands[i] as RiverBand
		band.position = Vector2(0.0, roundf(TOP + dry + (height + dry) * i))
		band.fit(Vector2(floor_rect.size.x, height))


## It belongs to the wheel but doesn't slide along with it.
func stay() -> void:
	global_position = _at


## The wheel stands still: the water too, and arrows show the way it will flow next.
func stop() -> void:
	_stopped = true
	for i in _bands.size():
		(_bands[i] as RiverBand).show_way(-way * _side(i))


## The wheel turns the other way now.
func start() -> void:
	_stopped = false
	way = -way
	strength = 0.0
	for band: RiverBand in _bands:
		band.hide_way()


func tick(delta: float, speed: float, player: Player) -> void:
	var scaled: float = delta * TimeWarp.enemy_scale()
	_speed = speed * TimeWarp.enemy_scale()
	strength = move_toward(strength, 0.0 if _stopped else 1.0, scaled / (0.15 if _stopped else RAMP))
	for i in _bands.size():
		(_bands[i] as RiverBand).roll(_flow(i) * delta)
	_player = player
	if player:
		player.drift = Vector2(flow_at(player.global_position), 0.0)
	if bullet_share <= 0.0:
		return
	for bullet: Node2D in get_tree().get_nodes_in_group(&"enemy_bullets"):
		if not bullet.is_in_group(STRAIGHT):
			bullet.global_position.x += flow_at(bullet.global_position) * bullet_share * delta


## How fast the water there carries things to the right, px/s (0 on dry floor).
func flow_at(point: Vector2) -> float:
	for i in _bands.size():
		if (_bands[i] as RiverBand).holds(point):
			return _flow(i)
	return 0.0


func _flow(index: int) -> float:
	return way * _side(index) * strength * _speed


func _side(index: int) -> float:
	return -1.0 if split and index == 1 else 1.0


## Entrance: the bands fill up, 0 to 1.
func reveal(share: float) -> void:
	for i in _bands.size():
		(_bands[i] as RiverBand).modulate.a = clampf(share * 2.0 - i * 0.5, 0.0, 1.0)
