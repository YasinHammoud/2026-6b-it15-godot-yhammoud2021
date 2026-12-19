class_name CloneBrain
extends RefCounted
## The clone's decisions. It looks a short way ahead at every bullet of the player it has
## noticed, walks to the safest good spot and dashes when walking is not enough. It pushes
## in when the player reloads or just dashed, and learns which way the player likes to dash.

const DIRECTIONS: int = 16
const LOOK_TIMES: Array[float] = [0.06, 0.13, 0.21, 0.3, 0.4]
## A bullet passing closer than this counts as a danger (hit radius plus a margin).
const SAFE: float = 17.0
const DASH_RISK: float = 0.45
const THINK_TIME: float = 0.05
const FEEL_AHEAD: float = 26.0
const WALK_LAYERS: int = 33
const HABIT_MEMORY: int = 6

## True while nothing solid is between the clone and the player.
var sees_player: bool = true

var _me: CloneDuelist
var _stats: CloneStats
var _clock: float = 0.0
var _think_left: float = 0.0
var _noticed: Dictionary[int, float] = {}
var _direction: Vector2 = Vector2.ZERO
var _strafe: float = 1.0
var _strafe_left: float = 1.0
var _punish_left: float = 0.0
var _player_dashed: bool = false
var _dash_roll_left: float = 0.0
## Last dashes of the player: +1 to one side of the clone's line of fire, -1 to the other.
var _habits: Array[float] = []


func _init(me: CloneDuelist) -> void:
	_me = me
	_stats = me.stats


## Thinks and returns the direction to walk in (length 0 or 1).
func walk(delta: float, player: Player) -> Vector2:
	_clock += delta
	_punish_left -= delta
	_dash_roll_left -= delta
	_strafe_left -= delta
	if _strafe_left <= 0.0:
		_strafe_left = randf_range(0.7, 1.8)
		_strafe = -_strafe
	_watch_player(player)
	_think_left -= delta
	if _think_left <= 0.0:
		_think_left = THINK_TIME
		_notice()
		sees_player = not _ray(player.global_position, 1)
		_direction = _best_direction(player)
	return _direction


## Direction to dash in right now, or zero if there is no need (or it slipped up).
func dash() -> Vector2:
	if _dash_roll_left > 0.0:
		return Vector2.ZERO
	var bullets := _bullets()
	if _risk(_direction * _me.walk_speed(), bullets) < DASH_RISK:
		return Vector2.ZERO
	_dash_roll_left = 0.3
	if randf() > _stats.dash_skill:
		return Vector2.ZERO
	var reach: float = _stats.dash_speed * _stats.dash_time
	var best := Vector2.ZERO
	var best_score: float = -INF
	for i in DIRECTIONS:
		var dir := Vector2.from_angle(TAU * i / DIRECTIONS)
		if _ray(_me.global_position + dir * reach, WALK_LAYERS):
			continue
		var score: float = randf() * 0.2
		for b in bullets:
			var later: Vector2 = b.global_position + _flight(b) * (_stats.dash_time + _stats.dash_iframes_extra)
			score -= maxf(1.0 - later.distance_to(_me.global_position + dir * reach) / 40.0, 0.0)
		if score > best_score:
			best_score = score
			best = dir
	return best


## -1 to 1: the side the player usually dashes to, 0 while it is not clear yet.
func habit() -> float:
	if _habits.size() < 3:
		return 0.0
	var sum: float = 0.0
	for side in _habits:
		sum += side
	return sum / _habits.size()


func _watch_player(player: Player) -> void:
	var dashing: bool = player.is_dashing()
	if dashing and not _player_dashed:
		_punish_left = _stats.punish_time
		var across: Vector2 = _me.global_position.direction_to(player.global_position).orthogonal()
		var side: float = across.dot(player.velocity.normalized())
		if absf(side) > 0.35:
			_habits.append(signf(side))
			if _habits.size() > HABIT_MEMORY:
				_habits.pop_front()
	_player_dashed = dashing


func _keep_distance(player: Player) -> float:
	var style: CloneStyle = _me.gun.style
	if _me.is_reloading():
		return style.careful_distance
	if player.gun.is_reloading() or _punish_left > 0.0:
		return style.punish_distance
	return style.careful_distance if player.watch_slot.wind >= 1.0 else style.keep_distance


func _best_direction(player: Player) -> Vector2:
	var from: Vector2 = _me.global_position
	var around: Vector2 = from.direction_to(player.global_position).orthogonal() * _strafe
	var keep: float = _keep_distance(player)
	var path: Vector2 = Vector2.ZERO if sees_player else _path_direction(player)
	var bullets := _bullets()
	var best := Vector2.ZERO
	var best_score: float = -INF
	for i in DIRECTIONS + 1:
		var dir: Vector2 = Vector2.from_angle(TAU * i / DIRECTIONS) if i < DIRECTIONS else Vector2.ZERO
		var score: float = _risk(dir * _me.walk_speed(), bullets) * -6.0
		score -= absf((from + dir * 30.0).distance_to(player.global_position) - keep) / 45.0
		score += dir.dot(around) * 0.6 + dir.dot(_direction) * 0.25 + dir.dot(path) * 2.0
		if dir != Vector2.ZERO and _ray(from + dir * FEEL_AHEAD, WALK_LAYERS):
			score -= 4.0
		if score > best_score:
			best_score = score
			best = dir
	return best


func _path_direction(player: Player) -> Vector2:
	var map: RID = _me.get_world_2d().navigation_map
	for point in NavigationServer2D.map_get_path(map, _me.global_position, player.global_position, true):
		if point.distance_to(_me.global_position) > 6.0:
			return _me.global_position.direction_to(point)
	return Vector2.ZERO


## How badly walking on with `walk_velocity` runs into bullets (0 = safe).
func _risk(walk_velocity: Vector2, bullets: Array[Bullet]) -> float:
	var total: float = 0.0
	for t in LOOK_TIMES:
		var spot: Vector2 = _me.global_position + walk_velocity * t
		for b in bullets:
			var gap: float = spot.distance_to(b.global_position + _flight(b) * t)
			if gap < SAFE:
				total += (1.0 - gap / SAFE) * (1.2 - t)
	return total


func _flight(bullet: Bullet) -> Vector2:
	return Vector2.ZERO if bullet is PlayerNote and (bullet as PlayerNote).is_hanging() else bullet.velocity


func _notice() -> void:
	var now: Dictionary[int, float] = {}
	for b in _me.get_tree().get_nodes_in_group(&"player_bullets"):
		var id: int = b.get_instance_id()
		now[id] = _noticed.get(id, _clock)
	_noticed = now


## The player's bullets it has had time to see.
func _bullets() -> Array[Bullet]:
	var seen: Array[Bullet] = []
	for b: Bullet in _me.get_tree().get_nodes_in_group(&"player_bullets"):
		if _clock - _noticed.get(b.get_instance_id(), _clock) >= _stats.reaction:
			seen.append(b)
	return seen


func _ray(to: Vector2, layers: int) -> bool:
	var query := PhysicsRayQueryParameters2D.create(_me.global_position, to, layers)
	return not _me.get_world_2d().direct_space_state.intersect_ray(query).is_empty()
