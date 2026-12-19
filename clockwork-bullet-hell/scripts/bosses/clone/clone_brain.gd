class_name CloneBrain
extends RefCounted
## The clone's decisions. It looks a short way ahead at every bullet of the player it has
## noticed, walks to the safest good spot and dashes when walking is not enough. It pushes
## in when the player reloads or just dashed, and learns which way the player likes to dash.

const DIRECTIONS: int = BulletSense.DIRECTIONS
const DASH_RISK: float = 0.45
const THINK_TIME: float = 0.05
const FEEL_AHEAD: float = 26.0
const WALK_LAYERS: int = BulletSense.WALK_LAYERS
const HABIT_MEMORY: int = 6

## True while nothing solid is between the clone and the player.
var sees_player: bool = true

var _me: CloneDuelist
var _stats: CloneStats
var _sense: BulletSense
var _think_left: float = 0.0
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
	_sense = BulletSense.new(me, &"player_bullets", _stats.reaction)


## Thinks and returns the direction to walk in (length 0 or 1).
func walk(delta: float, player: Player) -> Vector2:
	_sense.tick(delta)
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
		_sense.notice()
		sees_player = not _sense.is_blocked(player.global_position, 1)
		_direction = _best_direction(player)
	return _direction


## Direction to dash in right now, or zero if there is no need (or it slipped up).
func dash() -> Vector2:
	if _dash_roll_left > 0.0:
		return Vector2.ZERO
	var bullets := _sense.bullets()
	if _sense.risk(_direction * _me.walk_speed(), bullets) < DASH_RISK:
		return Vector2.ZERO
	_dash_roll_left = 0.3
	if randf() > _stats.dash_skill:
		return Vector2.ZERO
	return _sense.safest_dash(_stats.dash_speed * _stats.dash_time, _stats.dash_time + _stats.dash_iframes_extra, bullets)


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
	var bullets := _sense.bullets()
	var best := Vector2.ZERO
	var best_score: float = -INF
	for i in DIRECTIONS + 1:
		var dir: Vector2 = Vector2.from_angle(TAU * i / DIRECTIONS) if i < DIRECTIONS else Vector2.ZERO
		var score: float = _sense.risk(dir * _me.walk_speed(), bullets) * -6.0
		score -= absf((from + dir * 30.0).distance_to(player.global_position) - keep) / 45.0
		score += dir.dot(around) * 0.6 + dir.dot(_direction) * 0.25 + dir.dot(path) * 2.0
		if dir != Vector2.ZERO and _sense.is_blocked(from + dir * FEEL_AHEAD, WALK_LAYERS):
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
