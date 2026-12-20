extends WatchAbility
## Drafting Watch: a ruler line is drawn across the player's aim, then a brass wall stands on it
## for a while. Enemy bullets and beams stop at it, normal enemies can't walk through it
## (bosses can); the player and their bullets pass. It holds a number of bullets, cracking as
## it goes, then falls. At most `MAX_WALLS` stand at once: a new one takes the oldest's place.
## WatchData: `radius` = the wall's length, `duration` = seconds it stands and `charges` =
## bullets it holds (both times the fittings' power).

const GROUP: StringName = &"drafting_walls"
const MAX_WALLS: int = 2
const DRAW_TIME: float = 0.15
const FADE: float = 0.25
const GAP: float = 32.0
const THICK: float = 12.0
const BULLET_SIZE: float = 4.0

@export var enemy_size: float = 10.0
@export var break_effect: PackedScene

var _half: float = 32.0
var _left: float = 6.0
var _hits: int = 30
var _hits_max: int = 30
var _draw: float = 0.0
var _gone: float = -1.0

@onready var _ruler: Sprite2D = $Ruler
@onready var _wall: Sprite2D = $Wall


func activate(data: WatchData, user: Node2D) -> void:
	var dir := Vector2.RIGHT
	if user is Player:
		var to_aim: Vector2 = (user as Player).aim.point() - user.global_position
		if to_aim.length() > 1.0:
			dir = to_aim.normalized()
	global_position = user.global_position + dir * GAP
	rotation = dir.angle()
	_half = data.radius / 2.0
	_left = data.duration * strength
	_hits_max = maxi(roundi(data.charges * strength), 1)
	_hits = _hits_max
	_wall.hide()
	_ruler.scale.y = 0.0
	var walls := get_tree().get_nodes_in_group(GROUP)
	if walls.size() >= MAX_WALLS:
		walls[0].fall()
	add_to_group(GROUP)
	AudioManager.play(&"bench_build")


## Where a beam from `from` to `to` meets this wall, or null.
func cut(from: Vector2, to: Vector2) -> Variant:
	if not _wall.visible or _gone >= 0.0:
		return null
	return Geometry2D.segment_intersects_segment(from, to, to_global(Vector2(0, -_half)), to_global(Vector2(0, _half)))


func fall() -> void:
	if _gone >= 0.0:
		return
	_gone = 0.0
	remove_from_group(GROUP)
	if break_effect and _wall.visible:
		for y in [-_half / 2.0, 0.0, _half / 2.0]:
			Fx.spawn(self, break_effect.resource_path, to_global(Vector2(0, y)))
	AudioManager.play(&"wall_break", -4.0)


func _physics_process(delta: float) -> void:
	if _gone >= 0.0:
		_gone += delta
		modulate.a = 1.0 - clampf(_gone / FADE, 0.0, 1.0)
		if _gone >= FADE:
			queue_free()
		return
	if _draw < DRAW_TIME:
		_draw += delta
		_ruler.scale.y = clampf(_draw / DRAW_TIME, 0.0, 1.0)
		if _draw >= DRAW_TIME:
			_wall.show()
			_ruler.hide()
			AudioManager.play(&"bench_wall")
		return
	_left -= delta
	_stop_bullets()
	_hold_enemies()
	_wall.frame = 0 if _hits * 3 > _hits_max * 2 else (1 if _hits * 3 > _hits_max else 2)
	if _left <= 0.0 or _hits <= 0:
		fall()


func _stop_bullets() -> void:
	for bullet: Node2D in get_tree().get_nodes_in_group(&"enemy_bullets"):
		if bullet.is_queued_for_deletion():
			continue
		var at: Vector2 = to_local(bullet.global_position)
		if absf(at.x) <= THICK / 2.0 + BULLET_SIZE and absf(at.y) <= _half:
			bullet.queue_free()
			_hits -= 1


## Normal enemies are pushed back out to the side they came from. Bosses walk through.
func _hold_enemies() -> void:
	for enemy: Node in get_tree().get_nodes_in_group(&"enemies"):
		if not enemy is Enemy:
			continue
		var body := enemy as Node2D
		var at: Vector2 = to_local(body.global_position)
		var reach: float = THICK / 2.0 + enemy_size
		if absf(at.x) < reach and absf(at.y) < _half + enemy_size / 2.0:
			at.x = reach * (1.0 if at.x >= 0.0 else -1.0)
			body.global_position = to_global(at)
