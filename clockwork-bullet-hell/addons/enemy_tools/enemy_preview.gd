@tool
extends Control
## Editor-only sketch of the enemy the dock is about to create: its sprite at 3x with the
## hitbox circle and the size class range, the first bullet pattern as dots around it
## and, to the right, the player at keep_distance (scaled down). Only draws the tool's
## own preview; game visuals stay PNGs.

const Kinds := preload("res://addons/enemy_tools/enemy_kinds.gd")
const ZOOM := 3.0
const HITBOX := Color(0.3, 1.0, 0.45)
const RANGE := Color(1, 1, 1, 0.3)
const BULLET := Color(1.0, 0.45, 0.35)
const PLAYER := Color(0.35, 0.65, 1.0)

var texture: Texture2D
var hitbox := 7.0
var size_class := 0
var pattern := 0
var count := 5
var spread := 40.0
var keep_distance := 100.0
var moves := true


func show_enemy(p: Dictionary) -> void:
	for key: String in p:
		set(key, p[key])
	queue_redraw()


func _draw() -> void:
	var centre := Vector2(minf(size.x * 0.35, 110.0), (size.y - 14.0) / 2.0)
	var info: Dictionary = Kinds.SIZES[size_class]
	for px: int in [info.low, info.high]:
		draw_rect(Rect2(centre - Vector2.ONE * px * ZOOM / 2.0, Vector2.ONE * px * ZOOM), RANGE, false, 1.0)
	if texture:
		var tex_size := texture.get_size() * ZOOM
		draw_texture_rect(texture, Rect2(centre - tex_size / 2.0, tex_size), false)
	draw_arc(centre, hitbox * ZOOM, 0.0, TAU, 32, HITBOX, 1.0)
	var player := Vector2(size.x - 14.0, centre.y)
	draw_circle(player, 4.0, PLAYER)
	_draw_pattern(centre, centre.angle_to_point(player))
	var font := get_theme_default_font()
	var text := "%s %d-%d px · hitbox %d px · %s" % [info.name, info.low, info.high, hitbox * 2.0,
		("keeps %d px away" % keep_distance) if moves else "never moves"]
	draw_string(font, Vector2(4, size.y - 3), text, HORIZONTAL_ALIGNMENT_LEFT, size.x - 8, 11, Color(1, 1, 1, 0.7))


## Where the first pattern's bullets leave: dots on a circle around the enemy.
func _draw_pattern(centre: Vector2, aim: float) -> void:
	var reach := 26.0 * ZOOM
	var angles: Array[float] = []
	match pattern:
		BulletEmitter.Pattern.RING, BulletEmitter.Pattern.CANNON_VOLLEY:
			for i in count:
				angles.append(TAU * i / maxf(count, 1))
		BulletEmitter.Pattern.SPIRAL:
			for i in mini(count, 24):
				angles.append(deg_to_rad(23.0) * i)
		BulletEmitter.Pattern.FAN:
			var arc := deg_to_rad(spread) if count > 1 else 0.0
			for i in count:
				angles.append(aim - arc / 2.0 + (arc * i / (count - 1) if count > 1 else 0.0))
		BulletEmitter.Pattern.SALVO:
			for i in count:
				draw_circle(centre + Vector2.RIGHT.rotated(aim) * (reach * 0.6 + i * 9.0), 3.0, BULLET)
			return
	for i in angles.size():
		var r := reach * (0.55 + 0.45 * i / maxf(angles.size(), 1)) if pattern == BulletEmitter.Pattern.SPIRAL else reach
		draw_line(centre, centre + Vector2.RIGHT.rotated(angles[i]) * r, Color(BULLET, 0.25), 1.0)
		draw_circle(centre + Vector2.RIGHT.rotated(angles[i]) * r, 3.0, BULLET)
