class_name MiniBoss
extends Boss
## A miniboss: takes over a fight room by surprise (FloorSurprises). It works like a boss
## (phases, governor, health bar) but is not the floor's boss: no gear stair, no part, no
## boss statistics. It winds itself up for `wake_time` seconds, unhurt and without
## attacking, then `_fight` runs. Each miniboss is a script of its own.

## The entrance is over: the fight starts.
signal woke

@export var wake_time: float = 1.2

var _wake_left: float = 0.0
var _clicks: int = 0
var _rest: Vector2


func _ready() -> void:
	super()
	_wake_left = wake_time
	health.invincible = true
	_rest = _body.position


func is_waking() -> bool:
	return _wake_left > 0.0


func _physics_process(delta: float) -> void:
	delta *= TimeWarp.enemy_scale()
	if is_waking():
		_wind_up(delta)
		return
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	if player != null and player.visible and health.is_alive():
		_fight(delta, player)


## One step of its fight. `delta` is already slowed by slow-time watches.
func _fight(_delta: float, _player: Node2D) -> void:
	pass


## The entrance: it trembles more and more while its spring clicks tighter.
func _wind_up(delta: float) -> void:
	_wake_left -= delta
	var tight: float = 1.0 - maxf(_wake_left, 0.0) / wake_time
	if tight * 7.0 > _clicks:
		_clicks += 1
		AudioManager.play(&"gear_click", -6.0 + _clicks)
	_body.position = _rest + Vector2(roundf(sin(tight * 90.0) * 1.6 * tight), 0.0)
	if _wake_left <= 0.0:
		_body.position = _rest
		health.invincible = false
		AudioManager.play(&"boss_phase", -4.0)
		Fx.shake(self, &"boss_phase")
		woke.emit()
