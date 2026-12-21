class_name Shrapnel
## Shrapnel Wheel shards (ShotTricks breaks a shot into them). Never more than the
## fitting's cap alive at once: shards join the scene deferred, so the ones still on
## their way count too. Shards never wind the watch.

const SCENE: PackedScene = preload("res://scenes/bullets/shard.tscn")
const GROUP: StringName = &"shards"
const FAN: float = 1.2  # radians either side of the way they fly
const SPEED: float = 0.8  # share of the breaking shot's speed

## Shard -> process frame it was made in, until it is in the scene.
static var _coming: Dictionary = {}


## `from.wall_shards` small shots fanned round `way`, half the damage. `hit` (the enemy
## that broke it, or null) is not hit again by them.
static func spawn(bullet: Bullet, way: Vector2, from: ShotTricks, hit: Node2D) -> void:
	var count: int = from.wall_shards
	if from.shard_cap > 0:
		count = mini(count, from.shard_cap - alive(bullet.get_tree()))
	var speed: float = bullet.velocity.length() * SPEED
	for i in count:
		var side: float = 0.0 if count == 1 else lerpf(-FAN, FAN, float(i) / (count - 1))
		var shard: Bullet = SCENE.instantiate()
		shard.setup(bullet.global_position, way.rotated(side) * speed, maxi(1, bullet.damage / 2))
		shard.winds_watch = false
		shard.tricks = from.shard_tricks(hit)
		_coming[shard] = Engine.get_process_frames()
		bullet.get_tree().current_scene.add_child.call_deferred(shard)


## Shards alive now or about to join the scene.
static func alive(tree: SceneTree) -> int:
	var now: int = Engine.get_process_frames()
	for shard: Variant in _coming.keys():  # Variant: a key may be freed already
		if not is_instance_valid(shard) or (shard as Node).is_inside_tree():
			_coming.erase(shard)
		elif now - int(_coming[shard]) > 1:  # its scene went away before it joined
			_coming.erase(shard)
			(shard as Node).free()
	var count: int = _coming.size()
	for shard: Node in tree.get_nodes_in_group(GROUP):
		if not shard.is_queued_for_deletion():
			count += 1
	return count
