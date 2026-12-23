class_name DangerMoment
extends RefCounted
## One dangerous moment: the bullets that arrive together, what the player could do about them
## and the situation when it began. DangerWatcher decides when it ends and with which answer.

var possible: Array[StringName] = []
var situation: Dictionary[StringName, StringName] = {}
var age: float = 0.0
## By the bullet's instance id.
var _threats: Dictionary[int, DangerThreat] = {}
var _rules: TrackingRules


func _init(rules: TrackingRules, could: Array[StringName], at: Dictionary[StringName, StringName]) -> void:
	_rules = rules
	situation = at
	allow(could)


## These answers were possible too.
func allow(answers: Array[StringName]) -> void:
	for answer in answers:
		if not answer in possible:
			possible.append(answer)


func has(bullet: Bullet) -> bool:
	return _threats.has(bullet.get_instance_id())


func add(threat: DangerThreat) -> void:
	_threats[threat.bullet.get_instance_id()] = threat


func tick(delta: float, me: Vector2) -> void:
	age += delta
	for threat: DangerThreat in _threats.values():
		threat.tick(delta, me)


func start_jump_shadow(shadow: WalkPath, ago: float) -> void:
	for threat: DangerThreat in _threats.values():
		if not threat.is_over:
			threat.start_jump_shadow(shadow, ago)


func is_over() -> bool:
	return _threats.values().all(func(t: DangerThreat) -> bool: return t.is_over)


## One of the bullets comes within `room` px of someone on `path` (DangerThreat.comes_near).
func comes_near(path: WalkPath, room: float, warp: float, ago: float = 0.0) -> bool:
	return _threats.values().any(func(t: DangerThreat) -> bool: return t.comes_near(path, room, warp, ago))


func hit_shadow() -> bool:
	return _threats.values().any(func(t: DangerThreat) -> bool: return t.hit_shadow)


func hit_jump_shadow() -> bool:
	return _threats.values().any(func(t: DangerThreat) -> bool: return t.hit_jump_shadow)


func dooms_shadow(warp: float) -> bool:
	return _threats.values().any(func(t: DangerThreat) -> bool: return t.dooms_shadow(warp))


func dooms_jump_shadow(warp: float) -> bool:
	return _threats.values().any(func(t: DangerThreat) -> bool: return t.dooms_jump_shadow(warp))


func touches(me: Vector2, slack: float) -> bool:
	return _threats.values().any(func(t: DangerThreat) -> bool: return t.touches(me, slack))


## A dash from `from` towards `way`, now ended at `me`, went against a bullet and past it.
func dashed_past(from: Vector2, way: Vector2, me: Vector2) -> bool:
	for threat: DangerThreat in _threats.values():
		# A bullet that hangs in the air is passed in the direction it was met.
		var incoming: Vector2 = threat.flight if threat.flight != Vector2.ZERO else from - threat.spot
		if (absf(way.angle_to(-incoming)) <= deg_to_rad(_rules.against_degrees)
				and (me - threat.spot).dot(incoming) < 0.0):
			return true
	return false
