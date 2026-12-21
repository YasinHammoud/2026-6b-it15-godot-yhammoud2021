class_name ChainLink
extends Area2D
## Chain Drive: a brass chain stretched between two shots fired in a row. It hurts the
## enemies it touches, each one every `hurt_every` seconds (never winding the watch),
## and, tuned, stops enemy bullets. It goes when either shot is gone.

const SCENE: String = "res://scenes/bullets/chain_link.tscn"

@export var hurt_every: float = 0.2
## Enemy bullets this close to the chain are stopped (tuned only).
@export var block_width: float = 4.0

var damage: int = 1
var blocks: bool = false
var _a: Node2D
var _b: Node2D
var _age: float = 0.0
## Enemy instance id -> when it may be hurt again.
var _next_hurt: Dictionary = {}

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _shape: RectangleShape2D = $CollisionShape2D.shape


## A chain between shots `a` and `b`, added to the scene `a` is in.
static func join(a: Node2D, b: Node2D, hit_damage: int, stops_bullets: bool) -> ChainLink:
	var link: ChainLink = (load(SCENE) as PackedScene).instantiate()
	link._a = a
	link._b = b
	link.damage = hit_damage
	link.blocks = stops_bullets
	a.get_parent().add_child(link)
	link._stretch()
	return link


func _ready() -> void:
	_shape = _shape.duplicate()  # every chain has its own length
	$CollisionShape2D.shape = _shape


func _physics_process(delta: float) -> void:
	if not _ends_alive():
		queue_free()
		return
	_stretch()
	if blocks:
		_block()
	_age += delta
	_hurt()


func _ends_alive() -> bool:
	return is_instance_valid(_a) and is_instance_valid(_b) and not _a.is_queued_for_deletion() and not _b.is_queued_for_deletion()


func _stretch() -> void:
	if not _ends_alive():
		return
	var from: Vector2 = _a.global_position
	var to: Vector2 = _b.global_position
	global_position = (from + to) / 2.0
	rotation = (to - from).angle()
	var length: float = maxf(from.distance_to(to), 1.0)
	_sprite.region_rect = Rect2(0.0, 0.0, length, _sprite.texture.get_height())
	_shape.size = Vector2(length, _sprite.texture.get_height())


func _hurt() -> void:
	for body: Node2D in get_overlapping_bodies():
		var id: int = body.get_instance_id()
		if body.is_in_group(&"enemies") and body.has_method("take_hit") and _age >= _next_hurt.get(id, 0.0):
			_next_hurt[id] = _age + hurt_every
			body.take_hit(damage)


func _block() -> void:
	var from: Vector2 = _a.global_position
	var to: Vector2 = _b.global_position
	for theirs: Node2D in get_tree().get_nodes_in_group(&"enemy_bullets"):
		var p: Vector2 = theirs.global_position
		if Geometry2D.get_closest_point_to_segment(p, from, to).distance_to(p) <= block_width:
			Fx.spawn(theirs, Fx.PICKUP_FLASH, p)
			theirs.queue_free()
