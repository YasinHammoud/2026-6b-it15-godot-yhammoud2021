class_name FloorSlot
extends Sprite2D
## One room spot of a FloorPlan. Its grid cell comes from its position
## (FloorPlan.CELL px per cell); slots next to each other are joined by a door.
## The sprite (and its Icon child) only show the plan in the editor.

## SPECIAL is the treasure room, SURPRISE a rest, bell or lender room.
enum Role { START, FIGHT, SPECIAL, SHOP, BOSS, SURPRISE }

## Which stage rooms may fill this slot: StartRoom, Rooms/Pool, Rooms/Special,
## Rooms/Shops, Rooms/BossRooms or Rooms/Surprise.
@export var role: Role = Role.FIGHT


func cell() -> Vector2i:
	return Vector2i((position / FloorPlan.CELL).round())
