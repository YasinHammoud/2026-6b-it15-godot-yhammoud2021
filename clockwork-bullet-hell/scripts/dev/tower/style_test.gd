extends "res://scripts/dev/tower/intent_test.gd"
## Dev test (not part of the game): bots with a style fight real enemies, and the tower has to
## name the habits they have and no others. Each bot has 16 fights in 2 climbs.
##   godot --headless --fixed-fps 120 --path . -s res://scripts/dev/tower/style_test.gd -- BOT [SEED] [SECONDS]
## About 20 s per bot (SECONDS is the length of a fight, 60), so start several at once, each
## with its own APPDATA. Without a bot it
## prints their names. Exit code 1 when a habit is wrong.

const FIGHTS: Array = [["cog_turret", "windup_soldier", "windup_soldier"], ["organ_gun", "clock_scribe"],
	["cog_turret", "ballista", "peacock_fountain"], ["hour_figure", "drum_major", "windup_soldier"]]
## Name: how it moves, how it answers a shot (with which share), and the danger habits it has.
## `keys` and `stick` go round in circles, one lap in 1.6 s; `sides` strafes left and right;
## the movements that are not here are in intent_test.
## random_walk may get its habit or not: it really is hit in about every third danger, so its
## share lies right where the habit begins.
const BOTS: Dictionary = {
	"random": ["random", {}, []],
	"circle_keys": ["keys", {}, []],
	"circle_stick": ["stick", {}, []],
	"sides": ["sides", {}, []],
	"sides_through": ["sides", {"through": 1.0}, ["dashes_through"]],
	"zigzag": ["zigzag", {}, []],
	"weave": ["weave", {}, []],
	"stop_and_go": ["stop and go", {}, []],
	"tapping": ["tapping", {}, []],
	"fast": ["fast strafing", {}, []],
	"still_through": ["still", {"through": 1.0}, ["dashes_through"]],
	"random_through": ["random", {"through": 1.0}, ["dashes_through"]],
	"keys_through": ["keys", {"through": 1.0}, ["dashes_through"]],
	"stick_through": ["stick", {"through": 1.0}, ["dashes_through"]],
	"tapping_through": ["tapping", {"through": 1.0}, ["dashes_through"]],
	"fast_through": ["fast strafing", {"through": 1.0}, ["dashes_through"]],
	"still_walk": ["still", {"walk": 1.0}, ["walks_out"]],
	"random_walk": ["random", {"walk": 1.0}, ["walks_out", "?"]],
	"random_mixed": ["random", {"walk": 0.7, "through": 0.3}, ["walks_out", "?"]],
	"keys_mixed": ["keys", {"walk": 0.7, "through": 0.3}, ["walks_out", "?"]],
	"stick_mixed": ["stick", {"walk": 0.7, "through": 0.3}, ["walks_out", "?"]],
	"tapping_mixed": ["tapping", {"walk": 0.7, "through": 0.3}, ["walks_out", "?"]],
	"fast_mixed": ["fast strafing", {"walk": 0.7, "through": 0.3}, ["walks_out", "?"]],
	"tapping_watch": ["tapping", {"walk": 0.7, "watch": 0.3}, ["walks_out", "?"]],
	"fast_watch": ["fast strafing", {"walk": 0.7, "watch": 0.3}, ["walks_out", "?"]],
}
const LAP := 1.6
## The share of walks_out: at most this for bots that never react, at least this for those that
## walk out. The habit begins at 0.5.
const HALF_WAY := 0.45
const STEPS: Array[String] = ["zigzag", "weave", "stop and go", "tapping", "fast strafing"]
## What a bot that answers looks at: shots that hit within this time, after 0.15 to 0.3 s.
const AHEAD := 0.6

var _moves: String
var _answers_with: Dictionary
var _hits: int = 0
## What it wanted, and what the tower noted within 0.8 s.
var _meant: Dictionary = {}
var _open: Array[Dictionary] = []


