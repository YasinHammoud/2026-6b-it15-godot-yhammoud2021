class_name MovingEgg
extends TimedEnemy
## Moving Egg: al-Rammah's egg "which moves itself and burns", two pans with a rocket inside.
## It skims through the room in long wavy lines, over water too (its collision mask has no
## water), and never heads for the player: every new line passes them on one side. Every
## `attack.repeat_interval` s it leaves a spark that lies there for `trail_time` s. The hit
## that would destroy it lights its last fuel instead: it stops, blinks for `windup_time` s
## (hits pass through) and bursts into a ring of `ring_count` bullets.

## How far the path swings to both sides of its line (radians) and how long one swing takes.
const WAVE: float = 0.6
const WAVE_TIME: float = 1.5
## A new line starts after this many seconds, or at a wall.
const LINE_TIME: float = 3.0
## A line passes the player at least and at most this far away, px.
const PASS_NEAR: float = 45.0
const PASS_FAR: float = 110.0
## Sparks fall this far behind the middle, and never closer than this to the player.
const TAIL: float = 11.0
const SPARK_SPACE: float = 20.0

@export var spark_scene: PackedScene

var _dir: Vector2 = Vector2.ZERO
var _time: float = 0.0
var _line_left: float = 0.0
var _spark_left: float = 0.0


func _ready() -> void:
	super()
	_time = randf() * WAVE_TIME
	_spark_left = data.attack.repeat_interval


## True while it blinks, about to burst.
func is_burning_out() -> bool:
	return phase == Phase.WINDUP


## It has no attack of its own; only its end is one.
func _can_start_attack(_player: Node2D) -> bool:
	return false


func take_hit(amount: int) -> bool:
	if is_burning_out() or not health.is_alive():
		return false
	if amount < health.hp:
		return super(amount)
	_flash = 0.07
	AudioManager.play(&"hit_enemy")
	AudioManager.play(&"watch_tick")
	_set_phase(Phase.WINDUP, data.windup_time)
	return true


func _move(player: Node2D) -> Vector2:
	if is_burning_out():
		return Vector2.ZERO
	var wall: Vector2 = _wall_ahead()
	if _line_left <= 0.0 or wall != Vector2.ZERO:
		_start_line(player, wall)
	return _dir.rotated(sin(_time * TAU / WAVE_TIME) * WAVE) * data.move_speed


## The normal of a wall it runs into, or zero.
func _wall_ahead() -> Vector2:
	for i in get_slide_collision_count():
		var hit := get_slide_collision(i)
		if not hit.get_collider() is CharacterBody2D and _dir.dot(hit.get_normal()) < 0.0:
			return hit.get_normal()
	return Vector2.ZERO


## Heads past the player on a random side; if the wall is in the way it bounces off instead.
func _start_line(player: Node2D, wall: Vector2) -> void:
	_line_left = LINE_TIME * randf_range(0.8, 1.2)
	var to_player: Vector2 = player.global_position - global_position
	var side: Vector2 = to_player.normalized().orthogonal() * (1.0 if randf() < 0.5 else -1.0)
	var line: Vector2 = (to_player + side * randf_range(PASS_NEAR, PASS_FAR)).normalized()
	if to_player.length() < PASS_FAR:
		line = side.rotated(randf_range(-0.4, 0.4))  # already close: past them, not at them
	if wall != Vector2.ZERO and line.dot(wall) < 0.2:
		line = (_dir.bounce(wall) + wall * 0.3).normalized()
	_dir = line


func _on_attack() -> void:
	var count: int = data.attack.ring_count
	var gap: float = emitter.aim_angle() + PI / count  # the player stands in a gap
	for i in count:
		emitter.fire(gap + TAU * i / count)
	health.take_damage(health.hp)


func _update(delta: float, player: Node2D) -> void:
	if is_burning_out():
		_body.scale = Vector2.ONE * (1.0 + 0.2 * windup_progress())
		return
	_time += delta
	_line_left -= delta
	if velocity.length() > 5.0:
		_body.rotation = velocity.angle()
	_spark_left -= delta
	if _spark_left <= 0.0:
		_spark_left += data.attack.repeat_interval
		_drop_spark(player)


func _drop_spark(player: Node2D) -> void:
	var at: Vector2 = global_position - Vector2.RIGHT.rotated(_body.rotation) * TAIL
	if at.distance_to(player.global_position) < SPARK_SPACE:
		return
	var spark: Bullet = spark_scene.instantiate()
	spark.setup(at, Vector2.ZERO, data.attack.bullet_damage)
	spark.lifetime = data.trail_time
	spark.shooter = data
	get_tree().current_scene.add_child(spark)


func _animation() -> StringName:
	return &"burst" if is_burning_out() else super()


## It turns round its middle instead.
func _faces_left(_now: bool) -> bool:
	return false
