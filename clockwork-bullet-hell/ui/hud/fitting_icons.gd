class_name FittingIcons
extends Control
## The worn watch's fittings under the wristwatch, no text: at most 3 placed
## frames (Slot1..Slot3, each with an Icon). Fitted ones first, then empty open
## slots; frames past the watch's slot count hide. More than 3 fittings (Gold)
## shows "+N" in `Extra`. The full list with names is on the pause screen.

const SHOWN := 3

var _fittings: FittingSlots

@onready var _frames: Array[TextureRect] = [$Slot1, $Slot2, $Slot3]
@onready var _extra: Label = $Extra


func bind(fittings: FittingSlots) -> void:
	_fittings = fittings
	fittings.changed.connect(refresh)
	refresh()


func refresh() -> void:
	if _fittings == null:
		return
	var held: Array[FittingData] = _fittings.all()
	var slots := 0
	for slot: int in FittingData.Slot.values():
		slots += _fittings.capacity(slot)
	for i in _frames.size():
		var fitting: FittingData = held[i] if i < held.size() else null
		_frames[i].visible = i < slots
		(_frames[i].get_node("Icon") as TextureRect).texture = fitting.icon if fitting else null
		(_frames[i].get_node("Icon/Tuned") as TextureRect).visible = fitting != null and fitting.is_tuned
	_extra.visible = held.size() > SHOWN
	_extra.text = "+%d" % (held.size() - SHOWN)
