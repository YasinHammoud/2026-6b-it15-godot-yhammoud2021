class_name BenchTongs
extends BenchArm
## The Toolmaker's tongs: hold up a gear, point it at the player and throw it (`BenchGear`).
## More gears fly off to the side the player is running to, so standing still never helps.

enum Step { REST, AIM, OPEN }

## How far the tool is held out while aiming.
const HOLD: float = 34.0
## The aim no longer follows the player this long before the throw.
const LOCK_TIME: float = 0.15
const OPEN_TIME: float = 0.35

@export var gear_scene: PackedScene

var step: Step = Step.REST
var _left: float = 0.0
var _angle: float = 0.0
var _player: Player
var _phase: BossPhase

@onready var _claw: Sprite2D = $Tool/Claw
@onready var _held: Sprite2D = $Tool/Held


func _ready() -> void:
	super()
	_tool.rotation = rest.angle()


func is_free() -> bool:
	return step == Step.REST


func throw(player: Player, phase: BossPhase) -> void:
	_player = player
	_phase = phase
	step = Step.AIM
	_left = phase.gear_warning
	_held.show()
	AudioManager.play(&"reload")


func tick(delta: float) -> void:
	_left -= delta
	match step:
		Step.REST:
			_go_back(delta)
			_tool.rotation = rotate_toward(_tool.rotation, rest.angle(), 6.0 * delta)
		Step.AIM:
			if _left > LOCK_TIME:
				_angle = global_position.angle_to_point(_player.global_position)
			var share: float = 1.0 - maxf(_left, 0.0) / _phase.gear_warning
			reach(_tool.position.lerp(Vector2.from_angle(_angle) * HOLD, minf(share * 2.0, 1.0)))
			_tool.rotation = lerp_angle(_tool.rotation, _angle, minf(share * 2.0, 1.0))
			_held.position.y = 1.0 if fmod(_left, 0.08) > 0.04 else 0.0  # rattles
			if _left <= 0.0:
				_let_go()
		Step.OPEN:
			if _left <= 0.0:
				step = Step.REST
				_claw.frame = 0


func _let_go() -> void:
	step = Step.OPEN
	_left = OPEN_TIME
	_claw.frame = 1
	_held.hide()
	var way := Vector2.from_angle(_angle)
	var side: float = -1.0 if way.cross(_player.velocity) < 0.0 else 1.0
	for i in _phase.gear_count:
		var gear: BenchGear = gear_scene.instantiate()
		owner.get_parent().add_child(gear)  # beside the boss, so it pauses with the room
		gear.launch(_held.global_position, way.rotated(side * deg_to_rad(_phase.gear_spread_degrees) * i), _phase)
	AudioManager.play(&"ram", -6.0)
	Fx.shake(self, &"volley")
