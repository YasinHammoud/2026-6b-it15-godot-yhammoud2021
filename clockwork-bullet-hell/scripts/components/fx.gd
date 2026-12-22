class_name Fx
## Small helpers for game feel: screenshake and one-shot effect scenes.
## Effects are scenes in scenes/effects/ with a PNG sprite (see assets/README.md).

const DEATH_PUFF: String = "res://scenes/effects/death_puff.tscn"
const PICKUP_FLASH: String = "res://scenes/effects/pickup_flash.tscn"
const DASH_DUST: String = "res://scenes/effects/dash_dust.tscn"
## Sparks flying to the right; turn them with `angle`.
const HIT_SPARK: String = "res://scenes/effects/hit_spark.tscn"

## Set by Settings (accessibility): softer hit flashes, no pickup flash.
static var reduce_flashes: bool = false


## Colour for the white "got hit" flash on enemies and bosses.
static func hit_flash_color() -> Color:
	return Color(1.4, 1.4, 1.4) if reduce_flashes else Color(2.5, 2.5, 2.5)


## Shakes every ShakeCamera by a named strength (see shake_camera.gd).
static func shake(from: Node, event_name: StringName) -> void:
	from.get_tree().call_group(&"shake_camera", &"shake_event", event_name)


static func spawn(from: Node, scene_path: String, at: Vector2, angle: float = 0.0) -> void:
	if reduce_flashes and scene_path == PICKUP_FLASH:
		return
	var effect: Node2D = (load(scene_path) as PackedScene).instantiate()
	effect.global_position = at
	effect.rotation = angle
	from.get_tree().current_scene.add_child.call_deferred(effect)