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
## Petard + Close Gear: kills count as close ones and drop a small bomb (null = not worn).
var pair: FittingPair
## One of those small bombs.
var small: bool = false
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
	var killed: Array[Vector2] = blast(self, radius, damage, pair != null)
	if pair and pair.blast_damage > 0 and not small:
		for at in killed:
			_drop_small(at)
	if clears:
		for bullet: Node2D in get_tree().get_nodes_in_group(&"enemy_bullets"):
			if _near(bullet):
				bullet.queue_free()
	queue_free()


## An explosion at `from`: `amount` damage to every enemy within `reach`. Returns where the
## ones it killed stood. `close` = those count as close kills (Close Gear).
static func blast(from: Node2D, reach: float, amount: int, close: bool = false) -> Array[Vector2]:
	var killed: Array[Vector2] = []
	WindFittings.all_close = close
	for enemy: Node in from.get_tree().get_nodes_in_group(&"enemies"):
		if enemy is Node2D and enemy.has_method(&"take_hit") and not enemy.is_queued_for_deletion() \
				and from.global_position.distance_to((enemy as Node2D).global_position) <= reach:
			enemy.call(&"take_hit", amount)
			if enemy.is_queued_for_deletion():
				killed.append((enemy as Node2D).global_position)
	WindFittings.all_close = false
	Fx.spawn(from, BLAST, from.global_position)
	Fx.shake(from, &"enemy_death")
	AudioManager.play(&"boss_slam", -6.0)
	return killed


## The smaller bomb where an enemy died; its kills count too but drop no more bombs.
func _drop_small(at: Vector2) -> void:
	var bomb: Petard = load(scene_file_path).instantiate()
	bomb.damage = pair.blast_damage
	bomb.radius = pair.blast_radius
	bomb.fuse = pair.blast_fuse
	bomb.clears = clears
	bomb.pair = pair
	bomb.small = true
	bomb.scale = Vector2.ONE * 0.7
	bomb.position = at
	get_parent().add_child(bomb)


func _near(node: Node2D) -> bool:
	return global_position.distance_to(node.global_position) <= radius
