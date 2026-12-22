class_name HabitList
extends Resource
## Every habit the tower can recognise. data/tower/habit_list.tres is the only one.

@export var habits: Array[HabitData] = []


## Null if there is no such habit (any more).
func find(id: StringName) -> HabitData:
	for habit in habits:
		if habit.id == id:
			return habit
	return null
