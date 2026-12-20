class_name TreasureChest
extends Area2D
## A chest placed in a treasure room. `interact` (E) next to it opens it once: it spills
## `cogs` brass cogs and `loot_count` pickups from `loot` around itself.
## Loot from a chest never vanishes (it is still cleared when you leave the room).
## With folio_chance it also throws out a SealedCase holding the codex folio of a
## locked watch (Unlocks.wanted_folio()), if one can be found yet. With page_chance it
## throws out another one holding the floor's next loose page (`pages`).

@export var cogs: int = 10
## More cogs when it has no loose page to give (the chests in secret rooms).
@export var cogs_without_page: int = 0
@export var loot: DropTable
@export var loot_count: int = 1
@export var cog_scene: PackedScene
@export var open_texture: Texture2D
## How far the loot is thrown from the chest.
@export var spread: float = 28.0
@export_range(0.0, 1.0) var folio_chance: float = 0.35
@export var case_scene: PackedScene
## The floor's loose pages, set on the chest placed in each treasure room.
@export var pages: PageList
@export_range(0.0, 1.0) var page_chance: float = 0.6

var opened: bool = false

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	add_to_group(Interactor.GROUP)


func interact_prompt() -> String:
	return "" if opened else "Open chest"


func interact(_player: Player) -> void:
	if opened:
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
	_throw_folio(rng)
	var amount: int = cogs if _throw_page(rng) else cogs + cogs_without_page
	for i in amount:
		if cog_scene:
			_throw(cog_scene, rng, spread * 0.7, false)


func _throw(scene: PackedScene, rng: RandomNumberGenerator, dist: float, keep: bool) -> void:
	var pickup: Node2D = scene.instantiate()
	var angle: float = rng.randf_range(0.0, PI)  # in front of (below) the chest
	pickup.position = position + Vector2.from_angle(angle) * rng.randf_range(dist * 0.6, dist) + Vector2(0, 8)
	if keep and pickup is Pickup:
		(pickup as Pickup).lifetime = 0.0
	get_parent().add_child.call_deferred(pickup)


func _throw_folio(rng: RandomNumberGenerator) -> void:
	if case_scene == null or rng.randf() >= folio_chance:
		return
	var wanted: WatchUnlock = Unlocks.wanted_folio(rng)
	if wanted == null:
		return
	var case_node: SealedCase = case_scene.instantiate()
	case_node.unlock = wanted
	_place_case(case_node, Vector2(0, -24))


## True if a page came out.
func _throw_page(rng: RandomNumberGenerator) -> bool:
	if case_scene == null or pages == null or rng.randf() >= page_chance:
		return false
	if pages.next_missing() == null:
		return false
	var case_node: SealedCase = case_scene.instantiate()
	case_node.pages = pages
	_place_case(case_node, Vector2(36, -4))
	return true


func _place_case(case_node: SealedCase, offset: Vector2) -> void:
	case_node.chance = 1.0
	case_node.position = position + offset
	get_parent().add_child.call_deferred(case_node)