func _run() -> void:
	_warp = load("res://scripts/components/time_warp.gd")
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or not BOTS.has(args[0]):
		print("bots: ", ", ".join(BOTS.keys()))
		quit(1)
		return
	seed(int(args[1]) if args.size() > 1 else 1)
	var seconds: float = float(args[2]) if args.size() > 2 else 60.0
	_moves = BOTS[args[0]][0]
	_answers_with = BOTS[args[0]][1]
	var climbs: Array[Dictionary] = []
	var counts: Dictionary = {}
	var thrown: Dictionary = {}
	for number in 16:
		if number % 8 == 0:
			climbs.append({"number": climbs.size() + 1, "closed": true, "fights": 8, "notes": []})
		await _fight(FIGHTS[number % 4], seconds)
		for note: RefCounted in _notes:
			note.fight = number % 8
			climbs[-1].notes.append(note)
			counts[note.answer] = counts.get(note.answer, 0) + 1
		for why: StringName in _tracker.discarded:
			thrown[why] = thrown.get(why, 0) + _tracker.discarded[why]
	print("%s: notes %s, thrown away %s, hits %d, meant %s" % [args[0], counts, thrown, _hits, _meant])
	_judge_bot(climbs, BOTS[args[0]][2])
	_clear()
	print("FAILED" if _failed else "ALL PASSED")
	quit(1 if _failed else 0)


## `expected`: the habits it must have. With a "?", those it may have.
func _judge_bot(climbs: Array[Dictionary], expected: Array) -> void:
	var ages: Array[int] = [1, 0]
	var proven: Array = []
	for finding: RefCounted in load("res://scripts/tower/habit_judge.gd").judge(climbs, ages,
			load("res://data/tower/habit_list.tres"), load("res://data/tower/proof_rules.tres")):
		if finding.fights > 0:
			print("  %s: %s, share %.2f, strength %.2f %s" % [finding.id, "proven" if finding.proven else "not proven",
				finding.share, finding.strength, finding.reason])
		if finding.proven:
			proven.append(String(finding.id))
		if finding.id == &"walks_out" and _answers_with.is_empty():
			_check("never reacts: walks_out at most %.2f" % HALF_WAY, finding.share <= HALF_WAY, "%.2f" % finding.share)
		elif finding.id == &"walks_out" and _answers_with.get("walk", 0.0) == 1.0:
			_check("always walks out: walks_out at least %.2f" % HALF_WAY, finding.share >= HALF_WAY, "%.2f" % finding.share)
	if "?" in expected:
		_check("no other habit than %s" % [expected], proven.all(func(id: String) -> bool: return id in expected))
	else:
		_check("exactly these habits: %s" % [expected], proven == expected, str(proven))


