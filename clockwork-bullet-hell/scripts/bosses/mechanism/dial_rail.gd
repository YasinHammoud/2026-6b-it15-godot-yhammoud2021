class_name DialRail
extends StaticBody2D
## The brass rail that rises round the dial when the hands start to move: from then on
## nobody leaves the dial until the Master Mechanism is beaten. Bullets fly over it (water
## layer). Whoever stands outside while it rises is pulled in.

const FRAMES: int = 3
const FRAME_TIME: float = 0.14
## The player's centre stays within this radius.
const INSIDE: float = 238.0
const PULL_SPEED: float = 420.0
const WATER_LAYER: int = 32

var is_up: bool = false

@onready var _back: Sprite2D = $Back
@onready var _front: Sprite2D = $Front


func raise() -> void:
	if is_up:
		return
	is_up = true
	set_deferred(&"collision_layer", WATER_LAYER)
	AudioManager.play(&"mechanism_crash", -6.0)
	_move(range(FRAMES))


func lower() -> void:
	if not is_up:
		return
	is_up = false
	set_deferred(&"collision_layer", 0)
	var frames := range(FRAMES)
	frames.reverse()
	_move(frames)


func _physics_process(delta: float) -> void:
	if not is_up:
		return
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null:
		return
	var out: Vector2 = player.global_position - global_position
	if out.length() > INSIDE:
		player.global_position = global_position + out.normalized() * move_toward(out.length(), INSIDE, PULL_SPEED * delta)


func _move(frames: Array) -> void:
	_back.show()
	_front.show()
	var tween := create_tween()
	for i: int in frames:
		tween.tween_callback(_show_frame.bind(i))
		tween.tween_interval(FRAME_TIME)
	if not is_up:
		tween.tween_callback(_back.hide)
		tween.tween_callback(_front.hide)


## The far half of the rail is behind the player, the near half in front.
func _show_frame(i: int) -> void:
	_back.frame = i
	_front.frame = FRAMES + i
