class_name Health
extends Node
## HP counted in watch ticks. Shared by the player and enemies.

signal changed(hp: int, max_hp: int)
signal died
## Emitted when blocked hits are gained or used up.
signal shield_changed(shield: int)

@export var max_hp: int = 12
## Seconds of invulnerability after taking a hit (0 = none).
@export var hit_invuln_time: float = 0.0

var hp: int = 0
## Set by e.g. the dash; while true no damage is taken.
var invincible: bool = false
## Dev test arena only (F1): never takes damage.
var god_mode: bool = false
## Hits that are blocked before HP is lost (e.g. from a Brass Shield pickup).
var shield: int = 0
var _invuln_left: float = 0.0


func _ready() -> void:
	hp = max_hp


func _process(delta: float) -> void:
	if _invuln_left > 0.0:
		_invuln_left -= delta


## Refill to max_hp (call after changing max_hp from data).
func reset() -> void:
	_invuln_left = 0.0
	_set_hp(max_hp)


## A new maximum; HP above it is lost, and a higher one gives none.
func set_max(value: int) -> void:
	max_hp = value
	_set_hp(hp)


func is_alive() -> bool:
	return hp > 0


func is_invulnerable() -> bool:
	return invincible or god_mode or _invuln_left > 0.0


## The short safe time after a hit (also when something else took it), or `seconds` of it.
func start_invulnerable(seconds: float = hit_invuln_time) -> void:
	_invuln_left = maxf(_invuln_left, seconds)


## Returns true if the damage landed.
func take_damage(amount: int) -> bool:
	if is_invulnerable() or not is_alive():
		return false
	_invuln_left = hit_invuln_time
	if shield > 0:
		add_shield(-1)
		return true
	_set_hp(hp - amount)
	return true


## Pay ticks for an ability. You can never spend your last tick.
func spend(amount: int) -> bool:
	if hp <= amount:
		return false
	_set_hp(hp - amount)
	return true


func add_shield(amount: int) -> void:
	shield = maxi(shield + amount, 0)
	shield_changed.emit(shield)


func heal(amount: int) -> void:
	if is_alive():
		_set_hp(mini(hp + amount, max_hp))


## Sets HP directly (e.g. to follow GameState). Does nothing if unchanged.
func set_hp(value: int) -> void:
	if clampi(value, 0, max_hp) != hp:
		_set_hp(value)


func _set_hp(value: int) -> void:
	hp = clampi(value, 0, max_hp)
	changed.emit(hp, max_hp)
	if hp == 0:
		died.emit()
