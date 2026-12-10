@tool
class_name ShopPedestal
extends Area2D
## One item for sale in a shop room, placed in the editor. Set `item`, `price`
## and `icon` in the Inspector; the item sprite and price tag follow live.
## Walking onto it buys the item if you have the cogs and can use it right now.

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

const COLOR_OK := Color(1, 0.85, 0.54)
const COLOR_NO := Color(0.9, 0.35, 0.3)

var sold: bool = false

@onready var _item_sprite: Sprite2D = $Item
@onready var _price_label: Label = $Price
@onready var _name_label: Label = $ItemName

var _time: float = 0.0


func _ready() -> void:
	_refresh()
	if Engine.is_editor_hint():
		return
	_name_label.hide()
	body_entered.connect(_on_body_entered)
	body_exited.connect(func(body: Node) -> void: if body is Player: _name_label.hide())
	GameState.cogs_changed.connect(func(_c: int) -> void: _refresh())


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or sold:
		return
	_time += delta
	_item_sprite.position.y = -4.0 + sin(_time * 3.0) * 1.5


func _on_body_entered(body: Node) -> void:
	var player := body as Player
	if player == null or sold:
		return
	_name_label.show()
	if GameState.cogs < price:
		_name_label.text = "Need %d cogs" % price
		AudioManager.play(&"menu_click")
		return
	if not player.apply_pickup(item):
		_name_label.text = "No use right now"
		return
	GameState.spend_cogs(price)
	sold = true
	_name_label.hide()
	_refresh()


func _refresh() -> void:
	if not is_node_ready():
		return
	_item_sprite.texture = icon
	_item_sprite.visible = not sold
	_name_label.text = item.display_name if item else "?"
	if sold:
		_price_label.text = "SOLD"
		_price_label.modulate = Color(0.6, 0.55, 0.5)
		return
	_price_label.text = "%d" % price
	var affordable: bool = Engine.is_editor_hint() or GameState.cogs >= price
	_price_label.modulate = COLOR_OK if affordable else COLOR_NO
