@tool
class_name FittingPickup
extends Area2D
## A watch fitting on the floor: placed in a room (set `fitting` in the Inspector,
## the icon follows live) or dropped by a swap. Standing on it shows its name and
## effect; `interact` (E, through the player's `Interactor`) fits it to the worn
## watch. If that slot was full, the old fitting stays here instead. It never vanishes.
## If it completes a pair with what the player wears, the pair's bonus stands there too.

## Emitted when the player fits it (treasure offers remove the other choice).
signal taken(pickup: FittingPickup)

@export var fitting: FittingData:
	set(value):
		fitting = value
		_refresh()

## > 0: the time lender's, taking it lends him this many ticks (TimeLender).
var loan: int = 0
var _time: float = 0.0
## The fittings of the player standing on it.
var _reader: FittingSlots

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _mark: Sprite2D = $Sprite2D/Tuned
@onready var _name: Label = $Name


func _ready() -> void:
	_refresh()
	if not Engine.is_editor_hint():
		add_to_group(Interactor.GROUP)


## The language was switched: texts put together in code are built again.
func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_refresh()


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_time += delta
	_sprite.position.y = sin(_time * 4.0) * 2.0
	var near: bool = false
	for body in get_overlapping_bodies():
		if body is Player:
			near = true
			if not _name.visible:  # just stepped on it
				_reader = (body as Player).fittings
				_refresh()
	_name.visible = near and fitting != null


func interact_prompt() -> String:
	if fitting == null or _time < 0.2 or not is_visible_in_tree():
		return ""
	if loan > 0:
		return tr("Sign for %s (lends %d ticks)") % [tr(fitting.display_name), loan]
	return tr("Fit %s") % tr(fitting.display_name)


func interact(player: Player) -> void:
	if not player.fittings.can_fit(fitting):
		player.fittings.fit(fitting)  # refused: the HUD says why
		return
	if player.fittings.has(fitting):
		_name.text = "Already fitted"
		return
	var old: FittingData = player.fittings.fit(fitting)
	AudioManager.play(&"pickup")
	Fx.spawn(self, Fx.PICKUP_FLASH, global_position)
	taken.emit(self)
	if old:
		fitting = old  # the swapped-out fitting stays on this spot
	else:
		queue_free()


func _refresh() -> void:
	if not is_node_ready():
		return
	_sprite.texture = fitting.icon if fitting else null
	_mark.visible = fitting != null and fitting.is_tuned
	# Under the pickup while you stand on it: what it does (the prompt names it).
	_name.text = fitting.effect_text() if fitting else "?"
	var pair: FittingPair = _reader.would_pair(fitting) if fitting and is_instance_valid(_reader) else null
	if pair:
		_name.text += "\n+ " + tr(pair.description)