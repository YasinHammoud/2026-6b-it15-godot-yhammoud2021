class_name HabitData
extends Resource
## One habit the tower can recognise (data/tower/habits/, all of them in habit_list.tres):
## how often the player gives certain answers to a question when they could have given others.

@export var id: StringName = &""
@export var question: StringName = &""
@export var answers: Array[StringName] = []
## Answers that must have been possible too, or the moment doesn't count.
@export var needs: Array[StringName] = []
## Being hit without a reaction counts against it: "walked out of 7 of 10 shots" is only true if
## the shots that hit are among the ten.
@export var with_hits: bool = false
## The habit that says the opposite. The tower never claims both.
@export var opposite: StringName = &""
@export_group("Shares")
## The habit begins above this share of the choices ...
@export_range(0.0, 1.0) var begin: float = 0.5
## ... and is at full strength from this one on.
@export_range(0.0, 1.0) var full: float = 0.8
## The share must also be this much above that of a player who picks at random among the
## possible answers; both shares above move up if needed. 0: chance is not looked at.
@export_range(0.0, 1.0) var over_chance: float = 0.0
@export_group("Words")
## A %d becomes the share in tenths.
@export var sentence: String = ""
## The same after "With the Crossbow", without the full stop.
@export var clause: String = ""
## `gun` or `worn`: named first when all the proof comes from one of each.
@export var gear: StringName = &"gun"
