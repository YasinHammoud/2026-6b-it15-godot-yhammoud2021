extends Node
## Autoload "TowerMemory": what the tower of The Tower Remembers knows about the player.
## GameState begins and ends climbs, the HabitTracker adds notes and finishes fights, and the
## running climb is saved after every fight. The tower only thinks when a climb closes (or
## when knowledge.json is no use after loading), and only about closed climbs, so what it
## knows never changes because of the climb being played.

## The tower is done thinking about the climb that just closed.
signal thought

const RULES: ProofRules = preload("res://data/tower/proof_rules.tres")
const HABITS: HabitList = preload("res://data/tower/habit_list.tres")

## Oldest first; the last one may still be open. See ClimbStore for what a climb is.
var climbs: Array[Dictionary] = []
## What the tower knows, strongest first.
var findings: Array[TowerFinding] = []
## For the debug view: everything it judged, also what isn't proven. Strongest first.
var last_judged: Array[TowerFinding] = []
## What the player said about the tower's sentences, by finding id (MarkFile).
var marks: Dictionary = {}
## Climbs whose last save failed, by number.
var _unsaved: Dictionary[int, Dictionary] = {}
var _store := ClimbStore.new()
## The one that counts, and all whose threads may still run.
var _thought: TowerThought
var _running: Array[TowerThought] = []


func _ready() -> void:
	Unlocks.save_switched.connect(_reload)
	_reload()


## The next start thinks again, because knowledge.json is about other climbs then.
func _exit_tree() -> void:
	_stop_thinking()
	for running in _running:
		running.wait()


## Only in real climbs of the tower save, and only while that can be saved. Everything below
## does nothing otherwise.
func is_recording() -> bool:
	return (Unlocks.is_tower_save() and not Unlocks.save_unreadable
		and GameState.practice == null and not Unlocks.dev_unlocked)


## Also closes a climb that was quit or restarted: quitting is no way to hide from the tower.
func begin_climb() -> void:
	if not is_recording():
		return
	end_climb()
	_save_unsaved()
	var number := _store.last_number()
	if not climbs.is_empty():
		number = maxi(number, climbs[-1]["number"])
	var notes: Array[MomentNote] = []
	climbs.append({"number": number + 1, "closed": false, "fights": 0, "notes": notes})


## A climb without notes is not kept, and its number is used again.
func end_climb() -> void:
	if not is_recording() or not _is_open():
		return
	var climb: Dictionary = climbs[-1]
	if climb["notes"].is_empty():
		climbs.pop_back()
		return
	_count_fight(climb)
	climb["closed"] = true
	_save(climb)
	_forget_old()
	_think()


func add_note(note: MomentNote) -> void:
	if is_recording() and _is_open():
		note.fight = climbs[-1]["fights"]
		climbs[-1]["notes"].append(note)


## A moment that made no note, and why (HabitTracker.discard). Counted per climb, and saved with
## the next fight that has notes.
func add_discarded(kind: StringName) -> void:
	if is_recording() and _is_open():
		var counts: Dictionary = climbs[-1].get_or_add("discarded", {})
		counts[String(kind)] = counts.get(String(kind), 0) + 1


func finish_fight() -> void:
	if is_recording() and _is_open() and _count_fight(climbs[-1]):
		_save(climbs[-1])


## The number of newer climbs that count. A short climb doesn't make older ones age, and
## neither does the one being played.
func age_of(climb: Dictionary) -> int:
	var age: int = 0
	for other in climbs:
		if other["number"] > climb["number"] and other["closed"] and not _is_short(other):
			age += 1
	return age


## What it knows is still from before the last climb, or none after loading.
func is_thinking() -> bool:
	return _thought != null


