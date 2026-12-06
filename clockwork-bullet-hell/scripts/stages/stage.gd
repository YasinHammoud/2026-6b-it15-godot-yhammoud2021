class_name Stage
extends Node2D
## Plays a StageData: loads one room at a time, keeps the player (and HP)
## between rooms, and fades between them when the player takes the exit door.

@export var data: StageData
@export var fade_time: float = 0.25

var room: Room
var room_index: int = -1
var _busy: bool = false

@onready var _player: Player = $Player
@onready var _hud: Hud = $Hud
@onready var _room_slot: Node2D = $RoomSlot
@onready var _fade: ColorRect = $Fade/ColorRect


func _ready() -> void:
	_hud.bind(_player)
	_player.died.connect(_on_player_died)
	_load_room(0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()


func _load_room(index: int) -> void:
	if room:
		room.queue_free()
	_clear_bullets()
	room_index = index
	room = data.room_at(index).instantiate()
	_room_slot.add_child(room)
	_player.global_position = room.spawn.global_position
	room.cleared.connect(_on_room_cleared)
	room.exited.connect(_on_room_exited)
	_hud.set_room_label("%s  -  room %d / %d" % [data.display_name, index + 1, data.room_count()])
	for enemy in room.get_enemies():
		if enemy is Boss:
			_hud.show_boss(enemy)


func _on_room_exited() -> void:
	if _busy:
		return
	if data.room_at(room_index + 1) == null:
		_hud.show_message("STAGE CLEAR\nPress R to play again")
		return
	_busy = true
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, fade_time)
	tween.tween_callback(_load_room.bind(room_index + 1))
	tween.tween_property(_fade, "color:a", 0.0, fade_time)
	tween.tween_callback(func() -> void: _busy = false)


func _on_room_cleared() -> void:
	_clear_bullets()
	_player.health.heal(data.clear_refill_ticks)
	_hud.flash_message("ROOM CLEARED  +%d tick" % data.clear_refill_ticks)


func _on_player_died() -> void:
	_hud.show_message("YOUR WATCH STOPPED\nPress R to restart")


func _clear_bullets() -> void:
	for group: StringName in [&"enemy_bullets", &"player_bullets"]:
		for bullet in get_tree().get_nodes_in_group(group):
			bullet.queue_free()
