class_name BuildYard
extends Node2D
## The Toolmaker's two floor plates and what it builds on them: half-built machines first,
## then helpers that fight along. Helpers are no part of the room's count and give no score,
## cogs or pickups; they fall apart with the boss. The plates stay put while the bench walks.

@export var build_scene: PackedScene
## What it can build; the order is the rows of toolmaker_builds.png.
@export var helpers: Array[PackedScene] = []
## The first build of a phase starts this soon.
@export var first_delay: float = 1.2

var _left: float = 0.0
var _builds: Array[Node] = []
var _alive: Array[Node] = []

@onready var _plates: Array[Node] = get_children()


func _ready() -> void:
	var at: Vector2 = global_position
	top_level = true
	global_position = at


func tick(delta: float, phase: BossPhase) -> void:
	_show_lights()
	if phase.build_interval <= 0.0:
		return
	_left -= delta
	if _left > 0.0 or standing().size() + building().size() >= phase.helper_limit:
		return
	if building().size() >= phase.build_plates:
		return
	var free: Array[Node] = _plates.filter(func(plate: Node) -> bool: return not _is_used(plate))
	if free.is_empty():
		return
	_left = phase.build_interval
	_build_on(free.pick_random(), phase)


## A new phase starts building soon.
func hurry_next() -> void:
	_left = first_delay


## Finished helpers that are still alive.
func standing() -> Array[Node]:
	_alive = _alive.filter(_is_there)
	return _alive


## Machines that are still being built.
func building() -> Array[Node]:
	_builds = _builds.filter(_is_there)
	return _builds


func clear() -> void:
	for build in building():
		(build as HalfBuilt).fall_apart()
	for helper in standing():
		Fx.spawn(self, Fx.DEATH_PUFF, (helper as Node2D).global_position)
		helper.queue_free()


func _build_on(plate: Node2D, phase: BossPhase) -> void:
	var build: HalfBuilt = build_scene.instantiate()
	owner.get_parent().add_child(build)  # beside the boss, so it pauses with the room
	build.global_position = plate.global_position
	build.start(randi() % helpers.size(), phase.build_time, phase.build_hp)
	build.finished.connect(_on_finished)
	_builds.append(build)
	AudioManager.play(&"bench_build")


func _on_finished(build: HalfBuilt) -> void:
	var helper: Node2D = helpers[build.kind].instantiate()
	helper.position = build.position
	build.get_parent().add_child(helper)
	_alive.append(helper)
	Fx.spawn(self, Fx.DASH_DUST, build.global_position)
	AudioManager.play(&"bench_done")


func _is_used(plate: Node) -> bool:
	return building().any(func(build: Node) -> bool:
		return (build as Node2D).global_position.is_equal_approx((plate as Node2D).global_position))


func _show_lights() -> void:
	for plate in _plates:
		(plate as Sprite2D).frame = int(_is_used(plate))


## Untyped: it may have been freed since.
func _is_there(node: Variant) -> bool:
	return is_instance_valid(node) and not (node as Node).is_queued_for_deletion()