## "That's me" or "That's not me" for something the tower found. It changes nothing the tower
## knows; it shows whether the rules are right.
func mark(id: StringName, is_me: bool) -> void:
	if not is_recording():
		return
	var closed := _closed_climbs()
	for finding in findings:
		if finding.id == id:
			var climb: int = closed[-1]["number"] if closed else 0
			marks[String(id)] = MarkFile.make(finding, is_me, climb, marks.get(String(id), {}))
			MarkFile.save(marks)


func _is_open() -> bool:
	return not climbs.is_empty() and not climbs[-1]["closed"]


func _is_short(climb: Dictionary) -> bool:
	return climb["fights"] < RULES.short_climb_fights


## False if the running fight has no notes: then it is no fight, and there is nothing to save.
func _count_fight(climb: Dictionary) -> bool:
	var notes: Array[MomentNote] = climb["notes"]
	if notes.is_empty() or notes[-1].fight < climb["fights"]:
		return false
	climb["fights"] += 1
	return true


func _save(climb: Dictionary) -> void:
	_unsaved[climb["number"]] = climb
	_save_unsaved()


## What can't be written now (e.g. another program holds the file) is tried again at the next
## save, the next climb and on the way to the menu.
func _save_unsaved() -> void:
	for number: int in _unsaved.keys():
		if _store.save_climb(_unsaved[number]) == OK:
			_unsaved.erase(number)


## Drops the climbs that are too old. With too many files the oldest short climbs go first:
## many tiny climbs must not push out the real ones.
func _forget_old() -> void:
	for climb in climbs.duplicate():
		if age_of(climb) >= RULES.climbs_kept:
			_drop(climb)
	var closed := _closed_climbs()  # the one being played comes on top
	while closed.size() > RULES.files_kept:
		var short := closed.filter(_is_short)
		_drop(closed[0] if short.is_empty() else short[0])
		closed = _closed_climbs()


func _drop(climb: Dictionary) -> void:
	climbs.erase(climb)
	_unsaved.erase(climb["number"])
	_store.drop(climb["number"])


func _reload() -> void:
	if not Unlocks.is_tower_save():  # else it may be a new tower save, which knows nothing yet
		_save_unsaved()
	_unsaved.clear()
	climbs.clear()
	_stop_thinking()
	_know([])
	marks = {}
	if Unlocks.is_tower_save() and not Unlocks.save_unreadable:
		climbs = _store.load_all()
		marks = MarkFile.load_all()
	for climb in climbs.slice(0, -1):
		climb["closed"] = true  # a newer one began
	_forget_old()  # a file that couldn't be deleted is there again
	_remember()


## Reads what the tower knew. If that is broken, or about other climbs, it thinks again.
func _remember() -> void:
	var closed := _closed_climbs()
	if closed.is_empty():
		return
	var known := KnowledgeFile.load_for(closed, HABITS, RULES)
	if known.is_empty():
		_think()
	else:
		_know(known)


## In the background: a new climb may begin meanwhile, and what the tower then knows is from
## before. Closed climbs never change, so the thread can read their notes.
func _think() -> void:
	if _thought:
		_thought.stopped = true  # its thread may run a moment longer, but nobody waits for it
	var closed := _closed_climbs()
	var ages: Array[int] = []
	for climb in closed:
		ages.append(age_of(climb))
	_thought = TowerThought.new(closed, ages, HABITS, RULES)
	_running.append(_thought)
	_thought.start(_finish)


## Nothing of what was being thought counts or is written any more.
func _stop_thinking() -> void:
	for running in _running:
		running.stop_for_good()
	_thought = null


func _finish(done: TowerThought) -> void:
	done.wait()
	_running.erase(done)
	if done != _thought:
		return
	_thought = null
	_know(done.judged)
	thought.emit()


func _know(judged: Array[TowerFinding]) -> void:
	last_judged = judged
	findings = judged.filter(func(finding: TowerFinding) -> bool: return finding.proven)


## Never the one being played: what the tower knows must not change because of it.
func _closed_climbs() -> Array[Dictionary]:
	return climbs.filter(func(climb: Dictionary) -> bool: return climb["closed"])
