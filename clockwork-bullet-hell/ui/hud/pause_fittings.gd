class_name PauseFittings
extends PanelContainer
## The pause screen's fitting list: one placed `Rows/RowN` per slot the worn watch
## has (Balance, Barrel, Gear Train, in that order; Gold has 4), each with a
## Frame (+ Icon), a Name and what it does. `Closed` names slots this watch
## lacks. `pairs_panel` (under the controls) says what worn pairs add (FittingPair).

const SLOT_NAMES: Dictionary[int, String] = {
	FittingData.Slot.BALANCE: "Balance",
	FittingData.Slot.BARREL: "Barrel",
	FittingData.Slot.GEAR_TRAIN: "Gear Train",
}

@export var pairs_panel: Control

var _fittings: FittingSlots

@onready var _rows: Array[Node] = $List/Rows.get_children()
@onready var _closed: Label = $List/Closed


## The language was switched: texts put together in code are built again.
func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		refresh()


func bind(fittings: FittingSlots) -> void:
	_fittings = fittings
	fittings.changed.connect(refresh)
	refresh()


func refresh() -> void:
	if _fittings == null:
		return
	var i := 0
	var closed: PackedStringArray = []
	for slot: int in SLOT_NAMES:
		var held: Array[FittingData] = _fittings.fittings_in(slot)
		var cap: int = _fittings.capacity(slot)
		if cap == 0:
			closed.append(tr(SLOT_NAMES[slot]))
		for n in cap:
			if i < _rows.size():
				_fill(_rows[i], SLOT_NAMES[slot], held[n] if n < held.size() else null)
			i += 1
	for r in range(i, _rows.size()):
		_rows[r].hide()
	var lines: PackedStringArray = []
	for pair in _fittings.pairs:
		lines.append("%s:\n%s" % [_fittings.pair_name(pair), tr(pair.description)])
	pairs_panel.visible = not lines.is_empty()
	(pairs_panel.get_node(^"Text") as Label).text = "\n".join(lines)
	_closed.visible = not closed.is_empty()
	_closed.text = tr("%s slot: Silver or Gold watch") % ", ".join(closed)


func _fill(row: Node, slot_name: String, fitting: FittingData) -> void:
	row.show()
	(row.get_node("Frame/Icon") as TextureRect).texture = fitting.icon if fitting else null
	(row.get_node("Frame/Icon/Tuned") as TextureRect).visible = fitting != null and fitting.is_tuned
	(row.get_node("Text/Name") as Label).text = fitting.display_name if fitting else tr("%s: empty") % tr(slot_name)
	var desc: Label = row.get_node("Text/Desc")
	desc.text = fitting.effect_text().replace("\n", " ") if fitting else ""
	desc.visible = fitting != null and desc.text != ""
	row.modulate.a = 1.0 if fitting else 0.6
