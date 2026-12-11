class_name FittingIcons
extends Control
## The worn watch's fitting slots under the wristwatch: one placed frame per slot
## (Balance, Barrel, GearTrain) with an Icon child. A slot the watch doesn't open
## shows `closed_frame`.

@export var open_frame: Texture2D
@export var closed_frame: Texture2D

var _fittings: FittingSlots

@onready var _frames: Dictionary[int, TextureRect] = {
	FittingData.Slot.BALANCE: $Balance,
	FittingData.Slot.BARREL: $Barrel,
	FittingData.Slot.GEAR_TRAIN: $GearTrain,
}


func bind(fittings: FittingSlots) -> void:
	_fittings = fittings
	fittings.changed.connect(refresh)
	refresh()


func refresh() -> void:
	if _fittings == null:
		return
	for slot: int in _frames:
		var frame: TextureRect = _frames[slot]
		var fitting: FittingData = _fittings.get_fitting(slot)
		frame.texture = open_frame if _fittings.is_open(slot) else closed_frame
		(frame.get_node("Icon") as TextureRect).texture = fitting.icon if fitting else null
		frame.tooltip_text = fitting.display_name if fitting else ""
