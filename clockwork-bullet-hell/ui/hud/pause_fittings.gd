class_name PauseFittings
extends Label
## Placed hidden in the HUD next to the pause menu: the worn watch's fitting
## slots and what each fitting does. The HUD shows it while paused.

const SLOT_NAMES: Dictionary[int, String] = {
	FittingData.Slot.BALANCE: "Balance",
	FittingData.Slot.BARREL: "Barrel",
	FittingData.Slot.GEAR_TRAIN: "Gear Train",
}

var _fittings: FittingSlots


func bind(fittings: FittingSlots) -> void:
	_fittings = fittings
	fittings.changed.connect(refresh)
	refresh()


func refresh() -> void:
	if _fittings == null:
		return
	var lines: PackedStringArray = ["FITTINGS"]
	for slot: int in SLOT_NAMES:
		if not _fittings.is_open(slot):
			continue
		var fitting: FittingData = _fittings.get_fitting(slot)
		if fitting == null:
			lines.append("%s: empty" % SLOT_NAMES[slot])
		else:
			lines.append("%s: %s" % [SLOT_NAMES[slot], fitting.display_name])
			if fitting.description != "":
				lines.append("   " + fitting.description.replace("\n", " "))
	text = "\n".join(lines)
