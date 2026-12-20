class_name CloneTricks
extends Node2D
## The clone's copies of the boss-part watches, turned on the player: Orrery planets eat the
## player's shots, the Runaway Gear bounces at the player, a Drafting wall stops their shots,
## the Floodgate's wave carries the player off. (The Gauntlet lunge is the duelist's own dash.)
## Gear, wall and wave are `top_level`: they stay where they were put while the clone walks.

const KINDS: Array[StringName] = [&"orrery", &"runaway_gear", &"drafting_watch", &"floodgate"]
const WORLD_LAYER: int = 1
const PLANET_CATCH: float = 8.0
const GEAR_SIZE: float = 12.0
const WALL_HALF: Vector2 = Vector2(8.0, 32.0)
const WAVE_DEPTH: float = 22.0
const HIT_EVERY: float = 0.5

var stats: CloneStats

var _orbit_left: float = 0.0
var _orbit_angle: float = 0.0
var _planet_hits: Array[int] = [0, 0, 0]
var _gear_left: float = 0.0
var _gear_velocity: Vector2 = Vector2.ZERO
var _gear_wait: float = 0.0
var _wall_left: float = 0.0
var _wall_hits: int = 0
var _wave_left: float = 0.0
var _wave_dir: Vector2 = Vector2.RIGHT
var _carry_left: float = 0.0

@onready var _planets: Array[Node] = $Planets.get_children()
@onready var _gear: Sprite2D = $Gear
@onready var _wall: Sprite2D = $Wall
@onready var _wave: Sprite2D = $Flood


func use(kind: StringName, player: Player) -> void:
	var to_player: Vector2 = global_position.direction_to(player.global_position)
	match kind:
		&"orrery":
			_orbit_left = stats.orbit_time
			_planet_hits = [0, 0, 0]
		&"runaway_gear":
			_gear_left = stats.gear_time
			_gear.global_position = global_position
			_gear_velocity = to_player * stats.gear_speed
		&"drafting_watch":
			_wall_left = stats.wall_time
			_wall_hits = stats.wall_hits
			_wall.global_position = global_position + to_player * 32.0
			_wall.rotation = to_player.angle()
			AudioManager.play(&"bench_wall")
		&"floodgate":
			_wave_left = 3.0
			_carry_left = 0.0
			_wave_dir = to_player
			_wave.global_position = global_position
			_wave.rotation = to_player.angle()
			AudioManager.play(&"wheel_wave")


func is_good_moment(kind: StringName) -> bool:
	if kind == &"orrery" or kind == &"drafting_watch":
		return _shots_where(func(at: Vector2) -> bool: return at.distance_to(global_position) < 70.0).size() >= 2
	return true


func tick(delta: float, player: Player) -> void:
	_orbit(delta)
	_roll_gear(delta, player)
	_hold_wall(delta)
	_roll_wave(delta, player)


func _orbit(delta: float) -> void:
	$Planets.visible = _orbit_left > 0.0
	if _orbit_left <= 0.0:
		return
	_orbit_left -= delta
	_orbit_angle += delta * 3.2
	for i in _planets.size():
		var planet := _planets[i] as Sprite2D
		planet.visible = _planet_hits[i] < stats.planet_hits
		planet.position = Vector2.from_angle(_orbit_angle + TAU * i / _planets.size()) * 26.0
		if planet.visible:
			for b in _shots_where(func(at: Vector2) -> bool: return at.distance_to(planet.global_position) < PLANET_CATCH):
				b.queue_free()
				_planet_hits[i] += 1


func _roll_gear(delta: float, player: Player) -> void:
	_gear.visible = _gear_left > 0.0
	if _gear_left <= 0.0:
		return
	_gear_left -= delta
	_gear_wait -= delta
	var speed: float = lerpf(0.5, 1.0, _gear_left / stats.gear_time)
	var step: Vector2 = _gear_velocity * speed * delta
	var query := PhysicsRayQueryParameters2D.create(_gear.global_position, _gear.global_position + step.normalized() * (step.length() + GEAR_SIZE), WORLD_LAYER)
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		_gear_velocity = _gear_velocity.bounce(hit.normal)
		AudioManager.play(&"bench_hammer", -8.0)
	else:
		_gear.global_position += step
	_gear.rotation += step.length() / GEAR_SIZE
	for b in _shots_where(func(at: Vector2) -> bool: return at.distance_to(_gear.global_position) < GEAR_SIZE):
		b.queue_free()
	if _gear_wait <= 0.0 and player.global_position.distance_to(_gear.global_position) < GEAR_SIZE + 6.0:
		_gear_wait = HIT_EVERY
		player.take_hit(1)


func _hold_wall(delta: float) -> void:
	_wall.visible = _wall_left > 0.0
	if _wall_left <= 0.0:
		return
	_wall_left -= delta
	for b in _shots_where(func(at: Vector2) -> bool:
			var local: Vector2 = (at - _wall.global_position).rotated(-_wall.rotation)
			return absf(local.x) <= WALL_HALF.x and absf(local.y) <= WALL_HALF.y):
		b.queue_free()
		_wall_hits -= 1
	_wall.frame = 0 if _wall_hits * 3 > stats.wall_hits * 2 else (1 if _wall_hits * 3 > stats.wall_hits else 2)
	if _wall_hits <= 0:
		_wall_left = 0.0
		AudioManager.play(&"wall_break", -4.0)


func _roll_wave(delta: float, player: Player) -> void:
	_wave.visible = _wave_left > 0.0
	if _wave_left <= 0.0:
		return
	_wave_left -= delta
	_wave.frame = int(_wave_left * 8.0) % 2
	var step: Vector2 = _wave_dir * stats.wave_speed * delta
	var query := PhysicsRayQueryParameters2D.create(_wave.global_position, _wave.global_position + step + _wave_dir * 4.0, WORLD_LAYER)
	if not get_world_2d().direct_space_state.intersect_ray(query).is_empty():
		_wave_left = 0.0
		return
	_wave.global_position += step
	for b in _shots_where(_under_wave):
		b.queue_free()
	if _carry_left == 0.0 and _under_wave(player.global_position):
		_carry_left = stats.wave_carry
		player.take_hit(1)
	if _carry_left > 0.0:
		_carry_left = maxf(_carry_left - step.length(), -1.0)
		player.move_and_collide(step)


func _under_wave(at: Vector2) -> bool:
	var local: Vector2 = (at - _wave.global_position).rotated(-_wave.rotation)
	return local.x <= 8.0 and local.x >= -WAVE_DEPTH - 8.0 and absf(local.y) <= 48.0


func _shots_where(test: Callable) -> Array[Bullet]:
	var found: Array[Bullet] = []
	for b: Bullet in get_tree().get_nodes_in_group(&"player_bullets"):
		if not b.is_queued_for_deletion() and test.call(b.global_position):
			found.append(b)
	return found
