class_name BulletSense
extends RefCounted
## What a thinking fighter (the duel's clone, the Master's Watch copy) knows about the
## bullets coming at it: it notices each one after `reaction` seconds and looks a short way
## ahead to tell how dangerous a direction is and where to dash.

const DIRECTIONS: int = 16
const LOOK_TIMES: Array[float] = [0.06, 0.13, 0.21, 0.3, 0.4]
## A bullet passing closer than this counts as a danger (hit radius plus a margin).
const SAFE: float = 17.0
const WALK_LAYERS: int = 33

var reaction: float = 0.24

var _me: Node2D
var _group: StringName
var _clock: float = 0.0
var _noticed: Dictionary[int, float] = {}


func _init(me: Node2D, bullet_group: StringName, reaction_time: float) -> void:
	_me = me
	_group = bullet_group
	reaction = reaction_time


func tick(delta: float) -> void:
	_clock += delta


## Looks for new bullets; call it every time the fighter thinks.
func notice() -> void:
	var now: Dictionary[int, float] = {}
	for b in _me.get_tree().get_nodes_in_group(_group):
		var id: int = b.get_instance_id()
		now[id] = _noticed.get(id, _clock)
	_noticed = now


## The bullets it has had time to see.
func bullets() -> Array[Bullet]:
	var seen: Array[Bullet] = []
	for b in _me.get_tree().get_nodes_in_group(_group):
		if b is Bullet and _clock - _noticed.get(b.get_instance_id(), _clock) >= reaction:
			seen.append(b)
	return seen


## How badly walking on with `walk_velocity` runs into bullets (0 = safe).
func risk(walk_velocity: Vector2, seen: Array[Bullet]) -> float:
	var total: float = 0.0
	for t in LOOK_TIMES:
		var spot: Vector2 = _me.global_position + walk_velocity * t
		for b in seen:
			var gap: float = spot.distance_to(b.global_position + _flight(b) * t)
			if gap < SAFE:
				total += (1.0 - gap / SAFE) * (1.2 - t)
	return total


## The direction to dash `reach` px in, judged by where the bullets are `later` seconds on.
func safest_dash(reach: float, later: float, seen: Array[Bullet]) -> Vector2:
	var best := Vector2.ZERO
	var best_score: float = -INF
	for i in DIRECTIONS:
		var dir := Vector2.from_angle(TAU * i / DIRECTIONS)
		if is_blocked(_me.global_position + dir * reach, WALK_LAYERS):
			continue
		var score: float = randf() * 0.2
		for b in seen:
			var then: Vector2 = b.global_position + _flight(b) * later
			score -= maxf(1.0 - then.distance_to(_me.global_position + dir * reach) / 40.0, 0.0)
		if score > best_score:
			best_score = score
			best = dir
	return best


## True when something on `layers` is between the fighter and `to`.
func is_blocked(to: Vector2, layers: int) -> bool:
	var query := PhysicsRayQueryParameters2D.create(_me.global_position, to, layers)
	return not _me.get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func _flight(bullet: Bullet) -> Vector2:
	if bullet is PlayerNote and (bullet as PlayerNote).is_hanging():
		return Vector2.ZERO
	return bullet.velocity * (TimeWarp.bullet_scale() if bullet.affected_by_time_warp else 1.0)
