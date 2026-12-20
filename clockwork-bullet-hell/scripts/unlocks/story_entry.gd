class_name StoryEntry
extends Resource
## A lore page in the codex's Story tab. One .tres per page in data/codex/.
## Known once `story_part` was seen (Unlocks.mark_seen; loose pages: Unlocks.add_page)
## or the `folio` was found.

@export var title: String = ""
@export var icon: Texture2D
@export var icon_frames: Vector2i = Vector2i.ONE
@export_multiline var text: String = ""
## A long read: the codex leaves out the picture and gives the text the whole page.
@export var long_read: bool = false
## Shown while unknown.
@export var hint: String = "Not found yet"
@export_group("Known when")
@export var story_part: StringName = &""
@export var folio: WatchUnlock


func is_known() -> bool:
	if folio:
		return folio.needs_folio and (Unlocks.is_unlocked(folio) or Unlocks.has_folio(folio))
	return Unlocks.has_seen(story_part)
