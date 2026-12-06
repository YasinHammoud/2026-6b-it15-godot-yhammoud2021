class_name Fx
## Small helpers for game feel: screenshake and one-shot effect scenes.
## Effects are scenes in scenes/effects/ with a PNG sprite (see assets/README.md).

const DEATH_PUFF: String = "res://scenes/effects/death_puff.tscn"
const PICKUP_FLASH: String = "res://scenes/effects/pickup_flash.tscn"


## Shakes every ShakeCamera by a named strength (see shake_camera.gd).
static func shake(from: Node, event_name: StringName) -> void:
	from.get_tree().call_group(&"shake_camera", &"shake_event", event_name)


static func spawn(from: Node, scene_path: String, at: Vector2) -> void:
	var effect: Node2D = (load(scene_path) as PackedScene).instantiate()
	effect.global_position = at
	from.get_tree().current_scene.add_child.call_deferred(effect)