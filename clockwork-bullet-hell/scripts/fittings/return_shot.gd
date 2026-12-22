class_name ReturnShot
## An enemy bullet that comes back as the player's: from `from` at the nearest enemy.
## Used by the leap and coin pairs. Never winds the watch.


static func fire(scene: PackedScene, from: Vector2, player: Player, pair: FittingPair) -> void:
	var target := nearest_enemy(player.get_tree(), from)
	var way: Vector2 = from.direction_to(target.global_position) if target else player.global_position.direction_to(from)
	if way == Vector2.ZERO:
		way = Vector2.UP
	var shot: Bullet = scene.instantiate()
	shot.setup(from, way * pair.shot_speed, pair.shot_damage)
	shot.winds_watch = false
	shot.homing = deg_to_rad(pair.shot_homing)
	player.get_tree().current_scene.add_child.call_deferred(shot)  # may run in a physics callback


## The closest enemy that is alive and in the active room, or null.
static func nearest_enemy(tree: SceneTree, from: Vector2) -> Node2D:
	var best: Node2D = null
	for enemy: Node2D in tree.get_nodes_in_group(&"enemies"):
		if enemy.is_queued_for_deletion() or not enemy.is_visible_in_tree() or not enemy.can_process():
			continue
		if best == null or from.distance_squared_to(enemy.global_position) < from.distance_squared_to(best.global_position):
			best = enemy
	return best