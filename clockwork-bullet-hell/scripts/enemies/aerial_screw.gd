class_name AerialScrew
extends TimedEnemy
## Aerial Screw: Da Vinci's flying screw. It flies over cover (its collision mask is only
## the player, and it stays inside the room's floor), circling the player at keep_distance.
## To attack it hovers, rises (wind-up) and drops `repeat_count` slow rings of `ring_count`
## bullets, every ring turned half a gap from the last so the gaps don't line up.

## Stays this far inside the room's walls.
const WALL_MARGIN: float = 14.0

var _orbit: float = 0.0
var _orbit_dir: float = 1.0
var _bounds: Rect2 = Rect2()
var _rings_left: int = 0
var _ring_timer: float = 0.0
var _ring_angle: float = 0.0


func _ready() -> void:
	super()
	_orbit = randf() * TAU
	_orbit_dir = 1.0 if randf() < 0.5 else -1.0
	var room := _find_room()
	if room:
		_bounds = room.floor_rect().grow(-WALL_MARGIN)


func _physics_process(delta: float) -> void:
	super(delta)
	if _bounds.has_area():
		global_position = global_position.clamp(_bounds.position, _bounds.end)


## Circles the player straight over cover; hovers in place while it attacks.
func _move(player: Node2D) -> Vector2:
	if phase != Phase.WAIT:
		return Vector2.ZERO
	var step: float = data.move_speed * data.strafe / maxf(data.keep_distance, 1.0)
	_orbit += step * _orbit_dir * get_physics_process_delta_time() * TimeWarp.enemy_scale()
	var spot: Vector2 = player.global_position + Vector2.RIGHT.rotated(_orbit) * data.keep_distance
	if _bounds.has_area():
		spot = spot.clamp(_bounds.position, _bounds.end)
	var to: Vector2 = spot - global_position
	if to.length() < 4.0:
		return Vector2.ZERO
	return to.normalized() * data.move_speed


func _on_attack() -> void:
	_rings_left = data.attack.repeat_count
	_ring_timer = 0.0
	_ring_angle = randf() * TAU


func _update(delta: float, _player: Node2D) -> void:
	# Rises while winding up (grows a little), sinks back after the rings.
	_body.scale = Vector2.ONE * (1.0 + 0.15 * windup_progress())
	if _rings_left <= 0:
		return
	_ring_timer -= delta
	while _ring_timer <= 0.0 and _rings_left > 0:
		_ring_timer += data.attack.repeat_interval
		var count: int = maxi(data.attack.ring_count, 1)
		for i in count:
			emitter.fire(_ring_angle + TAU * i / count)
		_ring_angle += PI / count  # half a gap
		_rings_left -= 1


func _find_room() -> Room:
	var node: Node = get_parent()
	while node != null and not node is Room:
		node = node.get_parent()
	return node as Room
