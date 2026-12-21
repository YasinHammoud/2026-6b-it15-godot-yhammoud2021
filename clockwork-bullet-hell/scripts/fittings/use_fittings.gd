class_name UseFittings
## Balance fittings that act when the watch is used (WatchSlot calls `apply`):
## Petard (a bomb where you stand), Rewind Spring (a full, fast magazine),
## Ticking Lure (a clock the enemies shoot at) and Coin Escapement (bullets into cogs).
## Every number is read from the worn fittings (0 = off).

const PETARD: PackedScene = preload("res://scenes/fittings/petard.tscn")
const LURE: PackedScene = preload("res://scenes/fittings/ticking_lure.tscn")
const COG: PackedScene = preload("res://scenes/pickups/brass_cog.tscn")


static func apply(fittings: FittingSlots, player: Player) -> void:
	var damage: int = int(fittings.best(&"petard_damage"))
	if damage > 0:
		var bomb: Petard = PETARD.instantiate()
		bomb.damage = damage
		bomb.fuse = fittings.best(&"petard_fuse")
		bomb.radius = fittings.best(&"petard_radius")
		bomb.clears = fittings.best(&"petard_clears") > 0.0
		_drop(player, bomb)
	var rate: float = fittings.best(&"rewind_rate")
	if rate > 0.0:
		player.gun.rewind(rate, fittings.best(&"rewind_pierce") > 0.0)
	var lure_time: float = fittings.best(&"lure_time")
	if lure_time > 0.0:
		var lure: TickingLure = LURE.instantiate()
		lure.time = lure_time
		_drop(player, lure)
	var reach: float = fittings.best(&"coin_radius")
	if reach > 0.0:
		_coin(player, reach, int(fittings.best(&"coin_max")))


static func _drop(player: Player, thing: Node2D) -> void:
	thing.global_position = player.global_position
	player.get_tree().current_scene.add_child(thing)


## Coin Escapement: up to `most` enemy bullets within `reach` become brass cogs.
static func _coin(player: Player, reach: float, most: int) -> void:
	var turned: int = 0
	for bullet: Node2D in player.get_tree().get_nodes_in_group(&"enemy_bullets"):
		if turned >= most:
			return
		if bullet.is_queued_for_deletion() or player.global_position.distance_to(bullet.global_position) > reach:
			continue
		turned += 1
		var cog: Node2D = COG.instantiate()
		cog.global_position = bullet.global_position
		player.get_tree().current_scene.add_child.call_deferred(cog)
		bullet.queue_free()
