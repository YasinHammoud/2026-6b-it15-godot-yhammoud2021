class_name TimedEnemy
extends Enemy
## Base for enemies with a telegraphed attack cycle: WAIT -> WINDUP -> attack -> RECOVER -> WAIT.
## Timings are in EnemyData's "Timed attack" group. Subclasses override the _on_* hooks,
## `_update()` for per-frame visuals and `_move()` for walking. The BulletEmitter stays
## inactive; subclasses fire through it themselves.

enum Phase { WAIT, WINDUP, RECOVER }

## Two timed enemies never start a wind-up closer together than this, so attacks come
## one after another instead of all at once.
const ATTACK_GAP: float = 0.35

static var _last_windup_ms: int = -100000

var phase: Phase = Phase.WAIT
var _timer: float = 0.0
## Waits this many times faster between attacks until the given physics frame (Drum Major).
var _hurry_rate: float = 1.0
var _hurry_until: int = -1


func _ready() -> void:
	super()
	_timer = data.cooldown * randf_range(0.5, 1.0)  # stagger enemies
	_on_wait()


func _physics_process(delta: float) -> void:
	var player := _target()
	if player:
		_brain.tick(delta * TimeWarp.enemy_scale(), player)
	_move_smooth(_move(player) if player else Vector2.ZERO, delta)
	delta *= TimeWarp.enemy_scale()
	if player == null:
		return
	_timer -= delta * pace()
	match phase:
		Phase.WAIT:
			if _timer <= 0.0 and _can_start_attack(player):
				_last_windup_ms = Time.get_ticks_msec()
				_set_phase(Phase.WINDUP, data.windup_time)
				_on_windup()
		Phase.WINDUP:
			if _timer <= 0.0:
				_on_attack()
				_set_phase(Phase.RECOVER, data.recover_time)
		Phase.RECOVER:
			if _timer <= 0.0:
				_set_phase(Phase.WAIT, data.cooldown)
				_on_wait()
	_update(delta, player)


## Hits during the wind-up deal `windup_damage_multiplier` times the damage.
func take_hit(amount: int) -> bool:
	if phase == Phase.WINDUP:
		amount = ceili(amount * data.windup_damage_multiplier)
	return super(amount)


## Called every physics frame by a Drum Major close by. Two of them don't add up.
func hurry(rate: float) -> void:
	_hurry_rate = rate
	_hurry_until = Engine.get_physics_frames() + 1


## How fast its clock runs now: only the wait is hurried, never a warning.
func pace() -> float:
	return _hurry_rate if phase == Phase.WAIT and Engine.get_physics_frames() <= _hurry_until else 1.0


## True in the last `lock_time` seconds of the wind-up.
func is_locked() -> bool:
	return phase == Phase.WINDUP and _timer <= data.lock_time


## Share of the wind-up that has passed (0..1).
func windup_progress() -> float:
	if phase != Phase.WINDUP or data.windup_time <= 0.0:
		return 0.0
	return clampf(1.0 - _timer / data.windup_time, 0.0, 1.0)


func _set_phase(new_phase: Phase, time: float) -> void:
	phase = new_phase
	_timer = time


func _target() -> Node2D:
	var player := foe()
	return player if player != null and player.visible else null


func _in_range(player: Node2D) -> bool:
	return data.trigger_range <= 0.0 or global_position.distance_to(player.global_position) <= data.trigger_range


## Wind-up starts only in range, with a clear shot, not too close, and not right
## after another enemy started one.
func _can_start_attack(player: Node2D) -> bool:
	if Time.get_ticks_msec() - _last_windup_ms < ATTACK_GAP * 1000.0:
		return false
	var distance: float = global_position.distance_to(player.global_position)
	return _in_range(player) and can_see_player() and distance >= data.min_attack_distance


func _move(_player: Node2D) -> Vector2:
	return Vector2.ZERO


func _on_wait() -> void:
	pass


func _on_windup() -> void:
	pass


func _on_attack() -> void:
	pass


func _update(_delta: float, _player: Node2D) -> void:
	pass
