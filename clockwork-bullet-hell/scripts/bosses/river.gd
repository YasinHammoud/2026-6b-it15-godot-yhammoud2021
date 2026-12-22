class_name River
extends Node2D
## The Water Wheel's river: three shallow bands across the floor, placed as `RiverBand`s with
## dry strips between them. In a band the water carries the player along a slant (a dash
## ignores it) and, in the last phase, the enemy bullets too. It never hurts, but standing on
## dry floor too long brings a splash (`RiverSplash`). `way` is 1 for right.

## Seconds until the water runs at full speed again.
const RAMP: float = 0.3
## The way water flows with `way` 1: to the right and down, away from the wheel (1 down for
## 2 across, as the arrows show). The other way it runs up to the left, towards it.
const SLANT: Vector2 = Vector2(0.894427, 0.447214)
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
## False while the dry floor must stay safe (the entrance, a pause).
var splashes: bool = true
var _stopped: bool = false
var _speed: float = 0.0
var _at: Vector2
var _player: Player

@onready var _bands: Array[Node] = $Bands.get_children()
@onready var _channel: WaterChannel = $Channel
@onready var _splash: RiverSplash = $Splash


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
		(_bands[i] as RiverBand).roll(_flow(i) * delta)  # the foam shows the slant too
	_player = player
	if player:
		player.drift = flow_at(player.global_position)
	_splash.tick(scaled, player if player and player.visible else null, self, splashes)
	if bullet_share <= 0.0:
		return
	for bullet: Node2D in get_tree().get_nodes_in_group(&"enemy_bullets"):
		if not bullet.is_in_group(STRAIGHT):
			var flow: Vector2 = flow_at(bullet.global_position) * bullet_share
			bullet.global_position += flow * delta
			(bullet as Bullet).carried = flow


## How fast and where the water there carries things, px/s (zero on dry floor).
func flow_at(point: Vector2) -> Vector2:
	for i in _bands.size():
		if (_bands[i] as RiverBand).holds(point):
			return _flow(i)
	return Vector2.ZERO


func in_band(point: Vector2) -> bool:
	for band: RiverBand in _bands:
		if band.holds(point):
			return true
	return false


## The closest point of any band to `point`.
func nearest_water(point: Vector2) -> Vector2:
	var best: Vector2 = point
	var best_distance: float = INF
	for band: RiverBand in _bands:
		var rect := Rect2(band.global_position, band.size)
		var near := point.clamp(rect.position, rect.end)
		if point.distance_to(near) < best_distance:
			best_distance = point.distance_to(near)
			best = near
	return best


func _flow(index: int) -> Vector2:
	return SLANT * way * _side(index) * strength * _speed


func _side(index: int) -> float:
	return -1.0 if split and index == 1 else 1.0


## Entrance: the bands fill up, 0 to 1.
func reveal(share: float) -> void:
	for i in _bands.size():
		(_bands[i] as RiverBand).modulate.a = clampf(share * 2.0 - i * 0.5, 0.0, 1.0)
