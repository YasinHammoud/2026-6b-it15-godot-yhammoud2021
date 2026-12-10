class_name MinimapCell
extends Control
## One grid spot of the minimap: a room box, its icon and the door links to the
## right and below. Textures are set in minimap_cell.tscn (assets/ui/minimap/).

enum State { HIDDEN, SEEN, VISITED, CURRENT }

@export var seen_texture: Texture2D
@export var visited_texture: Texture2D
@export var current_texture: Texture2D

@onready var _room: TextureRect = $Room
@onready var _icon: TextureRect = $Icon
@onready var _link_right: TextureRect = $LinkRight
@onready var _link_down: TextureRect = $LinkDown


func show_state(state: State, icon: Texture2D, link_right: bool, link_down: bool) -> void:
	_room.visible = state != State.HIDDEN
	_room.texture = [null, seen_texture, visited_texture, current_texture][state]
	_icon.texture = icon
	_icon.visible = state != State.HIDDEN and icon != null
	_link_right.visible = link_right
	_link_down.visible = link_down
