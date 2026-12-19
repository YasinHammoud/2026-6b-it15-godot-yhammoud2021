class_name FallingNumerals
extends MechanismAttack
## Numerals break off the dial and fall near the player, one after another (FallingNumeral).

## They land on the dial, and not on the barrel.
const DIAL_RADIUS: float = 232.0
const BARREL_RADIUS: float = 62.0
const SCATTER: float = 26.0

@export var numeral_scene: PackedScene

var _left: int = 0
var _wait: float = 0.0


func start(new_phase: MechanismPhase, player: Player) -> void:
	super(new_phase, player)
	_left = phase.fall_count
	_wait = 0.0


func is_busy() -> bool:
	return _left > 0


func tick(delta: float, player: Player) -> void:
	if _left <= 0:
		return
	_wait -= delta
	if _wait > 0.0:
		return
	_wait += phase.fall_every
	_left -= 1
	var at: Vector2 = player.global_position + player.velocity.limit_length(player.stats.move_speed) * 0.35
	at += Vector2.from_angle(randf() * TAU) * randf() * SCATTER - global_position
	if at == Vector2.ZERO:
		at = Vector2.DOWN
	at = at.normalized() * clampf(at.length(), BARREL_RADIUS, DIAL_RADIUS)
	var numeral: FallingNumeral = numeral_scene.instantiate()
	add_child(numeral)
	numeral.fall(global_position + at, phase)


func stop() -> void:
	_left = 0
	for child in get_children():
		child.queue_free()
