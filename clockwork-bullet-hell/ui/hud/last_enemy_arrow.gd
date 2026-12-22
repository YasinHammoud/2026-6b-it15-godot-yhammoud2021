class_name LastEnemyArrow
extends Sprite2D
## A small brass arrow next to the player that points at the last enemy of the room (or of
## the wave), so nobody has to search for a forgotten mine. It comes when that enemy has been
## alone for `delay` seconds and is off the screen. Not for bosses. The art points right.

## Seconds the last enemy is alone before the arrow shows.
@export var delay: float = 4.0
## How far from the player it floats, and how far it nudges toward the enemy.
@export var distance: float = 34.0
@export var nudge: float = 3.0
## Kept this far inside the screen.
const SCREEN_MARGIN: float = 12.0

var player: Player
var _room: Room
var _alone: float = 0.0


func _ready() -> void:
	hide()


## The room the player is in now.
func track(room: Room) -> void:
	_room = room
	_alone = 0.0
	hide()


func _process(delta: float) -> void:
	var enemy: Node2D = _last_enemy()
	_alone = _alone + delta if enemy else 0.0
	visible = _alone >= delay and player.visible and not _is_on_screen(enemy)
	if not visible:
		return
	var from: Vector2 = player.get_global_transform_with_canvas().origin
	var to: Vector2 = enemy.get_global_transform_with_canvas().origin
	var way: Vector2 = from.direction_to(to)
	var screen: Rect2 = get_viewport_rect().grow(-SCREEN_MARGIN)
	position = (from + way * (distance + sin(_alone * 6.0) * nudge)).clamp(screen.position, screen.end)
	rotation = way.angle()


## The only enemy left, or null while there are more, none, or only a boss.
func _last_enemy() -> Node2D:
	if player == null or _room == null or _room.enemies_left != 1:
		return null
	var alive: Array[Node] = _room.get_enemies()
	return null if alive.size() != 1 or alive[0] is Boss else alive[0] as Node2D


func _is_on_screen(enemy: Node2D) -> bool:
	return get_viewport_rect().has_point(enemy.get_global_transform_with_canvas().origin)
