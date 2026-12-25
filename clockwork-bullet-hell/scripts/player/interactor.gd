class_name Interactor
extends Node2D
## The player's one interaction system, placed under the Player as `Interactor`.
## Anything in the group `interactables` (an Area2D) can be used: when it overlaps
## the player and its `interact_prompt()` is not empty, the nearest one shows its
## prompt in the placed `Prompt` label ("[E] Take ...") and `interact` (E) calls its
## `interact(player)`. Only one thing is used per press.
## An interactable needs: `interact_prompt() -> String` ("" = can't be used now)
## and `interact(player: Player) -> void`; optional `interact_offset() -> Vector2`
## moves the prompt (for props with their own label above them).

## Another thing (or null) can be used now (the HUD lights the slot of a fitting).
signal target_changed(target: Area2D)

const GROUP := &"interactables"

## Where the prompt sits above the target.
@export var prompt_offset: Vector2 = Vector2(0, -35)

## What `interact` would use now, or null.
var target: Area2D = null:
	set(value):
		if value == target:
			return
		target = value
		target_changed.emit(value)

@onready var _player: Player = get_parent() as Player
@onready var _prompt: Label = $Prompt


func _ready() -> void:
	_prompt.top_level = true
	_prompt.hide()


## Whoever stops the player (an open panel in the workshop) also stops the prompt. It is top level
## and would stay on the screen otherwise.
func _notification(what: int) -> void:
	if what == NOTIFICATION_DISABLED and is_node_ready():
		target = null
		_prompt.hide()


func _physics_process(_delta: float) -> void:
	target = _find_target()
	if target == null:
		_prompt.hide()
		return
	var key: String = Settings.action_label(&"interact")
	_prompt.text = "%s %s" % [PadNames.framed(key), tr(target.call(&"interact_prompt"))]
	_prompt.reset_size()  # the dark plate is as wide as the text
	var offset: Vector2 = prompt_offset
	if target.has_method(&"interact_offset"):
		offset = target.call(&"interact_offset")
	_prompt.global_position = target.global_position + offset - Vector2(_prompt.size.x * 0.5, 0)
	_prompt.show()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"interact") or not _player.visible:
		return
	var used: Area2D = _find_target()
	if used == null:
		return
	get_viewport().set_input_as_handled()
	used.call(&"interact", _player)
	target = null
	_prompt.hide()


func _find_target() -> Area2D:
	if _player == null or not _player.visible:
		return null
	var best: Area2D = null
	var best_dist: float = INF
	for node in get_tree().get_nodes_in_group(GROUP):
		var area := node as Area2D
		if area == null or not area.is_visible_in_tree() or not area.monitoring:
			continue
		if not area.overlaps_body(_player) or String(area.call(&"interact_prompt")).is_empty():
			continue
		var dist: float = area.global_position.distance_squared_to(_player.global_position)
		if dist < best_dist:
			best_dist = dist
			best = area
	return best
