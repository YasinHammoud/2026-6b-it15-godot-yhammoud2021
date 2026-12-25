class_name PumpPair
extends TimedEnemy
## Pump Pair: al-Jazari's pump with two opposed cylinders, as two machines joined by a hose
## (Link). They try to stand on opposite sides of the player and take turns of `swap_time` s:
## one winds up and pushes a short curved wave of `fan_count` bullets, the other draws water
## with its valve open and takes `open_damage_multiplier` times the damage. Then they swap.
## When one is destroyed the other has to do both alone: it stands still to draw, and longer,
## so waves come much less often. Each pump is one of these scenes; two free ones in the same
## room join by themselves, and the first of them leads (it keeps the time and picks places).

## Alone, drawing takes this many times as long.
const LONE_DRAW: float = 1.5
## The leader looks for better places this often (seconds), in this many directions.
const THINK_TIME: float = 0.8
const DIRECTIONS: int = 12
## Smallest angle between the two places, seen from the player (degrees).
const MIN_APART: float = 70.0
## What a bad place costs against walking further, px (NARROW_COST is per degree).
const BLOCKED_COST: float = 250.0
const NARROW_COST: float = 1.4
## Nearer to the player than this share of the keep distance is a bad place too.
const NEAR_SHARE: float = 0.6
const ARRIVED: float = 5.0
## Farther than this from its place it hurries, this many times as fast.
const FAR: float = 50.0
const HURRY: float = 2.0
## The wave starts at the nozzle, this far from the middle.
const NOZZLE: float = 12.0
## How fast the water runs through the hose, px per second.
const FLOW: float = 40.0

var partner: PumpPair
var _looked: bool = false
var _leads: bool = true
var _drawing: bool = false
var _pushed: bool = false
var _turn_left: float = 0.0
var _think_left: float = 0.0
var _spot: Vector2
var _facing: float = 1.0

@onready var _link: Sprite2D = $Link


func _ready() -> void:
	super()
	_link.hide()
	_spot = global_position
	_turn_left = data.swap_time


func has_partner() -> bool:
	return partner != null and is_instance_valid(partner)


## Its valve is open: it can't push now and takes more damage.
func is_drawing() -> bool:
	return _drawing


func take_hit(amount: int) -> bool:
	return super(ceili(amount * data.open_damage_multiplier) if _drawing else amount)


func _physics_process(delta: float) -> void:
	if not _looked:
		_looked = true
		_find_partner()
	super(delta)


## Joins the nearest pump of this room that has no partner yet.
func _find_partner() -> void:
	if has_partner():
		return
	var best: PumpPair = null
	for node in get_parent().get_children():
		var other := node as PumpPair
		if other == null or other == self or other.has_partner() or other.is_queued_for_deletion():
			continue
		if best == null or global_position.distance_to(other.global_position) < global_position.distance_to(best.global_position):
			best = other
	if best == null:
		return
	partner = best
	best.partner = self
	best._leads = false
	best._looked = true
	best._draw_water(true)
	_link.show()


## The other one is gone: the pressure drops, and it has to draw first.
func _left_alone() -> void:
	partner = null
	_leads = true
	_link.hide()
	if phase == Phase.WINDUP:
		_set_phase(Phase.WAIT, 0.0)
	_draw_water(true)
	_turn_left = data.swap_time * LONE_DRAW


func _on_died() -> void:
	if has_partner():
		partner._left_alone()
	super()


func _draw_water(on: bool) -> void:
	_drawing = on
	_pushed = false


## One wave per turn, and never while it draws.
func _can_start_attack(player: Node2D) -> bool:
	return not _drawing and not _pushed and super(player)


func _on_windup() -> void:
	_pushed = true
	AudioManager.play(&"gear_click")


func _on_attack() -> void:
	var aim: float = emitter.aim_angle()
	var from: Vector2 = global_position + Vector2.RIGHT.rotated(aim) * NOZZLE
	var count: int = data.attack.fan_count
	for i in count:
		var share: float = float(i) / maxi(count - 1, 1) - 0.5
		emitter.fire(aim + deg_to_rad(data.attack.fan_spread_degrees) * share, from)
	AudioManager.play(&"bucket_pour", -4.0)


func _update(delta: float, player: Node2D) -> void:
	_facing = 1.0 if player.global_position.x >= global_position.x else -1.0
	if not _leads:
		return
	_turn_left -= delta
	if _turn_left <= 0.0 and phase != Phase.WINDUP and (not has_partner() or partner.phase != Phase.WINDUP):
		_draw_water(not _drawing)
		_turn_left = data.swap_time
		if has_partner():
			partner._draw_water(not _drawing)
		elif _drawing:
			_turn_left *= LONE_DRAW
	_think_left -= delta
	if _think_left <= 0.0 and has_partner() and _brain.has_floor():
		_think_left = THINK_TIME
		_pick_spots(player.global_position)


## Both walk to their places; the one that pushes stands still for it. Alone it moves like
## the others do, but not while it draws.
func _move(player: Node2D) -> Vector2:
	if phase != Phase.WAIT:
		return Vector2.ZERO
	if has_partner():
		var gap: float = global_position.distance_to(_spot)
		if gap < ARRIVED:
			return Vector2.ZERO
		return _brain.velocity_to(_spot) * (HURRY if gap > FAR else 1.0)
	_brain.goal = null
	return Vector2.ZERO if _drawing else _steer(player)


## Two places on different sides of the player: as far round as possible, on dry floor with
## a clear shot, and not too far to walk.
func _pick_spots(center: Vector2) -> void:
	var spots: Array[Vector2] = []
	var costs: Array[float] = []
	for i in DIRECTIONS:
		var spot: Vector2 = center + Vector2.RIGHT.rotated(TAU * i / DIRECTIONS) * data.keep_distance
		if not _brain.is_walkable(spot):
			spot = _brain.nearest_floor(spot)
		var free: bool = _brain.is_clear_line(spot, center) \
			and spot.distance_to(center) > data.keep_distance * NEAR_SHARE
		spots.append(spot)
		costs.append(0.0 if free else BLOCKED_COST)
	var best: float = INF
	for a in DIRECTIONS:
		for b in DIRECTIONS:
			# The real angle: near a wall the places are pulled back into the room.
			var apart: float = rad_to_deg(absf((spots[a] - center).angle_to(spots[b] - center)))
			if apart < MIN_APART:
				continue
			var cost: float = costs[a] + costs[b] + (180.0 - apart) * NARROW_COST \
				+ global_position.distance_to(spots[a]) + partner.global_position.distance_to(spots[b])
			if cost < best:
				best = cost
				_spot = spots[a]
				partner._spot = spots[b]


func _process(delta: float) -> void:
	super(delta)
	if not _link.visible:
		return
	if not has_partner():
		_link.hide()
		return
	var to: Vector2 = partner.global_position - global_position
	_link.rotation = to.angle()
	var region: Rect2 = _link.region_rect
	region.size.x = to.length()
	# The water runs from the pump that draws to the one that pushes.
	region.position.x = fposmod(region.position.x + (-FLOW if _drawing else FLOW) * delta * TimeWarp.enemy_scale(), 16.0)
	_link.region_rect = region


func _animation() -> StringName:
	if phase == Phase.WINDUP:
		return &"warn"
	if phase == Phase.RECOVER:
		return &"push"
	return &"draw" if _drawing else super()


func _faces_left(_now: bool) -> bool:
	return _facing < 0.0
