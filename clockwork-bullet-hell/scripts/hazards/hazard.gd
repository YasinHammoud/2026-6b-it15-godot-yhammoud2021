@tool
class_name Hazard
extends Node2D
## Base for room hazards (placed under a room's `Hazards` node, not `Obstacles`, so the nav
## bake ignores them). Moves on the `TowerClock` beat: warns for exactly 1 beat (WARN), then
## hurts for `active_beats` (ACTIVE) every `every_n_beats`, shifted by `beat_offset`.
## Hurts the player through `take_hit` (dash i-frames work, counts as a hit for challenges)
## and enemies through their `take_hit` (no `GameState.report_damage`, so it never winds the
## watch). Needs a child `HitArea` (Area2D, mask player + enemies) and an `Art` sprite.

enum State { IDLE, WARN, ACTIVE }

## Its name and picture on the death screen.
@export var data: HazardData
@export_range(2, 16) var every_n_beats: int = 2
@export_range(0, 15) var beat_offset: int = 0
## How long (in beats) it hurts once it fires.
@export_range(0.05, 1.0) var active_beats: float = 0.35
@export var player_damage: int = 1
@export var enemy_damage: int = 3
## Radius around `danger_center()` that enemies avoid and the editor outlines.
@export var danger_radius: float = 20.0:
	set(value):
		danger_radius = value
		queue_redraw()

var state: State = State.IDLE
var _hit: Array[Node] = []

@onready var _hit_area: Area2D = find_child("HitArea", true, false)
@onready var _art: CanvasItem = find_child("Art", true, false)


func _ready() -> void:
	if Engine.is_editor_hint():
		set_physics_process(false)
		return
	add_to_group(&"hazards")
	_show_state(state)


func _physics_process(_delta: float) -> void:
	var beats: float = TowerClock.beats()
	var phase: float = fposmod(beats - beat_offset, every_n_beats)
	var next: State = State.IDLE
	if phase < active_beats and roundi(beats - phase) >= 0:
		next = State.ACTIVE
	elif phase >= every_n_beats - 1.0 and roundi(beats - phase) + every_n_beats >= 0:
		next = State.WARN
	if next != state:
		state = next
		_hit.clear()
		_show_state(state)
	_update_motion(beats)
	if state == State.ACTIVE:
		_hurt_overlaps()


## True when `point` is inside the danger area while it warns or hurts, i.e. it will hurt
## within the next beat. `margin` grows the area (e.g. an enemy's radius).
func is_dangerous_soon(point: Vector2, margin: float = 0.0) -> bool:
	if state == State.IDLE:
		return false
	return point.distance_to(danger_center()) < danger_radius + margin


## Centre of the area it hurts (world space).
func danger_center() -> Vector2:
	return to_global(danger_offset())


## Centre of the area it hurts, in the hazard's own space. Override when it is not the origin.
func danger_offset() -> Vector2:
	return Vector2.ZERO


## Moves the hazard's parts for `beats` (TowerClock beats). Override for moving hazards.
func _update_motion(_beats: float) -> void:
	pass


## Shows IDLE / WARN / ACTIVE. Override to also show effect sprites, call super first.
func _show_state(s: State) -> void:
	if s == State.WARN:
		_art.modulate = Color(1.0, 0.7, 0.6) if Fx.reduce_flashes else Color(1.0, 0.35, 0.3)
	else:
		_art.modulate = Color.WHITE


func _hurt_overlaps() -> void:
	for body in _hit_area.get_overlapping_bodies():
		if body in _hit or not body.has_method(&"take_hit"):
			continue
		var landed: bool = (body as Player).take_hit(player_damage, data) if body is Player else body.take_hit(enemy_damage)
		if landed:  # a dashing player is missed and can still be hit later
			_hit.append(body)


func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	# Editor-only gizmo of the danger area (not art).
	draw_arc(danger_offset(), danger_radius, 0.0, TAU, 32, Color(1, 0.2, 0.2, 0.8), 1.0)
