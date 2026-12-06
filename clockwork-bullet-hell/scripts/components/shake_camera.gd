class_name ShakeCamera
extends Camera2D
## Camera with screenshake. Anything can shake it by name:
##   get_tree().call_group(&"shake_camera", &"shake_event", &"player_hit")
## Strengths are pixels of the strongest offset; a shake fades out by itself.

## Set by Settings: 0 = no shake, 1 = normal (applies to every camera).
static var shake_scale: float = 1.0

@export var player_hit: float = 5.0
@export var enemy_death: float = 1.5
@export var boss_hit: float = 0.8
@export var boss_phase: float = 8.0
@export var boss_death: float = 10.0
@export var ram_stun: float = 7.0
@export var volley: float = 1.5
@export var watch_ability: float = 2.0
## How fast a shake fades (strength lost per second, as a fraction of 1).
@export var decay: float = 3.0
@export var max_offset: float = 10.0

var _trauma: float = 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group(&"shake_camera")
	_rng.randomize()


func shake_event(event_name: StringName) -> void:
	shake(float(get(event_name)) if event_name in self else 0.0)


## Adds a shake of `strength` pixels (stronger shakes win over weaker ones).
func shake(strength: float) -> void:
	strength *= shake_scale
	if strength <= 0.0:
		return
	_trauma = maxf(_trauma, clampf(strength / max_offset, 0.0, 1.0))


func _process(delta: float) -> void:
	if _trauma <= 0.0:
		offset = Vector2.ZERO
		return
	_trauma = maxf(_trauma - decay * delta, 0.0)
	var amount: float = _trauma * _trauma * max_offset
	offset = Vector2(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-1.0, 1.0)) * amount