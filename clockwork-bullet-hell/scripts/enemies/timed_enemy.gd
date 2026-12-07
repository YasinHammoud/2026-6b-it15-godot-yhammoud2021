class_name TimedEnemy
extends Enemy
## Base for enemies with a telegraphed attack cycle: WAIT -> WINDUP -> attack -> RECOVER -> WAIT.
## Timings are in EnemyData's "Timed attack" group. Subclasses override the _on_* hooks,
## `_update()` for per-frame visuals and `_move()` for walking. The BulletEmitter stays
## inactive; subclasses fire through it themselves.

enum Phase { WAIT, WINDUP, RECOVER }

var phase: Phase = Phase.WAIT
var _timer: float = 0.0


func _ready() -> void:
	super()
	_timer = data.cooldown * randf_range(0.5, 1.0)  # stagger enemies
	_on_wait()


func _physics_process(delta: float) -> void:
	delta *= TimeWarp.enemy_scale()
	var player := _target()
	velocity = _move(player) * TimeWarp.enemy_scale() if player else Vector2.ZERO
	move_and_slide()
	if player == null:
		return
	_timer -= delta
	match phase:
		Phase.WAIT:
			if _timer <= 0.0 and _in_range(player):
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
	var player := get_tree().get_first_node_in_group("player") as Node2D
	return player if player != null and player.visible else null


func _in_range(player: Node2D) -> bool:
	return data.trigger_range <= 0.0 or global_position.distance_to(player.global_position) <= data.trigger_range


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
