class_name ClockScribe
extends TimedEnemy
## Clock Scribe: the scribe of al-Jazari's elephant clock. Its pen writes a line of
## `row_bullets` bullets across the way to the player, one by one, leaving a gap. The line
## hangs still for a moment, then flies at the player as one wall (see ScribeWall).
## Overwound: a second wall is written behind the player, with its gap somewhere else.

## The line is written this far in front of the scribe.
const LINE_DISTANCE: float = 46.0
const PEN_TURN: float = 9.0
## The two gaps are at least this many bullets apart.
const GAPS_APART: float = 3.0
## Space left between the second wall and the room's wall.
const MARGIN: float = 10.0

var _aim: float = 0.0
var _side: float = 1.0
var _walls: Array[ScribeWall] = []

@onready var _pen: Sprite2D = $Pen


## A scribe that falls (or leaves) before the launch takes its unfinished lines with it.
func _exit_tree() -> void:
	for wall in _walls:
		wall.erase()
	_walls.clear()


func _move(player: Node2D) -> Vector2:
	return _steer(player) if phase == Phase.WAIT and _walls.is_empty() else Vector2.ZERO


func _on_windup() -> void:
	_side = 1.0 if randf() < 0.5 else -1.0


func _on_attack() -> void:
	var gap: int = ScribeWall.roll_gap(data.attack)
	var at: Vector2 = global_position + Vector2.from_angle(_aim) * LINE_DISTANCE
	_walls.append(ScribeWall.new(emitter, at, _aim, _side, gap))
	if overwound:
		_write_behind(_target(), gap)


func _update(delta: float, _player: Node2D) -> void:
	if phase != Phase.RECOVER and not is_locked():
		_aim = emitter.aim_angle()
	var pen_angle: float = _aim if _walls.is_empty() else global_position.angle_to_point(_walls[0].pen_point())
	_pen.rotation = rotate_toward(_pen.rotation, pen_angle, PEN_TURN * delta)
	for wall in _walls:
		wall.tick(delta)
	_walls = _walls.filter(func(wall: ScribeWall) -> bool: return not wall.is_done)


## The second wall: behind the player, or beside them where there is more floor.
func _write_behind(player: Node2D, first_gap: int) -> void:
	var rules := OverwindData.shared()
	var way := Vector2.from_angle(_aim)
	var room: float = _free_floor(player, way)
	if room < rules.wall_nearest:
		var left: float = _free_floor(player, way.orthogonal())
		var right: float = _free_floor(player, -way.orthogonal())
		way = way.orthogonal() if left > right else -way.orthogonal()
		room = maxf(left, right)
	if room < rules.wall_nearest:
		return  # a corner: no fair place for it
	var at: Vector2 = player.global_position + way * minf(room, rules.wall_distance)
	var wall := ScribeWall.new(emitter, at, way.angle() + PI, _side, _other_gap(first_gap), rules.second_wall_delay)
	wall.nearest = rules.wall_nearest
	wall.avoid = player
	_walls.append(wall)


## A gap somewhere else. The second wall faces the other way, so its line runs mirrored.
func _other_gap(first: int) -> int:
	var mirrored: int = data.attack.row_bullets - ScribeWall.GAP - first
	var choices: Array[int] = []
	for i in range(2, data.attack.row_bullets - ScribeWall.GAP - 1):
		if absi(i - mirrored) >= GAPS_APART:
			choices.append(i)
	return choices.pick_random() if not choices.is_empty() else ScribeWall.roll_gap(data.attack)


## How far the floor goes from the player in direction `way`, up to where the wall would be.
func _free_floor(player: Node2D, way: Vector2) -> float:
	var reach: float = OverwindData.shared().wall_distance + MARGIN
	var from: Vector2 = player.global_position
	var query := PhysicsRayQueryParameters2D.create(from, from + way * reach, Bullet.WORLD_LAYER)
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	return (from.distance_to(hit.position) if not hit.is_empty() else reach) - MARGIN
