class_name Petard
extends Sprite2D
## Petard fitting: a bomb left where the watch was used. Its fuse sparks (3 frames), then it
## blows up: `damage` to every enemy within `radius`, and tuned (`clears`) it also frees the
## enemy bullets there. Its hits don't wind the watch. The stage frees it on a room change.

const BLAST: String = "res://scenes/effects/mine_blast.tscn"
const SPARK_FPS: float = 10.0

var damage: int = 6
var fuse: float = 1.0
var radius: float = 56.0
var clears: bool = false
var _time: float = 0.0


func _ready() -> void:
	add_to_group(&"room_effects")
	# Paused with the game, gone with the node.
	get_tree().create_timer(maxf(fuse, 0.05), false).timeout.connect(_blow)


func _process(delta: float) -> void:
	_time += delta
	frame = int(_time * SPARK_FPS) % hframes


func _blow() -> void:
	if not is_inside_tree() or is_queued_for_deletion():
		return
	for enemy: Node in get_tree().get_nodes_in_group(&"enemies"):
		if enemy is Node2D and enemy.has_method(&"take_hit") and _near(enemy as Node2D):
			enemy.call(&"take_hit", damage)
	if clears:
		for bullet: Node2D in get_tree().get_nodes_in_group(&"enemy_bullets"):
			if _near(bullet):
				bullet.queue_free()
	Fx.spawn(self, BLAST, global_position)
	Fx.shake(self, &"enemy_death")
	AudioManager.play(&"boss_slam", -6.0)
	queue_free()


func _near(node: Node2D) -> bool:
	return global_position.distance_to(node.global_position) <= radius
