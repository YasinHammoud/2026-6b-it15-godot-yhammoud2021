class_name FoeDistance
extends RefCounted
## What enemies and bosses do about the distance to the player, so that the tower learns where
## the player likes to be and not which enemies they met (used by DistanceSense). The one place
## that knows how each of them moves.


## Every body the player fights in `room`, where it really is: the Loose Gears roll about while
## their boss node stays put, the clone steps out of the Master Mechanism, and the Toolmaker's
## helpers are no part of the room's count. A mine and a machine still being built don't fight.
static func bodies(room: Room) -> Array[Node2D]:
	var found: Array[Node2D] = []
	for node: Node in room.get_tree().get_nodes_in_group(&"enemies"):
		if node is HalfBuilt or node is SpringMine or node.is_queued_for_deletion() or not room.is_ancestor_of(node):
			continue
		var health := (node.owner if node is LooseGear else node).get(&"health") as Health
		if health == null or health.is_alive():
			found.append(node as Node2D)
	return found


## Where it is has nothing to do with the player's place right now: it charges, flies over them,
## or is after somebody else (the Master's Watch copy, a Ticking Lure).
static func is_busy(foe: Node2D, player: Player) -> bool:
	if foe is ScythedChariot and (foe as ScythedChariot).is_charging():
		return true
	if foe is RocketHare and (foe as RocketHare).is_flying():
		return true
	if foe is MovingEgg or foe is TableGalleon:
		return true  # they go their own way
	if foe is Enemy:
		return (foe as Enemy).data.move_speed > 0.0 and (foe as Enemy).foe() != player
	if foe is LooseGear:
		return (foe as LooseGear).step == LooseGear.Step.CHARGE
	if foe is DaVinciTank:
		return (foe as DaVinciTank).mode == DaVinciTank.Mode.RAM
	if foe is Ornithopter:
		return (foe as Ornithopter).mode != Ornithopter.Mode.GROUND
	if foe is MechanicalKnight:
		var knight := foe as MechanicalKnight
		return knight.mode != MechanicalKnight.Mode.WALK or (knight.get_node(^"Sword") as KnightSword).is_stabbing()
	return false


## It lost sight of the player and comes round the cover, closer than it likes.
static func is_searching(foe: Node2D) -> bool:
	return foe is Enemy and (foe as Enemy).data.move_speed > 0.0 and not (foe as Enemy).can_see_player()


## It stands still to attack or rest, and can't get to where it wants to be.
static func is_rooted(foe: Node2D) -> bool:
	return foe is TimedEnemy and (foe as TimedEnemy).phase != TimedEnemy.Phase.WAIT


## Closer than x is `close`, farther than y is `far`. For enemies that go their own way or stand
## still, plain distance counts.
static func limits(foe: Node2D, rules: TrackingRules) -> Vector2:
	var wants := Vector2.ZERO  # the nearest and the farthest it tries to be
	if foe is Enemy:
		if (foe as Enemy).data.move_speed > 0.0:
			wants = Vector2.ONE * (foe as Enemy).data.keep_distance
		if foe is AerialScrew:
			wants.x = 0.0  # the walls push its circle in, right over the player
	elif foe is CloneDuelist:
		var style: CloneStyle = (foe as CloneDuelist).gun.style
		wants = Vector2(style.punish_distance, style.careful_distance)
	elif foe is MechanicalKnight:
		wants = Vector2.ONE * MechanicalKnight.CLOSE
	elif foe.get(&"keep_distance") is float:
		wants = Vector2.ONE * float(foe.get(&"keep_distance"))
	if wants == Vector2.ZERO:
		return Vector2(rules.still_close, rules.still_far)
	# Bodies are in the way: nobody gets much closer to one that comes near by itself.
	return Vector2(maxf(wants.x - rules.distance_band, rules.distance_band), wants.y + rules.distance_band)


## Seconds it needs to get from here to where it wants to be. 0 if it doesn't care.
static func time_to_place(foe: Node2D, gap: float, rules: TrackingRules) -> float:
	var speed: float = 0.0
	if foe is Enemy:
		speed = (foe as Enemy).data.move_speed
	elif foe is MechanicalKnight or foe.get(&"keep_distance") is float:
		speed = (foe as Boss).current_phase().move_speed
	if speed <= 0.0:
		return 0.0
	var wants: Vector2 = limits(foe, rules)
	return maxf(maxf(wants.x - gap, gap - wants.y), 0.0) / speed
