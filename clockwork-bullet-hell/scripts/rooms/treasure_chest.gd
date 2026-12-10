class_name TreasureChest
extends Area2D
## A chest placed in a treasure room. Touching it opens it once: it spills
## `cogs` brass cogs and `loot_count` pickups from `loot` around itself.
## Loot from a chest never vanishes (it is still cleared when you leave the room).

@export var cogs: int = 10
@export var loot: DropTable
@export var loot_count: int = 1
@export var cog_scene: PackedScene
@export var open_texture: Texture2D
## How far the loot is thrown from the chest.
@export var spread: float = 28.0

var opened: bool = false

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if opened or not body is Player:
		return
	opened = true
	_sprite.texture = open_texture
	AudioManager.play(&"pickup")
	Fx.spawn(self, Fx.PICKUP_FLASH, global_position)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in loot_count:
		var scene: PackedScene = loot.pick(rng) if loot else null
		if scene:
			_throw(scene, rng, spread, true)
	for i in cogs:
		if cog_scene:
			_throw(cog_scene, rng, spread * 0.7, false)


func _throw(scene: PackedScene, rng: RandomNumberGenerator, dist: float, keep: bool) -> void:
	var pickup: Node2D = scene.instantiate()
	var angle: float = rng.randf_range(0.0, PI)  # in front of (below) the chest
	pickup.position = position + Vector2.from_angle(angle) * rng.randf_range(dist * 0.6, dist) + Vector2(0, 8)
	if keep and pickup is Pickup:
		(pickup as Pickup).lifetime = 0.0
	get_parent().add_child.call_deferred(pickup)
