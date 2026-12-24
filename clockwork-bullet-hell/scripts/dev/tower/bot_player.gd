extends RefCounted
## A scripted player for the dev tests: plays real fights through input actions, sees what is on
## the screen and needs a moment to react. It never looks at what the tower notes. A style
## decides one question only; everything else it does by chance, and even its own question now
## and then (`SLIPS`).

const SLIPS: float = 0.15
const REACTION := Vector2(0.2, 0.35)
## It sees a hit coming this long before, s: some people look further ahead than others.
const FORESIGHT := Vector2(0.55, 0.8)
## Before it turns somewhere it looks this far ahead, s.
const CARE: float = 0.6
const KEYS: Array[StringName] = [&"move_left", &"move_right", &"move_up", &"move_down", &"dash", &"watch_ability", &"shoot",
	&"aim_left", &"aim_right", &"aim_up", &"aim_down"]
const VIEW := Rect2(0, 0, 640, 360)

## What it does about a shot: `through`, `away`, `walk`, `watch`, `nothing` (it never even
## looks), or empty for chance.
var danger: String = ""
## The same at 3 ticks or fewer, if it is something else.
var danger_low: String = ""
## Whether it also pays ticks for the watch when it is not wound.
var pays: bool = true
## What it does with a wound spring: `once`, `saved`, or empty for chance.
var watch: String = ""
var walk: RefCounted = load("res://scripts/dev/tower/bot_walk.gd").new()
## Keys turn in steps of 45 degrees, a stick goes any way.
var with_keys: bool = true
## What it did about shots, for the test's output.
var did: Dictionary = {}

var _player: Player
var _busy: float = 0.0
var _course: Vector2
## Where it steers right now.
var _now: Vector2
var _seen_for: float = 0.0
var _delay: float = 0.3
var _foresight: float = 0.7
var _rest: float = 0.0
## Seconds this spring has been wound, and when it wants to use it.
var _wound_for: float = -1.0
var _use_at: float = 0.0
var _aim_off: float = 0.0
var _aim_left: float = 0.0
var _trigger: float = 0.0


func enter(player: Player, room: Room) -> void:
	_player = player
	_busy = 0.0
	_seen_for = 0.0
	_wound_for = -1.0
	walk.enter(player, room)


## Once per physics frame.
func play(delta: float) -> void:
	_release(&"dash")
	_release(&"watch_ability")
	_shoot(delta)
	_wind(delta)
	_busy -= delta
	_rest -= delta
	if _busy > 0.0:
		_steer(_course)
		return
	var wish := _as_pressed(walk.steer(delta))
	_steer(wish if danger == "nothing" else _careful(wish))
	var threat: Bullet = null if _player.health.is_invulnerable() or _rest > 0.0 or danger == "nothing" else _threat()
	if threat == null:
		_seen_for = 0.0
		return
	if _seen_for == 0.0:
		_delay = randf_range(REACTION.x, REACTION.y)
	_seen_for += delta
	if _seen_for >= _delay:
		_answer(threat)
		_seen_for = 0.0
		_foresight = randf_range(FORESIGHT.x, FORESIGHT.y)


## Nobody turns into a shot they see: then it keeps going as before.
func _careful(wish: Vector2) -> Vector2:
	if wish.distance_to(_now) < 0.3:
		return wish
	var speed: float = _player.walk_speed()
	if _next_hit(wish * speed, CARE)[0] and not _next_hit(_now * speed, CARE)[0]:
		return _now
	return wish


func let_go() -> void:
	for key in KEYS:
		_release(key)


func _answer(threat: Bullet) -> void:
	var way := _way_out()
	var can: Array[String] = []
	if _player.is_dash_ready():
		can.append_array(["through", "away"])
	if way != Vector2.ZERO:
		can.append("walk")
	var slot := _player.watch_slot
	if watch == "" and slot.can_use() and slot.protects() and (slot.cost() == 0 or pays):
		can.append("watch")
	var wish := danger_low if danger_low != "" and _player.health.hp <= 3 else danger
	var what: String = "nothing"
	if wish != "" and randf() >= SLIPS:
		what = wish if wish in can else "nothing"
	elif not can.is_empty() and randf() > 0.1:
		if slot.cost() > 0 and wish != "watch" and randf() < 0.75:
			can.erase("watch")  # hardly anybody pays ticks as often as they dash
		what = can.pick_random() if not can.is_empty() else "nothing"
	did[what] = did.get(what, 0) + 1
	_rest = 0.3
	match what:
		"through", "away":
			var against := -threat.velocity.normalized()
			_course = against if what == "through" else _far_side(threat, against.orthogonal())
			_steer(_course)
			Input.action_press(&"dash")
			_busy = 0.2
		"walk":
			_course = way
			_steer(way)
			_busy = randf_range(0.35, 0.5)
		"watch":
			Input.action_press(&"watch_ability")
			_rest = 0.5


