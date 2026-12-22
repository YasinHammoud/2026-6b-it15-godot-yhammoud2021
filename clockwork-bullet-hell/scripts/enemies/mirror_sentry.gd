class_name MirrorSentry
extends TimedEnemy
## Mirror Sentry: Da Vinci's burning mirror, a glass cannon. In the wind-up a thin harmless
## line shows where its beam will start, half of `sweep_degrees` to one side of the player,
## and the arrow on it shows which way it will swing. Then the beam swings across the player
## for `beam_time` s and costs `attack.bullet_damage` ticks, once. Walls and pillars stop it
## and a dash goes through. It is light, not a bullet: watches can only slow it.

const WORLD_LAYER: int = 1
## Longer than the biggest room's diagonal.
const MAX_RANGE: float = 2000.0
## The beam starts this far from the centre (at the mirror).
const MUZZLE: float = 10.0
## The beam hurts this far to each side of its middle.
const HALF_WIDTH: float = 7.0
## How far along the line the arrow sits.
const ARROW_AT: float = 56.0

var _side: float = 1.0
var _start: float = 0.0
var _beam_left: float = 0.0
var _landed: bool = false

@onready var _line: Sprite2D = $Line
@onready var _arrow: Sprite2D = $Arrow
@onready var _beam: Sprite2D = $Beam
@onready var _hum: AudioStreamPlayer = $Hum  # its own player, so it ends with the beam


func is_shining() -> bool:
	return _beam_left > 0.0


func _move(player: Node2D) -> Vector2:
	return _steer(player) if phase == Phase.WAIT else Vector2.ZERO


func _on_wait() -> void:
	_line.hide()
	_arrow.hide()
	_beam.hide()


func _on_windup() -> void:
	_side = 1.0 if randf() < 0.5 else -1.0
	_line.show()
	_arrow.show()


func _on_attack() -> void:
	_line.hide()
	_arrow.hide()
	_beam.show()
	_hum.play()
	_beam_left = data.beam_time
	_landed = false


func _update(delta: float, player: Node2D) -> void:
	_body.self_modulate = Color.WHITE.lerp(Color(1.6, 1.5, 1.1), 1.0 if is_shining() else windup_progress())
	if phase == Phase.WINDUP:
		_warn()
	elif is_shining():
		_shine(delta, player)


func _warn() -> void:
	if not is_locked():
		_start = emitter.aim_angle() - _side * deg_to_rad(data.sweep_degrees) / 2.0
	_stretch(_line, _start)
	_line.modulate.a = 0.35 if is_locked() and int(_timer * 20.0) % 2 == 0 else 1.0
	_arrow.position = Vector2.RIGHT.rotated(_start) * ARROW_AT
	_arrow.rotation = _start + _side * PI / 2.0


func _shine(delta: float, player: Node2D) -> void:
	_beam_left -= delta
	_hum.pitch_scale = TimeWarp.enemy_scale()  # slowed light hums lower and longer
	if not is_shining():
		_beam.hide()
		_hum.stop()
		return
	var share: float = 1.0 - _beam_left / data.beam_time
	_stretch(_beam, _start + _side * deg_to_rad(data.sweep_degrees) * share)
	_hurt(get_tree().get_first_node_in_group(&"player") as Node2D)
	if player is CopyFighter and _touches(player):
		(player as CopyFighter).take_hit(data.attack.bullet_damage)


func _hurt(player: Node2D) -> void:
	if not _landed and player and _touches(player):
		_landed = player.call(&"take_hit", data.attack.bullet_damage, data)


func _touches(target: Node2D) -> bool:
	var at: Vector2 = (target.global_position - _beam.global_position).rotated(-_beam.rotation)
	return at.x > 0.0 and at.x < _beam.scale.x * _beam.texture.get_width() and absf(at.y) < HALF_WIDTH


## Lays a line or beam from the mirror to the first wall or pillar.
func _stretch(sprite: Sprite2D, angle: float) -> void:
	var forward: Vector2 = Vector2.RIGHT.rotated(angle)
	var query := PhysicsRayQueryParameters2D.create(global_position, global_position + forward * MAX_RANGE, WORLD_LAYER)
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	var length: float = MAX_RANGE if hit.is_empty() else global_position.distance_to(hit.position)
	# A Drafting Watch wall stops the beam too.
	for wall: Node in get_tree().get_nodes_in_group(&"drafting_walls"):
		var cut: Variant = wall.cut(global_position, global_position + forward * length)
		if cut != null:
			length = minf(length, global_position.distance_to(cut))
	sprite.position = forward * MUZZLE
	sprite.rotation = angle
	sprite.scale.x = maxf(length - MUZZLE, 1.0) / sprite.texture.get_width()
