class_name CodexSlot
extends Button
## One entry in a codex tab: set `subject` to the .tres it stands for (WatchUnlock,
## EnemyData, BossData, FittingData, PartData or StoryEntry). Dark until it is known.

signal shown(slot: CodexSlot)

@export var subject: Resource

@onready var _picture: CodexPicture = $Box/Picture


func _ready() -> void:
	focus_entered.connect(shown.emit.bind(self))
	mouse_entered.connect(grab_focus)
	refresh()


func refresh() -> void:
	if subject:
		_picture.show_texture(CodexInfo.picture(subject), CodexInfo.is_known(subject))
