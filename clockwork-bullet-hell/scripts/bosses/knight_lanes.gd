class_name KnightLanes
## Picks where the Mechanical Knight's cart rides next: a straight lane to one of nine spots
## of the room that passes beside the player, never at them, so the sword can reach.

const MARGIN: float = 64.0
const MIN_LENGTH: float = 200.0
## The lane stays at least this far from the player; this far is best for a slash.
const MIN_ASIDE: float = 50.0
const BEST_ASIDE: float = 66.0
const FREE_WAY: float = 140.0


static func pick(knight: CharacterBody2D, player: Vector2) -> Vector2:
	var from: Vector2 = knight.global_position
	var floor_rect: Rect2 = _floor(knight).grow(-MARGIN)
	var best: Vector2 = floor_rect.get_center()
	var best_score: float = INF
	for i in 9:
		var spot: Vector2 = floor_rect.position + floor_rect.size * Vector2(i % 3, i / 3) / 2.0
		if from.distance_to(spot) < MIN_LENGTH:
			continue
		var score: float = randf() * 40.0
		var aside: float = Geometry2D.get_closest_point_to_segment(player, from, spot).distance_to(player)
		score += absf(aside - BEST_ASIDE) if aside >= MIN_ASIDE else 2000.0 - aside
		if knight.test_move(knight.global_transform, from.direction_to(spot) * FREE_WAY):
			score += 5000.0  # a pillar or wall is in the way
		if score < best_score:
			best_score = score
			best = spot
	return best


static func centre(knight: Node) -> Vector2:
	return _floor(knight).get_center()


static func _floor(knight: Node) -> Rect2:
	var node: Node = knight.get_parent()
	while node and not node is Room:
		node = node.get_parent()
	return (node as Room).floor_rect()
