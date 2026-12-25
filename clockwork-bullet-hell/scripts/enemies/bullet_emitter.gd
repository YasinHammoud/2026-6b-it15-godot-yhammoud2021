class_name BulletEmitter
extends Node2D
## Fires the patterns of an AttackData in a loop while `active`.
## Patterns: RING (all around), SPIRAL (timed, rotating arms), FAN (aimed at the player),
## CANNON_VOLLEY (from a ring of cannons that turns with this node), SALVO (aimed, one by one).

enum Pattern { RING, SPIRAL, FAN, CANNON_VOLLEY, SALVO }

var attack: AttackData
var active: bool = false

var _fire_timer: float = 1.0
var _next: int = 0
var _spiral_left: int = 0
var _spiral_angle: float = 0.0
var _spiral_timer: float = 0.0
var _salvo_left: int = 0
var _salvo_timer: float = 0.0
## A ring is followed by a second one this much later that fills its gaps (0 = never).
var ring_echo: float = 0.0
var _echo_left: float = 0.0
var _echo_angle: float = 0.0


## Switch attack. first_delay < 0 keeps the current timer.
func set_attack(new_attack: AttackData, first_delay: float = -1.0) -> void:
	attack = new_attack
	_next = 0
	if first_delay >= 0.0:
		_fire_timer = first_delay


func _process(delta: float) -> void:
	delta *= TimeWarp.enemy_scale()
	_update_spiral(delta)
	_update_salvo(delta)
	_update_echo(delta)
	if not active or attack == null or attack.patterns.is_empty():
		return
	_fire_timer -= delta
	if _fire_timer > 0.0:
		return
	_fire_timer = attack.fire_interval
	_perform(attack.patterns[_next % attack.patterns.size()])
	_next += 1


func _perform(pattern: Pattern) -> void:
	match pattern:
		Pattern.RING:
			var offset: float = randf() * TAU
			for i in attack.ring_count:
				fire(offset + TAU * i / attack.ring_count)
			_echo_left = ring_echo
			_echo_angle = offset + PI / attack.ring_count
		Pattern.SPIRAL:
			_spiral_left = attack.spiral_shots
			_spiral_angle = randf() * TAU
			_spiral_timer = 0.0
			_fire_timer += attack.spiral_cooldown
		Pattern.FAN:
			_fan(_aim_angle())
		Pattern.CANNON_VOLLEY:
			_cannon_volley()
			Fx.shake(self, &"volley")
		Pattern.SALVO:
			_salvo_left = attack.salvo_shots
			_salvo_timer = 0.0


## Fires one pattern right now (for enemies that time their own attacks).
func perform(pattern: Pattern) -> void:
	_perform(pattern)


## Fires one fan around `angle` right now (for enemies that lock their aim).
func fire_fan(angle: float) -> void:
	_fan(angle)


## Its next pattern comes no sooner than this.
func hold(time: float) -> void:
	_fire_timer = maxf(_fire_timer, time)


## True while something comes within `time` seconds.
func fires_within(time: float) -> bool:
	return _echo_left > 0.0 or (active and _fire_timer <= time)


## Angle from this emitter to the player.
func aim_angle() -> float:
	return _aim_angle()


## Fires one bullet and returns it (the Clock Scribe launches its bullets later).
func fire(angle: float, from: Vector2 = global_position, speed_scale: float = 1.0) -> Bullet:
	var bullet: Bullet = attack.bullet_scene.instantiate()
	bullet.setup(from, Vector2.RIGHT.rotated(angle) * attack.bullet_speed * speed_scale, attack.bullet_damage)
	var enemy := get_parent() as Enemy
	bullet.shooter = enemy.data if enemy else null
	get_tree().current_scene.add_child(bullet)
	return bullet


func _fan(center: float) -> void:
	var count: int = attack.fan_count
	if count <= 1:
		fire(center)
		return
	var spread: float = deg_to_rad(attack.fan_spread_degrees)
	for i in count:
		fire(center - spread / 2.0 + spread * i / (count - 1))


func _cannon_volley() -> void:
	for i in attack.cannon_count:
		var angle: float = global_rotation + TAU * i / attack.cannon_count
		var muzzle: Vector2 = global_position + Vector2.RIGHT.rotated(angle) * attack.cannon_radius
		for shot in attack.volley_shots:
			fire(angle, muzzle, 1.0 + 0.25 * shot)


func _update_salvo(delta: float) -> void:
	if _salvo_left <= 0 or attack == null or not active:
		return
	_salvo_timer -= delta
	while _salvo_timer <= 0.0 and _salvo_left > 0:
		_salvo_timer += attack.salvo_interval
		fire(_aim_angle(), global_position, 1.3)
		_salvo_left -= 1


func _update_echo(delta: float) -> void:
	if _echo_left <= 0.0:
		return
	_echo_left -= delta
	if _echo_left <= 0.0:
		for i in attack.ring_count:
			fire(_echo_angle + TAU * i / attack.ring_count)


func _update_spiral(delta: float) -> void:
	if _spiral_left <= 0 or attack == null:
		return
	_spiral_timer -= delta
	while _spiral_timer <= 0.0 and _spiral_left > 0:
		_spiral_timer += attack.spiral_interval
		for arm in attack.spiral_arms:
			fire(_spiral_angle + TAU * arm / attack.spiral_arms)
		_spiral_angle += deg_to_rad(attack.spiral_step_degrees)
		_spiral_left -= 1


func _aim_angle() -> float:
	var enemy := get_parent() as Enemy
	var player := enemy.foe() if enemy else get_tree().get_first_node_in_group(&"player") as Node2D
	if player == null:
		return PI / 2.0
	var target: Vector2 = player.global_position
	if attack and attack.lead_target > 0.0 and player is CharacterBody2D:
		var flight: float = global_position.distance_to(target) / maxf(attack.bullet_speed, 1.0)
		target += (player as CharacterBody2D).velocity * flight * attack.lead_target
	return global_position.angle_to_point(target)
