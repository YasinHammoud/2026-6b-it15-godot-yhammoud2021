@tool
class_name ShopPedestal
extends Area2D
## One item for sale in a shop room, placed in the editor. Set `item`, `price`
## and `icon` in the Inspector; the item sprite and price tag follow live.
## Standing on it shows the item's name; `interact` (E) buys it if you have the
## cogs and can use it right now.

@export var item: PickupData:
	set(value):
		item = value
		_refresh()
@export var price: int = 5:
	set(value):
		price = value
		_refresh()
@export var icon: Texture2D:
	set(value):
		icon = value
		_refresh()
## Sells a watch fitting instead of `item`: one of these, picked when you first
## come in and never one you wear (the editor shows the first). Its icon is the fitting's own.
@export var fittings: Array[FittingData] = []:
	set(value):
		fittings = value
		_refresh()
## Where a fitting swapped out by the purchase is dropped.
@export var fitting_drop_scene: PackedScene

var _fitting: FittingData

const COLOR_OK := Color(1, 0.85, 0.54)
const COLOR_NO := Color(0.9, 0.35, 0.3)

var sold: bool = false

@onready var _item_sprite: Sprite2D = $Item
@onready var _price_label: Label = $Price
@onready var _name_label: Label = $ItemName

var _time: float = 0.0


func _ready() -> void:
	set_physics_process(not Engine.is_editor_hint() and not fittings.is_empty())
	_refresh()
	if Engine.is_editor_hint():
		return
	_name_label.hide()
	add_to_group(Interactor.GROUP)
	body_entered.connect(func(body: Node) -> void: if body is Player and not sold: _name_label.show())
	body_exited.connect(func(body: Node) -> void: if body is Player: _hide_name())
	GameState.cogs_changed.connect(func(_c: int) -> void: _refresh())


## The first frame somebody is in the shop (rooms stand still until then): now it is known
## what you wear.
func _physics_process(_delta: float) -> void:
	set_physics_process(false)
	var worn: FittingSlots = (get_tree().get_first_node_in_group(&"player") as Player).fittings
	var from: Array[FittingData] = worn.fresh(fittings)
	if from.is_empty():
		from = worn.unworn(fittings)
	var table: GradeTable = GradeTable.shared()
	var rng := RandomNumberGenerator.new()
	rng.seed = randi()  # offers are not part of run_seed replays
	var dealt: Array[FittingData] = table.deal(from, 1, clampi(GameState.stage_number, 1, 3), FittingData.Grade.D, rng)
	if dealt.is_empty():
		sold = true  # you wear all it has
	else:
		_fitting = dealt[0]
		price = table.price_for(_fitting.grade, rng)
	_refresh()


## The fitting on it, or null.
func fitting_for_sale() -> FittingData:
	return null if sold else _fitting


## The language was switched: texts put together in code are built again.
func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_refresh()


func interact_prompt() -> String:
	return "" if sold else tr("Buy (%d cogs)") % price


func interact_offset() -> Vector2:
	return Vector2(0, -42)  # above the item name


func interact(player: Player) -> void:
	_buy(player)


func _hide_name() -> void:
	_name_label.hide()
	_refresh()  # resets a refusal back to the item's name


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or sold:
		return
	_time += delta
	_item_sprite.position.y = -4.0 + sin(_time * 3.0) * 1.5


func _buy(player: Player) -> void:
	if sold:
		return
	_name_label.show()
	if GameState.cogs < price:
		_name_label.text = tr("Need %d cogs") % price
		AudioManager.play(&"menu_click")
		return
	if _fitting:
		if not player.fittings.can_fit(_fitting):
			_name_label.text = "Needs a Silver watch"
			return
		if player.fittings.has(_fitting):
			_name_label.text = "Already fitted"
			return
		_drop(player.fittings.fit(_fitting))
		AudioManager.play(&"pickup")
	elif not player.apply_pickup(item):
		_name_label.text = "No use right now"
		return
	GameState.spend_cogs(price)
	sold = true
	_name_label.hide()
	_refresh()


## The fitting a purchase swapped out lands in front of the pedestal.
func _drop(old: FittingData) -> void:
	if old == null or fitting_drop_scene == null:
		return
	var pickup: FittingPickup = fitting_drop_scene.instantiate()
	pickup.fitting = old
	pickup.position = position + Vector2(0, 28)
	get_parent().add_child.call_deferred(pickup)


func _refresh() -> void:
	if not is_node_ready():
		return
	var shown: FittingData = _fitting
	if shown == null and not fittings.is_empty():
		shown = fittings[0]
	_item_sprite.texture = shown.icon if shown else icon
	_item_sprite.visible = not sold
	_name_label.text = shown.display_name if shown else (item.display_name if item else "?")
	if sold:
		_price_label.text = "SOLD"
		_price_label.modulate = Color(0.6, 0.55, 0.5)
		return
	_price_label.text = "%d" % price
	var affordable: bool = Engine.is_editor_hint() or GameState.cogs >= price
	_price_label.modulate = COLOR_OK if affordable else COLOR_NO
