class_name DangerMoment
extends RefCounted
## One dangerous moment: the bullets that arrive together, what the player could do about them
## and the situation when it began. DangerWatcher decides when it ends and with which answer.

var threats: Array[DangerThreat] = []
var possible: Array[StringName] = []
var situation: Dictionary[StringName, StringName] = {}
var age: float = 0.0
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
	return threats.any(func(t: DangerThreat) -> bool: return t.bullet == bullet)


func tick(delta: float, me: Vector2, steer: Vector2) -> void:
	age += delta
	for threat in threats:
		threat.tick(delta, me, steer)


func is_over() -> bool:
	return threats.all(func(t: DangerThreat) -> bool: return t.is_over)


## The player changed course since it began.
func has_turned() -> bool:
	return threats.any(func(t: DangerThreat) -> bool: return t.turned)


## The change of course is what made a bullet miss.
func walked_out() -> bool:
	return threats.any(func(t: DangerThreat) -> bool: return t.turned and t.hit_shadow)


## Walking has answered it already, before any bullet is there: the change of course saves the
## player, and on all these `paths` they stay well clear of every bullet.
func is_walked_clear(paths: Array[WalkPath], warp: float) -> bool:
	var saved := false
	for threat in threats:
		for path in paths:
			if threat.comes_near(path, _rules.clear_distance, _rules.look_ahead, warp):
				return false
		saved = saved or (threat.turned and threat.dooms_shadow(warp))
	return saved


func touches(me: Vector2, slack: float) -> bool:
	return threats.any(func(t: DangerThreat) -> bool: return t.touches(me, slack))


## A dash from `from` towards `way`, now ended at `me`, went against a bullet and past it.
func dashed_past(from: Vector2, way: Vector2, me: Vector2) -> bool:
	for threat in threats:
		# A bullet that hangs in the air is passed in the direction it was met.
		var incoming: Vector2 = threat.flight if threat.flight != Vector2.ZERO else from - threat.spot
		if (absf(way.angle_to(-incoming)) <= deg_to_rad(_rules.against_degrees)
				and (me - threat.spot).dot(incoming) < 0.0):
			return true
	return false
