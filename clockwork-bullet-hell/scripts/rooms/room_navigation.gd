class_name RoomNavigation
extends NavigationRegion2D
## The room's walkable floor for enemy pathfinding (EnemyBrain asks the navigation
## map for a path around cover). Baked when the room starts, from the inside of the
## walls minus every static body under the room's `Obstacles` (pillars, cover walls),
## so it always fits the room's current size and layout.

## How far paths keep from walls and cover (about the radius of a mid-sized enemy).
@export var agent_radius: float = 10.0


## Bakes the walkable area: `inner` (room-local rect inside the walls) minus `obstacles`.
func bake_room(inner: Rect2, obstacles: Node2D) -> void:
	var poly := NavigationPolygon.new()
	poly.agent_radius = agent_radius
	poly.parsed_geometry_type = NavigationPolygon.PARSED_GEOMETRY_STATIC_COLLIDERS
	poly.parsed_collision_mask = 33  # world and water
	poly.source_geometry_mode = NavigationPolygon.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
	poly.add_outline(PackedVector2Array([
		inner.position, Vector2(inner.end.x, inner.position.y),
		inner.end, Vector2(inner.position.x, inner.end.y)]))
	var source := NavigationMeshSourceGeometryData2D.new()
	NavigationServer2D.parse_source_geometry_data(poly, source, obstacles)
	NavigationServer2D.bake_from_source_geometry_data(poly, source)
	navigation_polygon = poly
