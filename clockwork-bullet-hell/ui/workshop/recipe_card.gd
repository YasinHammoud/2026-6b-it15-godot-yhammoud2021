class_name RecipeCard
extends Control
## One tier 2 or 3 watch on the bench: its recipe pieces (feat, folio, boss
## part, cogs) ticked off, and the Assemble button once everything is owned.
## Place one per bench watch under the BenchPanel's Grid.

@export var unlock: WatchUnlock
## Tint of a locked watch's icon (its silhouette).
@export var silhouette_color: Color = Color(0.08, 0.06, 0.05, 1.0)

@onready var _icon: TextureRect = $Icon
@onready var _name: Label = $Name
@onready var _pieces: Label = $Pieces
@onready var _assemble: Button = $Assemble


func _ready() -> void:
	_assemble.pressed.connect(_on_assemble)
	refresh()


func refresh() -> void:
	if unlock == null or unlock.watch == null:
		return
	var done := Unlocks.is_unlocked(unlock)
	_icon.texture = unlock.watch.icon
	_icon.modulate = Color.WHITE if done else silhouette_color
	_name.text = tr("%s  (tier %d)") % [tr(unlock.watch.display_name) if done else "???", unlock.tier]
	_pieces.text = _recipe_text()
	_assemble.disabled = not Unlocks.can_craft(unlock)
	_assemble.text = "Assembled" if done else tr("Assemble  %d cogs") % unlock.cog_cost


func _recipe_text() -> String:
	var lines: PackedStringArray = []
	if unlock.has_challenge():
		lines.append(tr("%s Feat: \"%s\"") % [_mark(Unlocks.has_feat(unlock)), tr(unlock.hint)])
	if unlock.needs_folio:
		lines.append(tr("%s Codex folio") % _mark(Unlocks.has_folio(unlock)))
	if unlock.part:
		var owned := Unlocks.has_part(unlock)
		lines.append("%s %s" % [_mark(owned), tr(unlock.part.display_name if owned else "A part of a fallen boss")])
	lines.append(tr("%s %d banked cogs") % [_mark(Unlocks.banked >= unlock.cog_cost), unlock.cog_cost])
	return "\n".join(lines)


func _mark(owned: bool) -> String:
	return "[x]" if owned else "[ ]"


func _on_assemble() -> void:
	if Unlocks.craft(unlock):
		AudioManager.play(&"unlock")
	for card in get_parent().get_children():
		if card is RecipeCard:
			(card as RecipeCard).refresh()
