class_name BenchArm
extends Node2D
## One scissor arm of the Toolmaker, placed at its shoulder: the lattice (`Beam`) reaches from
## there to the `Tool`. Subclasses say where the tool goes and when.

## Where the tool hangs when the arm has nothing to do, from the shoulder.
@export var rest: Vector2 = Vector2(-30, 24)
## How fast the tool goes back there.
@export var return_speed: float = 320.0

@onready var _beam: Sprite2D = $Beam
@onready var _tool: Node2D = $Tool


func _ready() -> void:
	reach(rest)


## Puts the tool at `at` (from the shoulder) and stretches the lattice to it.
func reach(at: Vector2) -> void:
	_tool.position = at
	_beam.rotation = at.angle()
	_beam.region_rect.size.x = at.length()


## Entrance: 0 = folded up at the shoulder, 1 = at rest.
func unfold(share: float) -> void:
	reach(rest * maxf(share, 0.05))


## Moves back to rest; true once it is there.
func _go_back(delta: float) -> bool:
	reach(_tool.position.move_toward(rest, return_speed * delta))
	return _tool.position.is_equal_approx(rest)
