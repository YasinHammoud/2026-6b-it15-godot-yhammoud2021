class_name SealedCase
extends Area2D
## A sealed watch case holding a codex folio (`unlock`, a watch blueprint) or a loose
## page of the master's notes (`pages`, the floor's PageList). Placed in a room in the
## editor it appears with `chance` each run; a TreasureChest can also throw one out
## (chance 1). Only shows while what it holds is not found yet. Opening it with
## `interact` (E) keeps the find at once, even if the run is lost.

@export var unlock: WatchUnlock
@export var pages: PageList
@export_range(0.0, 1.0) var chance: float = 0.1

var _time: float = 0.0

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	if not _has_find() or randf() >= chance:
		queue_free()
		return
	add_to_group(Interactor.GROUP)
	Unlocks.page_found.connect(_on_page_found)


func _physics_process(delta: float) -> void:
	_time += delta
	_sprite.position.y = sin(_time * 3.0) * 2.0


func interact_prompt() -> String:
	return "Open sealed case"


func interact(_player: Player) -> void:
	if _has_folio():
		Unlocks.add_folio(unlock)
	elif _has_find():
		Unlocks.add_page(pages.next_missing())
	AudioManager.play(&"pickup")
	Fx.spawn(self, Fx.PICKUP_FLASH, global_position)
	queue_free()


func _has_folio() -> bool:
	return unlock != null and not Unlocks.is_unlocked(unlock) and not Unlocks.has_folio(unlock)


func _has_find() -> bool:
	return _has_folio() or (pages != null and pages.next_missing() != null)


## Another case gave the floor's last page: this one would be empty.
func _on_page_found(_page: StoryEntry) -> void:
	if not _has_find():
		queue_free()