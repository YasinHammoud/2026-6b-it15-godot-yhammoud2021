class_name UseFittings
## Balance fittings that act when the watch is used (WatchSlot calls `apply`):
## Petard (a bomb where you stand), Rewind Spring (a full, fast magazine),
## Ticking Lure (a clock the enemies shoot at) and Coin Escapement (bullets into cogs).
## Every number is read from the worn fittings (0 = off).

const PETARD: PackedScene = preload("res://scenes/fittings/petard.tscn")
const LURE: PackedScene = preload("res://scenes/fittings/ticking_lure.tscn")
const COG: PackedScene = preload("res://scenes/pickups/brass_cog.tscn")
const COIN_SHOT: String = "res://scenes/fittings/coin_shot.tscn"  # loaded late: its script uses this class


static func apply(fittings: FittingSlots, player: Player) -> void:
	var petard: FittingData = fittings.owner_of(&"petard_damage")
	if petard:  # fuse and radius come from the Petard itself, not a max over all
		var bomb: Petard = PETARD.instantiate()
		bomb.damage = petard.petard_damage
		bomb.fuse = petard.petard_fuse
		bomb.radius = petard.petard_radius
		bomb.clears = fittings.best(&"petard_clears") > 0.0
		bomb.pair = fittings.pair(&"bomb_chain")
		_drop(player, bomb)
	var rate: float = fittings.best(&"rewind_rate")
	if rate > 0.0:
		player.gun.rewind(rate, fittings.best(&"rewind_pierce") > 0.0)
	var lure_time: float = fittings.best(&"lure_time")
	if lure_time > 0.0:
		var lure: TickingLure = LURE.instantiate()
		lure.time = lure_time
		lure.pair = fittings.pair(&"hungry_clock")
		_drop(player, lure)
	var coin: FittingData = fittings.owner_of(&"coin_radius")
	if coin:
		_coin(player, coin.coin_radius, coin.coin_max, fittings.pair(&"coin_shots"))


static func _drop(player: Player, thing: Node2D) -> void:
	thing.global_position = player.global_position
	player.get_tree().current_scene.add_child(thing)


## Coin Escapement: up to `most` enemy bullets within `reach` become brass cogs. With a
## Brass Hoard (`pair`) they fly at the nearest enemy first (CoinShot).
static func _coin(player: Player, reach: float, most: int, pair: FittingPair) -> void:
	var turned: int = 0
	var shoots: bool = pair != null and ReturnShot.nearest_enemy(player.get_tree(), player.global_position) != null
	for bullet: Node2D in player.get_tree().get_nodes_in_group(&"enemy_bullets"):
		if turned >= most:
			return
		if bullet.is_queued_for_deletion() or player.global_position.distance_to(bullet.global_position) > reach:
			continue
		turned += 1
		if shoots:
			ReturnShot.fire(load(COIN_SHOT), bullet.global_position, player, pair)
		else:
			drop_cog(player, bullet.global_position)
		bullet.queue_free()


## A brass cog near `at`. After the fight nothing sweeps it up any more, so it flies over.
static func drop_cog(player: Player, at: Vector2) -> void:
	var cog: Pickup = COG.instantiate()
	var room: Room = _room_of(player)
	# Asked once it lies there: the enemy this shot killed is gone by then.
	cog.ready.connect(func() -> void: if not player.watch_slot.in_fight(): cog.fly_to_player())
	if room:  # a free floor spot, never inside cover (like Stage._drop_cogs)
		cog.position = room.free_drop_point(at) - room.global_position
		room.add_child.call_deferred(cog)
	else:
		cog.global_position = at
		player.get_tree().current_scene.add_child.call_deferred(cog)


## The active room the player stands in, null outside one (test scenes).
static func _room_of(player: Player) -> Room:
	for r: Room in player.get_tree().get_nodes_in_group(&"rooms"):
		if r.process_mode != Node.PROCESS_MODE_DISABLED and r.get_rect().has_point(player.global_position):
			return r
	return null
