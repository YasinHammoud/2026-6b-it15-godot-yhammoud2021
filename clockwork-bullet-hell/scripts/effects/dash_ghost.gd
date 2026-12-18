class_name DashGhost
extends Sprite2D
## Fading afterimage the player leaves behind while dashing.

@export var time: float = 0.22


## Copies the pose `body` shows right now.
func copy_pose(body: Sprite2D) -> void:
	texture = body.texture
	hframes = body.hframes
	vframes = body.vframes
	frame = body.frame
	flip_h = body.flip_h
	global_position = body.global_position


func _ready() -> void:
	var tween := create_tween()
	tween.tween_property(self, ^"modulate:a", 0.0, time)
	tween.tween_callback(queue_free)
