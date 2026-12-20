class_name PlayerAim
extends Sprite2D
## Where the player aims, placed under the Player as `Aim`: at the mouse, or with a
## controller along the right stick. The sprite is the crosshair, only shown with a
## controller (the mouse has its own, see Cursor). An untouched right stick keeps its
## last direction; after `follow_delay` without aiming or shooting you look where you walk
## (not while Encore notes hang: they wait for the direction you aimed in).

const WORLD_LAYER: int = 1

@export var distance: float = 110.0
@export var follow_delay: float = 0.6

var _dir: Vector2 = Vector2.LEFT
var _idle: float = 0.0

@onready var _player: Player = get_parent() as Player


func _ready() -> void:
	top_level = true
	hide()


func point() -> Vector2:
	if not Pad.active:
		return get_global_mouse_position()
	var stick: Vector2 = Pad.aim_stick()
	if stick != Vector2.ZERO:
		_dir = stick.normalized()
	return _player.global_position + _dir.rotated(_assist()) * distance


## Light aim assist, controller only: how far the aim leans toward the enemy nearest to
## the stick's direction. The pull fades out toward the edge of the cone, so it never snaps.
func _assist() -> float:
	var stats: PlayerStats = _player.stats
	var help: float = _player.gun.data.aim_help
	var cone: float = deg_to_rad(stats.aim_assist_degrees * help)
	if not Settings.aim_assist or not _player.armed or cone <= 0.0:
		return 0.0
	var best: float = cone
	for enemy: Node2D in get_tree().get_nodes_in_group(&"enemies"):
		var to: Vector2 = enemy.global_position - _player.global_position
		var off: float = _dir.angle_to(to)
		if absf(off) < absf(best) and to.length() < stats.aim_assist_range * help \
				and enemy.is_visible_in_tree() and _clear_shot(enemy.global_position):
			best = off
	return best * minf(stats.aim_assist_strength * help, 1.0) * (1.0 - absf(best) / cone)


func _clear_shot(to: Vector2) -> bool:
	var query := PhysicsRayQueryParameters2D.create(_player.global_position, to, WORLD_LAYER)
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func _process(delta: float) -> void:
	var at: Vector2 = point()
	visible = Pad.active and _player.armed
	global_position = at
	if not Pad.active:
		_dir = _player.global_position.direction_to(at)
		return
	var busy: bool = Pad.aim_stick() != Vector2.ZERO or (_player.armed and Input.is_action_pressed(&"shoot"))
	_idle = 0.0 if busy else _idle + delta
	var walk := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if _idle > follow_delay and walk != Vector2.ZERO and get_tree().get_first_node_in_group(PlayerNote.GROUP) == null:
		_dir = walk.normalized()


## The player is held still for a scene: no crosshair in it.
func _notification(what: int) -> void:
	if what == NOTIFICATION_DISABLED:
		hide()
