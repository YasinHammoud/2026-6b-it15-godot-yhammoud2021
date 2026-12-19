extends WatchAbility
## Castle Chime: a chime spreads from the player, and every enemy bullet it reaches turns
## into one of the player's, flying at the nearest enemy (or straight out without one).
## WatchData: `radius` = reach (times `strength`, so fittings widen it), `duration` =
## seconds the wave takes, `strength` = damage per bullet, `homing` = how hard they curve,
## `charges` = most bullets turned per use; any more are only cleared.

const SHOT_SPEED: float = 260.0
## The wave fades out over the last part of its way.
const FADE_FROM: float = 0.7

@export var bullet_scene: PackedScene

var _data: WatchData
var _time: float = 0.0
var _turned: int = 0

@onready var _wave: Sprite2D = $Wave


func activate(data: WatchData, _user: Node2D) -> void:
	_data = data
	AudioManager.play(&"chime", -4.0)


func _process(delta: float) -> void:
	if _data == null:
		return
	_time += delta
	var t: float = clampf(_time / maxf(_data.duration, 0.05), 0.0, 1.0)
	var reach: float = _data.radius * strength * t
	_wave.scale = Vector2.ONE * (reach * 2.0 / maxf(_wave.texture.get_width(), 1.0))
	_wave.modulate.a = clampf((1.0 - t) / (1.0 - FADE_FROM), 0.0, 1.0)
	_turn_bullets(reach)
	if t >= 1.0:
		queue_free()


func _turn_bullets(reach: float) -> void:
	for theirs: Node2D in get_tree().get_nodes_in_group(&"enemy_bullets"):
		if theirs.is_queued_for_deletion() or global_position.distance_to(theirs.global_position) > reach:
			continue
		if _turned < _data.charges:
			_turned += 1
			_send_back(theirs.global_position)
		theirs.queue_free()


func _send_back(from: Vector2) -> void:
	var target := _nearest_enemy(from)
	var dir: Vector2 = from.direction_to(target.global_position) if target else global_position.direction_to(from)
	if dir == Vector2.ZERO:
		dir = Vector2.UP
	var mine: Bullet = bullet_scene.instantiate()
	mine.setup(from, dir * SHOT_SPEED, roundi(_data.strength))
	mine.winds_watch = false  # the chime never winds its own spring
	mine.homing = deg_to_rad(_data.homing)
	get_tree().current_scene.add_child(mine)


func _nearest_enemy(from: Vector2) -> Node2D:
	var best: Node2D = null
	for enemy: Node2D in get_tree().get_nodes_in_group(&"enemies"):
		if not enemy.is_visible_in_tree():
			continue
		if best == null or from.distance_squared_to(enemy.global_position) < from.distance_squared_to(best.global_position):
			best = enemy
	return best
