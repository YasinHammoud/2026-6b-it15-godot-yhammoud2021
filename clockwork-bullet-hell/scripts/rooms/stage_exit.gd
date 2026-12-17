class_name StageExit
extends Area2D
## The way up to the next floor, placed under a boss room's `Props` as `Lift`
## (`escapement_stair.tscn`: the floor's giant escapement wheel, GDD "Story").
## It stands jammed (frame 0) for the whole fight. When the boss dies the Stage
## calls `open()`; the first time the player walks up to it, it unjams (`Anim`
## "unjam": the teeth fold into a stair), then `interact` (E) emits `used` once.
## Only looks and lore: the Stage does the same as with the old lift.

signal used

## Shown over the stair, after the interact key.
@export var prompt: String = "Climb the gear stair"
## Replaces the room's minimap icon once the stair is unlocked.
@export var map_icon: Texture2D

## True once the boss is dead.
var is_open: bool = false
var _unjammed: bool = false
var _used: bool = false

@onready var _anim: AnimationPlayer = get_node_or_null(^"Anim")


func _ready() -> void:
	monitoring = false
	add_to_group(Interactor.GROUP)
	body_entered.connect(_on_body_entered)
	if _anim:
		_anim.play(&"jammed")


func open() -> void:
	if is_open:
		return
	is_open = true
	set_deferred(&"monitoring", true)


func interact_prompt() -> String:
	return prompt if _unjammed and not _used else ""


func interact(_player: Player) -> void:
	_used = true
	used.emit()


func _on_body_entered(body: Node2D) -> void:
	if not is_open or _unjammed or not body is Player:
		return
	AudioManager.play(&"room_clear")
	if _anim:
		_anim.play(&"unjam")
		await _anim.animation_finished
	_unjammed = true
