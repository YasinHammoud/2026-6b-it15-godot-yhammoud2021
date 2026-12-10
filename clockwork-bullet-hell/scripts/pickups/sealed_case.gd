class_name SealedCase
extends Area2D
## A sealed watch case holding a codex folio (a watch blueprint). Placed in a
## room in the editor it appears with `chance` each run; a TreasureChest can
## also throw one out (chance 1). Only shows while that watch is locked and its
## folio not found. Touching it keeps the folio at once, even if the run is lost.

@export var unlock: WatchUnlock
@export_range(0.0, 1.0) var chance: float = 0.1

var _time: float = 0.0

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	if unlock == null or Unlocks.is_unlocked(unlock) or Unlocks.has_folio(unlock) or randf() >= chance:
		queue_free()


func _physics_process(delta: float) -> void:
	_time += delta
	_sprite.position.y = sin(_time * 3.0) * 2.0
	for body in get_overlapping_bodies():
		if body is Player:
			Unlocks.add_folio(unlock)
			AudioManager.play(&"pickup")
			queue_free()
			return