func _fight(names: Array, seconds: float) -> void:
	_fresh("pocket_bellows" if _answers_with.has("watch") else "gearheart", "", "res://scenes/enemies/%s.tscn" % names[0], 0)
	for i in names.size():
		var enemy: Node2D = load("res://scenes/enemies/%s.tscn" % names[i]).instantiate()
		enemy.position = Vector2(250 + 230 * i, 100 + 120 * (i % 2))
		_room.get_node(^"Enemies").add_child(enemy)
		_room._track(enemy)
	_room.is_cleared = false
	_player.hit.connect(func() -> void: _hits += 1)
	_player.collision_mask = 1  # bodies don't get in its way
	var camera := Camera2D.new()
	_player.add_child(camera)
	camera.make_current()
	var keep: float = 0.0
	var busy: float = 0.0
	var seen_for: float = 0.0
	var delay: float = 0.2
	var side: float = 1.0
	var step: int = 0
	for frame in roundi(seconds * 120):
		_time = 0.0
		_player.health.set_hp(12)
		for enemy in _room.get_enemies():
			enemy.health.set_hp(enemy.health.max_hp)
		keep -= 1.0 / 120
		busy -= 1.0 / 120
		Input.action_release(&"dash")
		Input.action_release(&"watch_ability")
		if busy <= 0.0:
			if _moves in ["keys", "stick"]:
				var angle: float = TAU * frame / 120.0 / LAP
				_steer(Vector2.from_angle(snappedf(angle, TAU / 8) if _moves == "keys" else angle))
			elif _moves == "sides" and keep <= 0.0:
				keep = randf_range(0.35, 0.5)
				side = -side
				_steer(Vector2(side, 0))
			elif _moves in STEPS and keep <= 0.0:
				keep = _restless_step(_moves, step)
				step += 1
			elif keep <= 0.0:
				keep = randf_range(0.3, 0.8)
				_steer(Vector2.ZERO if _moves == "still" or randf() < 0.1 else Vector2.from_angle(TAU / 8 * randi_range(0, 7)))
			var threat: Area2D = null if _player.health.is_invulnerable() or _answers_with.is_empty() else _threat()
			seen_for = seen_for + 1.0 / 120 if threat else 0.0
			if seen_for == 0.0:
				delay = randf_range(0.15, 0.3)
			elif seen_for >= delay:
				busy = 0.35 if _answer(threat) else 0.0
				keep = 0.0
		await physics_frame
		_match_notes()
	Input.action_release(&"dash")
	_steer(Vector2.ZERO)
	_open.clear()


## False if it can't do what it wants.
func _answer(threat: Area2D) -> bool:
	var against: Vector2 = -threat.velocity.normalized()
	var what: String = "walk" if randf() < _answers_with.get("walk", 0.0) else ("watch" if _answers_with.has("watch") else "through")
	if what == "through":
		if not _player.is_dash_ready():
			return false
		_steer(against)
		Input.action_press(&"dash")
	elif what == "watch":
		_player.watch_slot.wind = 1.0
		if not _player.watch_slot.can_use():
			return false
		Input.action_press(&"watch_ability")
	else:
		var side: Vector2 = against.orthogonal()
		_steer(side if side.dot(_player.global_position - threat.global_position) >= 0.0 else -side)
	_open.append({"what": what, "left": 0.8, "from": _notes.size(), "thrown": _tracker.discarded.duplicate(), "seen": _tracker.danger.in_danger()})
	return true


func _match_notes() -> void:
	for wanted: Dictionary in _open.duplicate():
		wanted.left -= 1.0 / 120
		if wanted.left > 0.0:
			continue
		_open.erase(wanted)
		var noted: String = "nothing"
		for why: StringName in _tracker.discarded:
			if _tracker.discarded[why] > wanted.thrown[why]:
				noted = "thrown away: " + why
		if _notes.size() > wanted.from:
			noted = _notes[wanted.from].answer
		var key: String = "%s -> %s%s" % [wanted.what, noted, "" if wanted.seen else " (no open moment)"]
		_meant[key] = _meant.get(key, 0) + 1


## The shot that hits first if it goes on like this, seen for 0.2 s.
func _threat() -> Area2D:
	var best: Area2D = null
	var first: float = AHEAD
	for bullet: Area2D in get_nodes_in_group(&"enemy_bullets"):
		if Engine.get_physics_frames() - bullet.born < 24 or bullet.velocity == Vector2.ZERO:
			continue
		var apart: Vector2 = bullet.global_position - _player.global_position
		var speed: Vector2 = bullet.velocity - _player.velocity
		var closing: float = apart.dot(speed)
		var root: float = closing * closing - speed.length_squared() * (apart.length_squared() - 81.0)
		if closing >= 0.0 or apart.length() <= 9.0 or root < 0.0:
			continue
		var time: float = (-closing - sqrt(root)) / speed.length_squared()
		if time >= first:
			continue
		var ray := PhysicsRayQueryParameters2D.create(bullet.global_position, bullet.global_position + bullet.velocity * time, 1)
		if _player.get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
			first = time
			best = bullet
	return best
