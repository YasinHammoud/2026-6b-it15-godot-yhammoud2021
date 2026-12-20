class_name RiverSplash
extends Node2D
## The dry floor is no hiding place: after `DRY_TIME` s off the water the floor under the
## player darkens for `WARNING` s, then a wide splash lands on them. Walking back into a band
## calls it off. It is water, not a bullet: a dash doesn't avoid it and it costs no tick. It
## shoves the player into the nearest band and soaks them (Player.soak), so the current wins.

const DRY_TIME: float = 1.5
const WARNING: float = 0.5
const SOAK_TIME: float = 2.0
const SHOVE_SPEED: float = 300.0
const SHOVE_MAX: float = 0.4
## How deep into the band the shove carries the player.
const SHOVE_DEPTH: float = 12.0
const SPLASH_FPS: float = 14.0

var _dry: float = 0.0
## >= 0: the floor is darkening, seconds since it started.
var _warn: float = -1.0
var _shove_left: float = 0.0
var _shove_to: Vector2
var _anim: float = -1.0

@onready var _warning: Sprite2D = $Warning
@onready var _splash: Sprite2D = $Splash


func _ready() -> void:
	_warning.hide()
	_splash.hide()


## `river` finds the nearest water; `on` is false while nothing may happen (entrance, pause).
func tick(delta: float, player: Player, river: River, on: bool) -> void:
	_shove(delta, player)
	if not on or player == null:
		_dry = 0.0
		_call_off()
		return
	if river.in_band(player.global_position):
		_dry = 0.0
		_call_off()
		return
	_dry += delta
	if _warn < 0.0 and _dry >= DRY_TIME:
		_warn = 0.0
		_warning.show()
	if _warn < 0.0:
		return
	_warn += delta
	_warning.global_position = player.global_position
	_warning.modulate.a = lerpf(0.4, 1.0, clampf(_warn / WARNING, 0.0, 1.0))
	if _warn >= WARNING:
		_land(player, river)


func is_warning() -> bool:
	return _warn >= 0.0


func _call_off() -> void:
	_warn = -1.0
	_warning.hide()


func _land(player: Player, river: River) -> void:
	_call_off()
	_dry = 0.0
	_splash.global_position = player.global_position
	_splash.frame = 0
	_splash.show()
	_anim = 0.0
	player.soak(SOAK_TIME)
	var water: Vector2 = river.nearest_water(player.global_position)
	_shove_to = water + (water - player.global_position).normalized() * SHOVE_DEPTH
	_shove_left = SHOVE_MAX
	AudioManager.play(&"bucket_pour")
	Fx.shake(self, &"volley")


## Carries the player into the water; a dash doesn't get out of it.
func _shove(delta: float, player: Player) -> void:
	if _shove_left <= 0.0 or player == null:
		return
	_shove_left -= delta
	var to_go: Vector2 = _shove_to - player.global_position
	if to_go.length() < 2.0:
		_shove_left = 0.0
		return
	player.move_and_collide(to_go.limit_length(SHOVE_SPEED * delta))


func _process(delta: float) -> void:
	if _anim < 0.0:
		return
	_anim += delta * SPLASH_FPS
	if int(_anim) >= _splash.hframes:
		_anim = -1.0
		_splash.hide()
		return
	_splash.frame = int(_anim)
