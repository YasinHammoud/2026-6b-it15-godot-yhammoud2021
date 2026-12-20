class_name WatchCard
extends Button
## One watch on the Collectibles and watch-select screens. Place one card per
## WatchUnlock in the panel's Grid. Locked watches show a dark silhouette of the
## icon, "???" and the unlock hint.

signal picked(unlock: WatchUnlock)

@export var unlock: WatchUnlock
## Tint of a locked watch's icon (its silhouette).
@export var silhouette_color: Color = Color(0.08, 0.06, 0.05, 1.0)

@onready var _icon: TextureRect = $Icon
@onready var _name: Label = $Name
@onready var _text: Label = $Text


func _ready() -> void:
	pressed.connect(func() -> void: picked.emit(unlock))
	refresh()


func is_unlocked() -> bool:
	return unlock != null and Unlocks.is_unlocked(unlock)


func refresh() -> void:
	if unlock == null or unlock.watch == null:
		return
	var open := is_unlocked()
	_icon.texture = unlock.watch.icon
	_icon.modulate = Color.WHITE if open else silhouette_color
	_name.text = unlock.watch.display_name if open else "???"
	if open:
		_text.text = tr("%s\nEarly: up to -%d tick") % [tr(unlock.watch.description), unlock.watch.tick_cost]
	elif unlock.is_crafted():
		_text.text = tr("Tier %d\nAssembled at the workshop bench") % unlock.tier
	elif unlock.needs_folio:
		_text.text = tr("Tier %d\nIts folio hides in the tower") % unlock.tier
	else:
		_text.text = tr("Tier %d\n\"%s\"") % [unlock.tier, tr(unlock.hint)]
