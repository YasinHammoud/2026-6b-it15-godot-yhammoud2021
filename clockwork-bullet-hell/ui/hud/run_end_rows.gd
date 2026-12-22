class_name RunEndRows
extends VBoxContainer
## The results on the win and death screen: what ended the run, time, rooms, score, fittings,
## cogs kept and what the bench can build now. Rows without anything to say stay hidden.


func fill(won: bool, player: Player) -> void:
	var saved: bool = GameState.practice == null  # test games keep no cogs and no record
	_fill_killer(null if won else GameState.last_hit_by)
	var seconds: int = int(GameState.run_time)
	$Time/Value.text = "%d:%02d" % [seconds / 60, seconds % 60]
	$Rooms/Value.text = "%d / %d" % [GameState.rooms_cleared, GameState.rooms_total]
	$Score/Value.text = str(GameState.score)
	$Score/Best.visible = saved and Unlocks.new_best
	_fill_fittings(GameState.won_with if GameState.ending or player == null else player.fittings.all())
	$Cogs.visible = saved
	$Cogs/Value.text = "+%d" % Unlocks.last_banked
	var ready_names: PackedStringArray = []
	for u: WatchUnlock in Unlocks.LIST.unlocks:
		if Unlocks.can_craft(u):
			ready_names.append(tr(u.watch.display_name))
	$Bench.visible = saved and not ready_names.is_empty()
	$Bench.text = tr("Ready at the bench: %s") % ", ".join(ready_names)
	for row: Control in used():
		row.modulate.a = 0.0


## The rows that say something, from top to bottom.
func used() -> Array[Control]:
	var rows: Array[Control] = []
	for row: Control in get_children():
		if row.visible:
			rows.append(row)
	return rows


func _fill_killer(killer: Resource) -> void:
	$Killer.visible = killer != null
	if killer:
		$Killer/Frame/Picture.texture = CodexInfo.picture(killer)
		$Killer/Text/Name.text = killer.get(&"display_name")


func _fill_fittings(fittings: Array[FittingData]) -> void:
	$Fittings.visible = not fittings.is_empty()
	var icons: Array[Node] = $Fittings/Icons.get_children()
	for i in icons.size():
		icons[i].visible = i < fittings.size()
		if i < fittings.size():
			(icons[i] as TextureRect).texture = fittings[i].icon
