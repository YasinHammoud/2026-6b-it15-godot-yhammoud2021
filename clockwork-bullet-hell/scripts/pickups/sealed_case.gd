class_name SealedCase
extends Area2D
## A rare sealed watch case, placed in a room in the editor. Each run it
## appears with `chance` (only while its watch is still locked). Touching it
## picks it up; winning the run then unlocks `unlock`'s watch.

@export var unlock: WatchUnlock
@export_range(0.0, 1.0) var chance: float = 0.1

var _time: float = 0.0

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	if unlock == null or Unlocks.is_unlocked(unlock) or randf() >= chance:
		queue_free()


func _physics_process(delta: float) -> void:
	_time += delta
	_sprite.position.y = sin(_time * 3.0) * 2.0
	for body in get_overlapping_bodies():
		if body is Player:
			Unlocks.note_case_found(unlock)
			AudioManager.play(&"pickup")
			queue_free()
			return
