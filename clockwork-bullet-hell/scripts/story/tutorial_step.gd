class_name TutorialStep
extends Node
## One lesson of the flashback, placed under `Steps` in flashback.tscn (done top to bottom).

enum Goal {
	SHOOT,      ## Hit the practice automata.
	DODGE,      ## Roll through his shots; rolling away from them does not count.
	WIND,       ## Wind the watch all the way up.
	USE_WATCH,  ## Use it wound, for free.
	USE_EARLY,  ## Use it before it is wound: that costs ticks.
	FIGHT,      ## Beat the machines of `Flashback.fight`.
}

@export var goal: Goal = Goal.SHOOT
## How much finishes it: hits (SHOOT), bullets rolled through (DODGE), else 1.
@export var amount: float = 1.0
## Shows "n / amount" after the prompt.
@export var show_count: bool = false
## What to do; `{action}` becomes the bound key, e.g. "{dash}  Dash through his shots".
@export_multiline var prompt: String = ""
## The master's line for this lesson.
@export_multiline var master_line: String = ""
## What he says once it is done. Empty = straight on to the next lesson.
@export_multiline var done_line: String = ""
## He fires slow test shots during this lesson.
@export var test_shots: bool = false


func prompt_text() -> String:
	return Settings.fill_keys(prompt)
