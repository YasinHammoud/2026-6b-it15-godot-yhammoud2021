class_name CoinShot
extends Bullet
## Coin Escapement + Brass Hoard: a cog that flies at an enemy first. Where it ends
## (an enemy, a wall, out of time) it lies as a cog.


func _exit_tree() -> void:
	# Only when the shot itself ended, not when the whole stage goes.
	if not is_queued_for_deletion():
		return
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player:
		UseFittings.drop_cog(player, global_position)