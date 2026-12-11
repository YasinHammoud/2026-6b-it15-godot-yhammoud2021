extends SceneTree
## Dev test (not part of the game): pendulum timing in every room that has pendulums.
## Pendulums in one room must stay exactly in sync or exactly opposite (mirrored).
##   godot --headless --path . --fixed-fps 60 -s res://scripts/dev/hazard_sync_test.gd -- --seconds 300
## Without --fixed-fps it runs on real frame timing. Each room runs `seconds` of game time,
## is paused mid-swing for 1 s (nothing may move) and is left and entered again (the timer
## must restart). Prints the worst phase error per room; exit code 1 when a check fails.

const ROOMS: Array[String] = ["res://scenes/rooms/room_06.tscn", "res://scenes/rooms/room_12.tscn",
	"res://scenes/rooms/room_13.tscn", "res://scenes/rooms/treasure_gauntlet.tscn"]
const MAX_ERROR_DEG := 1.0
const PAUSE_FRAMES := 60

var _clock: Node
var _queue: Array[String] = ROOMS.duplicate()
var _seconds: float = 60.0
var _room: Node
var _pendulums: Array[Node] = []
var _time: float = 0.0
var _worst: float = 0.0
var _failed: bool = false
var _pause_left: int = -1
var _snapshot: Array[float] = []
var _did_pause: bool = false
var _did_reenter: bool = false
var _last_s: Array[float] = []
var _last_t: Array[float] = []
var _passes: Array[float] = []


func _initialize() -> void:
	_clock = root.get_node(^"TowerClock")
	var args := OS.get_cmdline_user_args()
	var i := args.find("--seconds")
	if i >= 0 and i + 1 < args.size():
		_seconds = float(args[i + 1])
	print("Hazard sync test: %d s of game time per room" % _seconds)


func _physics_process(delta: float) -> bool:
	if _room == null:
		if _queue.is_empty():
			print("RESULT: ", "FAIL" if _failed else "PASS")
			quit(1 if _failed else 0)
			return false
		_load(_queue.pop_front())
		return false
	if _pause_left >= 0:
		_tick_pause()
		return false
	_time += delta
	_measure()
	if not _did_pause and _time > _seconds * 0.4:
		_start_pause()
	elif not _did_reenter and _time > _seconds * 0.7:
		_reenter()
	elif _time >= _seconds:
		_finish_room()
	return false


func _load(path: String) -> void:
	_room = (load(path) as PackedScene).instantiate()
	root.add_child(_room)
	_room.set_active(true)
	_pendulums = _room.get_node(^"Hazards").get_children().filter(func(n: Node) -> bool: return n.get(&"swing_degrees") != null)  # Pendulums (no class name here: autoloads aren't known yet when -s compiles)
	_time = 0.0
	_worst = 0.0
	_did_pause = false
	_did_reenter = false
	_reset_passes()
	print("%s: %d pendulums" % [path.get_file(), _pendulums.size()])


## Records when each pendulum passes the bottom (its swing crosses 0, interpolated on the
## timer). In sync and opposite pendulums pass it at the same moments, so any time gap
## between their passes, as a share of the full swing period, is the phase error in degrees.
func _measure() -> void:
	var now: float = _clock.time
	var crossed: Array[int] = []
	for i in _pendulums.size():
		var s: float = _swing(_pendulums[i])
		if _last_s.size() > i and _last_t[i] < now and signf(s) != signf(_last_s[i]) and _last_s[i] != 0.0:
			var t: float = _last_t[i] + (now - _last_t[i]) * _last_s[i] / (_last_s[i] - s)
			_passes[i] = t
			crossed.append(i)
		if _last_s.size() <= i:
			_last_s.append(s)
			_last_t.append(now)
		_last_s[i] = s
		_last_t[i] = now
	for i in crossed:  # compare only once every pendulum has been read this frame
		_compare(i)


func _compare(i: int) -> void:
	var p: Node = _pendulums[i]
	var period: float = 2.0 * p.every_n_beats * _clock.beat_length()
	for j in _pendulums.size():
		if j == i or _passes[j] < -1e8:
			continue
		var half: float = period * 0.5
		var gap: float = fposmod(_passes[i] - _passes[j], half)
		gap = minf(gap, half - gap)
		_worst = maxf(_worst, gap / period * 360.0)


## The pendulum's swing as -1..1 of its amplitude, read from the node that is drawn.
func _swing(p: Node) -> float:
	return (p.get_node(^"Pivot") as Node2D).rotation / deg_to_rad(p.swing_degrees)


func _angles() -> Array[float]:
	var out: Array[float] = [_clock.time]
	for p in _pendulums:
		out.append((p.get_node(^"Pivot") as Node2D).rotation)
	return out


func _start_pause() -> void:
	_did_pause = true
	paused = true
	_snapshot = _angles()
	_pause_left = PAUSE_FRAMES


func _tick_pause() -> void:
	_pause_left -= 1
	if _pause_left > 0:
		return
	_pause_left = -1
	var moved := _angles() != _snapshot
	paused = false
	print("  pause 1 s mid-swing: ", "nothing moved" if not moved else "MOVED (fail)")
	_failed = _failed or moved


func _reenter() -> void:
	_did_reenter = true
	_room.set_active(false)
	_room.set_active(true)
	_reset_passes()
	var restarted: bool = _clock.beats() < -1.9
	print("  leave and re-enter: timer ", "restarted" if restarted else "NOT restarted (fail)")
	_failed = _failed or not restarted


func _reset_passes() -> void:
	_last_s.clear()
	_last_t.clear()
	_passes.clear()
	for p in _pendulums:
		_passes.append(-1e9)


func _finish_room() -> void:
	var ok := _worst <= MAX_ERROR_DEG
	if _pendulums.size() > 1:
		print("  worst phase error: %.3f deg (%s)" % [_worst, "ok" if ok else "FAIL"])
		_failed = _failed or not ok
	_room.queue_free()
	_room = null
