class_name TowerThought
extends RefCounted
## The tower thinks about closed climbs once, in a background thread, and writes down what it
## knows (KnowledgeFile). It only reads notes that never change again, and has its own lists of
## them, so the game can go on meanwhile.

## Only one thought writes at a time, so the newest one is what stays in the file.
static var _writing := Mutex.new()

var climbs: Array[Dictionary] = []
## Everything it judged, once it is done: habits and proven patterns, strongest first, then the
## rejected patterns.
var judged: Array[TowerFinding] = []
## Set it to true, and the thread stops as soon as it can. `judged` is worth nothing then.
var stopped: bool = false

var _ages: Array[int] = []
var _habits: HabitList
var _rules: ProofRules
var _task: int = -1


func _init(closed: Array[Dictionary], ages: Array[int], habits: HabitList, rules: ProofRules) -> void:
	for climb in closed:
		climbs.append({"number": climb["number"], "fights": climb["fights"], "notes": climb["notes"]})
	_ages = ages
	_habits = habits
	_rules = rules


## Calls `done` with this object on the main thread, also after an early stop.
func start(done: Callable) -> void:
	_task = WorkerThreadPool.add_task(_think.bind(done), false, "The tower thinks")


## Stops it, and nothing is written from now on. Waits if it is writing at this moment.
func stop_for_good() -> void:
	_writing.lock()
	stopped = true
	_writing.unlock()


## Every started thought needs this once, or the pool keeps its task.
func wait() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1


func _think(done: Callable) -> void:
	_judge(func() -> bool: return stopped)
	_writing.lock()
	if not stopped:
		KnowledgeFile.save(climbs, judged, _habits, _rules)
	_writing.unlock()
	done.call_deferred(self)


func _judge(is_stopped: Callable) -> void:
	var habits := HabitJudge.judge(climbs, _ages, _habits, _rules, is_stopped)
	# The same climbs always give the same patterns, also when it has to think again.
	var patterns := PatternSearch.search(climbs, _ages, habits, _rules, climbs[-1]["number"], is_stopped)
	var known: Array[TowerFinding] = []
	var rejected: Array[TowerFinding] = []
	known.assign(habits)
	for pattern in patterns:
		(known if pattern.proven else rejected).append(pattern)
	known.sort_custom(HabitJudge.is_stronger)
	judged = known + rejected
