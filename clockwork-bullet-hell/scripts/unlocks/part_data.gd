class_name PartData
extends Resource
## A boss part: dropped when its boss dies (BossData.part) and kept forever.
## Used in tier 3 watch recipes. One .tres per part in data/parts/.

## Saved in user://save.cfg; never rename it once players have it.
@export var id: StringName = &""
@export var display_name: String = "Part"
@export_multiline var description: String = ""
## One line shown in the codex (Collectibles) once this was found.
@export_multiline var lore: String = ""
## Icon on the bench and in the codex (assets/ui/parts/).
@export var icon: Texture2D
