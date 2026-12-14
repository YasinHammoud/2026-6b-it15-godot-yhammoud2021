class_name BossPiece
extends StaticBody2D
## A breakable piece of a boss (e.g. the Da Vinci Tank's cannon turret), placed
## as a child of the boss scene: its own hitbox (the CollisionShape2D children,
## layer 3 like enemies, so player bullets hit it), Health and Sprite2D. Hits
## land on the piece only, not on the boss. At 0 HP it breaks: the hitbox turns
## off, the sprite shows `broken_texture` (or hides), its fitting drops on the
## floor of the room and `broken` is emitted so the boss can drop an attack.

signal broken(piece: BossPiece)

const FITTING_PICKUP: PackedScene = preload("res://scenes/pickups/fitting_pickup.tscn")

@export var data: BossPieceData
## Shown after the piece breaks (e.g. stumps). Empty hides the sprite.
@export var broken_texture: Texture2D

var is_broken: bool = false
var _flash: float = 0.0

@onready var health: Health = $Health
@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	health.max_hp = data.max_hp
	health.reset()
	health.died.connect(_break)


func _process(delta: float) -> void:
	_flash = maxf(_flash - delta, 0.0)
	_sprite.modulate = Fx.hit_flash_color() if _flash > 0.0 else Color.WHITE


## Called by player bullets. Returns false if the hit was ignored.
func take_hit(amount: int) -> bool:
	if is_broken:
		return false
	var landed: bool = health.take_damage(amount)
	if landed:
		_flash = 0.08
		AudioManager.play(&"hit_enemy", -3.0)
	return landed


func _break() -> void:
	is_broken = true
	for child in get_children():
		if child is CollisionShape2D:
			child.set_deferred(&"disabled", true)
	_sprite.texture = broken_texture
	_sprite.visible = broken_texture != null
	AudioManager.play(&"enemy_death")
	Fx.spawn(self, Fx.DEATH_PUFF, global_position)
	Fx.shake(self, &"boss_phase")
	GameState.add_score(data.score)
	_drop_fitting()
	broken.emit(self)


## The fitting lands where the piece was, in the room (not on the moving boss).
func _drop_fitting() -> void:
	if data.fitting == null:
		return
	var parent: Node = _room()
	var pickup := FITTING_PICKUP.instantiate() as FittingPickup
	pickup.fitting = data.fitting
	pickup.position = (parent as Node2D).to_local(global_position) if parent is Node2D else global_position
	parent.add_child.call_deferred(pickup)


## The Room the boss is in, else the node that holds the boss.
func _room() -> Node:
	var boss: Node = self
	var node: Node = get_parent()
	while node != null and not node is Room:
		if node is Boss:
			boss = node
		node = node.get_parent()
	return node if node != null else boss.get_parent()
