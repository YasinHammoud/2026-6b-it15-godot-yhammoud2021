class_name TickingLure
extends Sprite2D
## Ticking Lure fitting: a loud clock left where the watch was used. For `time` seconds the
## enemies aim at it instead of the player (Enemy.foe; bosses ignore it). It only draws fire:
## it never shoots, and their bullets fly through it. Each tick rocks the striker (2 frames).
## Its timers pause with the game; the stage frees it on a room change.

const GROUP: StringName = &"lures"

var time: float = 2.0


func _ready() -> void:
	add_to_group(GROUP)
	add_to_group(&"room_effects")
	$Tick.timeout.connect(_tick)
	get_tree().create_timer(maxf(time, 0.05), false).timeout.connect(queue_free)
	_tick()


## The nearest lure to `from`, or null.
static func nearest(from: Node2D) -> Node2D:
	var best: Node2D = null
	for lure: Node2D in from.get_tree().get_nodes_in_group(GROUP):
		if lure.is_queued_for_deletion():
			continue
		if best == null or from.global_position.distance_squared_to(lure.global_position) \
				< from.global_position.distance_squared_to(best.global_position):
			best = lure
	return best


## Enemy blasts and beams that reach it do nothing.
func take_hit(_amount: int) -> bool:
	return false


func _tick() -> void:
	frame = (frame + 1) % hframes
	AudioManager.play(&"watch_tick", -2.0)
