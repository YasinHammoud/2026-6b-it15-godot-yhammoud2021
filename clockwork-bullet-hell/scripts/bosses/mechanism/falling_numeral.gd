class_name FallingNumeral
extends MechanismAttack
## One numeral on its way down: the red mark shows where, then it crashes (a tick to
## whoever stands there) and sends out a small ring.

const HIT_RADIUS: float = 22.0
const DROP_HEIGHT: float = 230.0
## It becomes visible and drops in the last part of the warning.
const DROP_TIME: float = 0.35
const LIE_TIME: float = 0.7

var _left: float = 0.0
var _landed: bool = false

@onready var _mark: Sprite2D = $Mark
@onready var _numeral: Sprite2D = $Numeral


func fall(at: Vector2, new_phase: MechanismPhase) -> void:
	phase = new_phase
	global_position = at
	_left = phase.fall_warning
	_numeral.frame = randi() % _numeral.hframes
	_numeral.hide()


func _physics_process(delta: float) -> void:
	if phase == null:
		return
	_left -= delta * TimeWarp.enemy_scale()
	if _landed:
		modulate.a = clampf(_left / LIE_TIME, 0.0, 1.0)
		if _left <= 0.0:
			queue_free()
		return
	_mark.scale = Vector2.ONE * (0.75 + 0.35 * clampf(_left / phase.fall_warning, 0.0, 1.0))
	_numeral.visible = _left < DROP_TIME
	_numeral.position.y = -DROP_HEIGHT * clampf(_left / DROP_TIME, 0.0, 1.0)
	if _left <= 0.0:
		_crash()


func _crash() -> void:
	_landed = true
	_left = LIE_TIME
	_mark.hide()
	AudioManager.play(&"mechanism_crash", -4.0)
	Fx.shake(self, &"volley")
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player and player.visible and player.global_position.distance_to(global_position) < HIT_RADIUS:
		player.take_hit(1)
	var turn: float = randf() * TAU
	for i in phase.fall_shots:
		shoot(global_position, Vector2.from_angle(turn + TAU * i / phase.fall_shots) * phase.fall_speed)
