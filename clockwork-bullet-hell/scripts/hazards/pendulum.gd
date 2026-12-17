@tool
class_name Pendulum
extends Hazard
## Blade on a pivot that swings across its arc and passes the bottom on its beat (the middle
## of its ACTIVE window). It only hurts near the bottom, where it is fastest; the blade glows
## red during the beat before. Rotate the node to turn the swing; the bottom points along +Y.
## The swing angle is worked out from the shared TowerClock time every frame (nothing adds
## up per node), so pendulums never drift. Pendulums in one room keep the same
## `every_n_beats` and `beat_offset` (the room checker warns otherwise) and differ only by
## `opposite`: they pass the bottom together, either swinging the same way or mirrored.

## Swing mirrored to the other pendulums of the room (half a swing period apart).
@export var opposite: bool = false
## How far it swings to each side of the bottom.
@export_range(10.0, 85.0) var swing_degrees: float = 70.0
## Pivot to blade centre. Moves the blade and its hit area in the editor too.
@export var arm_length: float = 56.0:
	set(value):
		arm_length = value
		if is_node_ready():
			_place_blade()
		queue_redraw()

@onready var _pivot: Node2D = $Pivot


func _ready() -> void:
	_place_blade()
	super()


func danger_offset() -> Vector2:
	return Vector2(0.0, arm_length)


func _update_motion(beats: float) -> void:
	var t: float = (beats - beat_offset - active_beats * 0.5) / every_n_beats
	_pivot.rotation = deg_to_rad(swing_degrees) * sin(PI * t) * (-1.0 if opposite else 1.0)


func _place_blade() -> void:
	for part in [&"Art", &"HitArea", &"Arm"]:
		var node := _pivot.get_node_or_null(NodePath(part)) as Node2D
		if node:
			node.position.y = arm_length * (0.5 if part == &"Arm" else 1.0)
			if part == &"Arm" and node is Sprite2D and (node as Sprite2D).texture:
				node.scale.y = arm_length / (node as Sprite2D).texture.get_height()  # the rod art is one arm long


func _draw() -> void:
	super()
	if not Engine.is_editor_hint():
		return
	# Editor-only gizmo: the swing arc of the blade.
	var a: float = deg_to_rad(swing_degrees)
	draw_arc(Vector2.ZERO, arm_length, PI * 0.5 - a, PI * 0.5 + a, 24, Color(1, 0.6, 0.2, 0.6), 1.0)
