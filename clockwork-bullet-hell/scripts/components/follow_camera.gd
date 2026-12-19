class_name FollowCamera
extends ShakeCamera
## Follows `target` with smoothing and leans toward the mouse, like a twin-stick
## shooter camera. The Stage calls `set_room()` so it never shows past the walls.

@export var target: Node2D
## Share of the mouse's distance from the screen centre the camera leans by.
@export_range(0.0, 1.0, 0.05) var lead_strength: float = 0.3
## The furthest the camera leans toward the mouse, in pixels.
@export var max_lead: float = 72.0

## While set, the camera looks at this instead, without leaning (a boss's entrance).
var focus: Node2D


func _ready() -> void:
	super()
	position_smoothing_enabled = true
	limit_smoothed = true


## Clamps the view to `rect` and snaps there (no smoothing across rooms).
func set_room(rect: Rect2) -> void:
	limit_left = int(rect.position.x)
	limit_top = int(rect.position.y)
	limit_right = int(rect.end.x)
	limit_bottom = int(rect.end.y)
	global_position = _goal()
	reset_smoothing()


func _process(delta: float) -> void:
	super(delta)
	if target or focus:
		global_position = _goal()


func _goal() -> Vector2:
	if is_instance_valid(focus):
		return focus.global_position
	if target == null:
		return global_position
	var view: Vector2 = get_viewport_rect().size
	var lead: Vector2 = (get_viewport().get_mouse_position() - view / 2.0) * lead_strength
	return target.global_position + lead.limit_length(max_lead)