## The side it is on already, seen from the shot's line.
func _far_side(threat: Bullet, side: Vector2) -> Vector2:
	return side if side.dot(_player.global_position - threat.global_position) >= 0.0 else -side


## The way on foot that stays clear of what it sees for the longest time, or zero.
func _way_out() -> Vector2:
	var best := Vector2.ZERO
	var longest: float = 0.45
	var first := randi()
	for i in 8:
		var way := Vector2.from_angle(TAU * ((first + i) % 8) / 8.0)
		if not walk.is_clear(_player.global_position, _player.global_position + way * 40.0):
			continue
		var hit := _next_hit(way * _player.walk_speed(), 1.0)
		var time: float = hit[1] if hit[0] else 1.0
		if time > longest:
			longest = time
			best = way
	return best


func _threat() -> Bullet:
	return _next_hit(_player.velocity, _foresight)[0]


## [the shot that hits first if the player moves like this, when].
func _next_hit(course: Vector2, within: float) -> Array:
	var first: float = within
	var found: Bullet = null
	var screen := _player.get_viewport().canvas_transform
	var warp := TimeWarp.bullet_scale()
	for shot: Node2D in _player.get_tree().get_nodes_in_group(&"enemy_bullets"):
		var bullet := shot as Bullet
		if bullet == null or Engine.get_physics_frames() - bullet.born < 6 or not VIEW.has_point(screen * bullet.global_position):
			continue
		var flight := (bullet.velocity + bullet.carried) * warp
		var apart := bullet.global_position - _player.global_position
		var speed := flight - course
		var reach := 6.0 + bullet.hit_radius()
		var closing := apart.dot(speed)
		var root := closing * closing - speed.length_squared() * (apart.length_squared() - reach * reach)
		if closing >= 0.0 or root < 0.0 or apart.length() <= reach:
			continue
		var time := (-closing - sqrt(root)) / speed.length_squared()
		if time < first and walk.is_clear(bullet.global_position, bullet.global_position + flight * time):
			first = time
			found = bullet
	return [found, first]


## One plan per wound spring.
func _wind(delta: float) -> void:
	var slot := _player.watch_slot
	if slot.cost() > 0 or not slot.can_use() or not slot.in_fight():
		if slot.cost() > 0:
			_wound_for = -1.0
		return
	if _wound_for < 0.0:
		_wound_for = 0.0
		var plan: String = watch if watch != "" and randf() >= SLIPS else ["once", "between", "saved"].pick_random()
		if danger == "watch" or danger_low == "watch":
			plan = "saved"  # it is for danger
		match plan:
			"once": _use_at = randf_range(0.3, 1.8)
			"between": _use_at = randf_range(2.2, 7.5)
			"saved": _use_at = randf_range(9.0, 25.0)
	_wound_for += delta
	if _wound_for >= _use_at:
		Input.action_press(&"watch_ability")
		_wound_for = -1.0


## Aims with the right stick like a person: at the nearest enemy, a little off, with pauses.
func _shoot(delta: float) -> void:
	_aim_left -= delta
	_trigger -= delta
	if _aim_left <= 0.0:
		_aim_left = randf_range(0.2, 0.5)
		_aim_off = randfn(0.0, 0.06)
	if _trigger <= -0.6:
		_trigger = randf_range(1.0, 3.0)
	var foe: Node2D = walk.target()
	if foe == null:
		_release(&"shoot")
		return
	var flight := _player.global_position.distance_to(foe.global_position) / _player.gun.data.bullet_speed
	var moves: Vector2 = (foe as CharacterBody2D).velocity if foe is CharacterBody2D else Vector2.ZERO
	var way := _player.global_position.direction_to(foe.global_position + moves * flight * 0.7).rotated(_aim_off)
	_stick([&"aim_right", &"aim_left", &"aim_down", &"aim_up"], way)
	if _trigger > 0.0 and walk.is_clear(_player.global_position, foe.global_position):
		Input.action_press(&"shoot")
	else:
		_release(&"shoot")


## The way it really goes: keys only know eight.
func _as_pressed(way: Vector2) -> Vector2:
	return Vector2.from_angle(snappedf(way.angle(), TAU / 8.0)) if with_keys and way != Vector2.ZERO else way


func _steer(way: Vector2) -> void:
	way = _as_pressed(way)
	_now = way
	_stick([&"move_right", &"move_left", &"move_down", &"move_up"], way)


func _stick(actions: Array[StringName], way: Vector2) -> void:
	var push: Array[float] = [way.x, -way.x, way.y, -way.y]
	for i in 4:
		if push[i] > 0.01:
			Input.action_press(actions[i], push[i])
		else:
			_release(actions[i])


func _release(action: StringName) -> void:
	if Input.is_action_pressed(action):
		Input.action_release(action)
