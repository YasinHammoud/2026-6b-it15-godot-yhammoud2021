class_name HintData
extends Resource
## One first-time hint (data/hints/), shown once per save by the HUD's HintBar.

@export var id: StringName = &""
## `{action}` becomes the bound key, e.g. "Hold {map} to see the whole map".
@export_multiline var text: String = ""
## May show while enemies are in the room.
@export var in_fights: bool = false
