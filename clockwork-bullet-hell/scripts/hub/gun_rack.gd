class_name GunRack
extends WorkshopStation
## The workshop's gun rack: E swaps the gun carried next run for the next owned
## one (Unlocks.GUNS; the crossbow is owned once the Bowstring drops). Shows no
## prompt while only one gun is owned. `Held` shows the gun picked now.

@onready var _held: Sprite2D = $Held


func _ready() -> void:
	super._ready()
	_show()


func interact_prompt() -> String:
	var owned := Unlocks.owned_guns()
	return "" if owned.size() < 2 else tr("Take the %s") % tr(_next(owned).display_name)


func interact(_player: Player) -> void:
	var owned := Unlocks.owned_guns()
	if owned.size() < 2:
		return
	Unlocks.select_gun(_next(owned))
	AudioManager.play(&"pickup")
	_show()
	used.emit()


func _next(owned: Array[GunData]) -> GunData:
	var now: GunData = Unlocks.selected_gun(owned[0])
	return owned[(owned.find(now) + 1) % owned.size()]


func _show() -> void:
	var gun: GunData = Unlocks.selected_gun(Unlocks.GUNS[0])
	_held.texture = gun.sprite
