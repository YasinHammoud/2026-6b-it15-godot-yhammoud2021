class_name TutorialStep
extends Node
## One lesson of the flashback, placed under `Steps` in flashback.tscn (done top to bottom).

enum Goal { MOVE, SHOOT, DODGE, RELOAD, WIND, USE_WATCH, INTERACT }

@export var goal: Goal = Goal.MOVE
## How much finishes it: pixels walked (MOVE), hits (SHOOT), dashes (DODGE), else 1.
@export var amount: float = 1.0
## Shows "n / amount" after the prompt.
@export var show_count: bool = false
## What to do; `{action}` becomes the bound key, e.g. "{dash}  Dash through his shots".
@export_multiline var prompt: String = ""
## The master's line for this lesson.
@export_multiline var master_line: String = ""
## He fires slow test shots during this lesson.
@export var test_shots: bool = false


func prompt_text() -> String:
	var text := prompt
	for action in InputMap.get_actions():
		var token := "{%s}" % action
		if text.contains(token):
			text = text.replace(token, "[%s]" % Settings.event_label(Settings.primary_event(action)))
	return text
