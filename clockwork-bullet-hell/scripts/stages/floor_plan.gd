class_name FloorPlan
extends Node2D
## A hand-made floor layout: FloorSlot children on a grid of CELL px. Neighbouring
## slots are joined by a door. Every run the Stage picks one placed plan from
## FloorPlans and fills its slots with rooms (see FloorBuilder). Plans must fit in
## MAX_SIZE cells (the minimap's grid). Only shown in the editor.

const CELL: float = 64.0
const MAX_SIZE: Vector2i = Vector2i(5, 5)


func _ready() -> void:
	if not Engine.is_editor_hint():
		hide()


## Slot per grid cell, moved so the top-left slot is at (0, 0).
func slots() -> Dictionary[Vector2i, FloorSlot]:
	var found: Dictionary[Vector2i, FloorSlot] = {}
	var low := Vector2i(1 << 20, 1 << 20)
	for child in get_children():
		if child is FloorSlot:
			low = low.min((child as FloorSlot).cell())
	for child in get_children():
		if child is FloorSlot:
			found[(child as FloorSlot).cell() - low] = child
	return found


## FloorSlot.Role per grid cell (what FloorBuilder fills).
func roles() -> Dictionary[Vector2i, int]:
	var found: Dictionary[Vector2i, int] = {}
	var slots := slots()
	for c in slots:
		found[c] = slots[c].role
	return found
