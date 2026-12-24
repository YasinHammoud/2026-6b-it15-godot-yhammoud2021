class_name CoverSense
extends RefCounted
## Whether the player hides behind cover, as an answer for the PlaceWatcher. Cover is whatever
## stops bullets and is no wall of the room, asked anew every time: it can break, drive off or
## appear.

const BEHIND: StringName = &"behind"
const OPEN: StringName = &"open"
const WORLD_LAYER: int = 1
## Pieces in a row that a line of sight is followed through at most.
const MOST_PIECES: int = 4

var _player: Player
var _rules: TrackingRules


func _init(player: Player, rules: TrackingRules) -> void:
	_player = player
	_rules = rules


## Empty if there is no cover to reach, or if something else is in between: a piece further off,
## or a wall from their Drafting Watch.
func answer(foe: Node2D) -> StringName:
	if _pieces(_rules.cover_reach).is_empty():
		return &""
	var from: Vector2 = _player.global_position
	var to: Vector2 = foe.global_position
	for wall: Node in _player.get_tree().get_nodes_in_group(DangerForecast.DRAFTING_WALLS):
		if wall.call(&"cut", from, to) != null:
			return &""
	var passed: Array[RID] = []
	for i in MOST_PIECES:
		var query := PhysicsRayQueryParameters2D.create(from, to, WORLD_LAYER, passed)
		var hit: Dictionary = _player.get_world_2d().direct_space_state.intersect_ray(query)
		if hit.is_empty():
			break
		passed.append(hit["rid"])
	if passed.is_empty():
		return OPEN
	var near: Array[RID] = _pieces(_rules.cover_near)
	return BEHIND if passed.any(func(piece: RID) -> bool: return piece in near) else &""


## A piece of cover or an inner wall is this near.
func is_beside(reach: float) -> bool:
	return not _pieces(reach).is_empty()


func _pieces(reach: float) -> Array[RID]:
	var circle := CircleShape2D.new()
	circle.radius = reach
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = circle
	query.transform = Transform2D(0.0, _player.global_position)
	query.collision_mask = WORLD_LAYER
	var found: Array[RID] = []
	for hit in _player.get_world_2d().direct_space_state.intersect_shape(query):
		if not (hit["collider"] is RoomWalls or hit["collider"] is Door):
			found.append(hit["rid"])
	return found
