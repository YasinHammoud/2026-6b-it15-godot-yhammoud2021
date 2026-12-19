class_name ChimeBalls
extends Node
## The Elephant Clock's balls that are rolling through the room: throws a new one after a
## chime (up to the phase's `ball_limit`), makes them glow and ring with the clock, and
## clears them when the clock falls.

@export var ball_scene: PackedScene

var _balls: Array[ChimeBall] = []


func _exit_tree() -> void:
	for ball in rolling():
		ball.queue_free()


## The balls that still roll (the player may have broken some).
func rolling() -> Array[ChimeBall]:
	var left: Array[ChimeBall] = []
	for ball: Variant in _balls:
		if is_instance_valid(ball) and not (ball as Node).is_queued_for_deletion():
			left.append(ball)
	_balls = left
	return left


func throw(from: Vector2, target: Vector2, phase: BossPhase) -> void:
	if rolling().size() >= phase.ball_limit:
		return
	var ball: ChimeBall = ball_scene.instantiate()
	get_tree().current_scene.add_child(ball)
	ball.launch(from, from.direction_to(target), phase.ball_speed, phase.ball_hp)
	_balls.append(ball)


func warn(share: float) -> void:
	for ball in rolling():
		ball.warn(share)


func ring(emitter: BulletEmitter, count: int, speed: float = 1.0) -> void:
	for ball in rolling():
		ball.ring(emitter, count, speed)


func burst() -> void:
	for ball in rolling():
		ball.burst()
