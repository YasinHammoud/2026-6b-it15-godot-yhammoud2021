class_name Toolmaker
extends Boss
## The Toolmaker: a living workbench. Its hammer strikes near the player and sends out a ring
## with gaps (`BenchHammer`), its tongs throw gears that stick in the wall and fly back
## (`BenchTongs`), and from phase 2 it builds helpers on its two floor plates (`BuildYard`).
## The arms take turns until the last phase, where they work at once. Numbers: BossPhase "Workbench".

const WALK_FPS: float = 8.0
const IDLE_FPS: float = 3.0

var _hammer_left: float = 0.0
var _gear_left: float = 0.0
var _frame_time: float = 0.0

@onready var _sprite: Sprite2D = $Body
@onready var _hammer: BenchHammer = $Hammer
@onready var _tongs: BenchTongs = $Tongs
@onready var _yard: BuildYard = $Yard


func _ready() -> void:
	phase_changed.connect(_on_phase_changed)
	super()
	_hammer.emitter = emitter
	_hammer_left = 1.6
	_gear_left = 3.0


func _physics_process(delta: float) -> void:
	if not health.is_alive():
		return  # dead since earlier this frame: nothing new may start
	super(delta)
	emitter.active = false  # the arms fire through it themselves
	delta *= TimeWarp.enemy_scale()
	var player := get_tree().get_first_node_in_group(&"player") as Player
	var alive: bool = player != null and player.visible
	var phase := current_phase()
	if alive:
		_hammer_left -= delta
		_gear_left -= delta
		if _hammer_left <= 0.0 and _hammer.is_free() and (phase.arms_together or _tongs.is_free()):
			_hammer.strike(player, phase)
			_hammer_left = phase.hammer_interval
		if _gear_left <= 0.0 and _tongs.is_free() and (phase.arms_together or _hammer.is_free()):
			_tongs.throw(player, phase)
			_gear_left = phase.gear_interval
		_yard.tick(delta, phase)
	_hammer.tick(delta)
	_tongs.tick(delta)


func _process(delta: float) -> void:
	super(delta)
	_hammer.modulate = _body.modulate
	_tongs.modulate = _body.modulate
	var walking: bool = absf(velocity.x) > 6.0
	_frame_time += delta * TimeWarp.enemy_scale() * (WALK_FPS if walking else IDLE_FPS)
	_sprite.frame = int(_frame_time) % _sprite.hframes + (_sprite.hframes if walking else 0)


func _on_phase_changed(_index: int) -> void:
	_yard.hurry_next()


func _on_died() -> void:
	_yard.clear()
	get_tree().call_group(BenchGear.GROUP, &"fall_apart")
	super()


## Entrance: dark at first, its eyes light up, the arms unfold and the hammer strikes twice.
func play_intro(intro: BossIntro) -> void:
	intro.tween.tween_callback(_fold.bind(0.0))
	intro.tween.tween_callback(_shade.bind(Color(0.35, 0.35, 0.35)))
	intro.tween.tween_interval(0.2)
	intro.sound(&"gear_click")
	intro.tween.tween_callback(_shade.bind(Color.WHITE))
	intro.tween.tween_interval(0.2)
	intro.sound(&"reload")
	intro.tween.tween_method(_fold, 0.0, 1.0, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for i in 2:
		intro.tween.tween_method(_hammer.lift, 0.0, 1.0, 0.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		intro.tween.tween_method(_hammer.lift, 1.0, 0.0, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		intro.sound(&"bench_hammer")
		intro.shake(&"ram_stun")
		intro.puff(_hammer.position + _hammer.rest + Vector2(0, 14))
		intro.tween.tween_interval(0.15)


func _fold(share: float) -> void:
	_hammer.unfold(share)
	_tongs.unfold(share)


func _shade(color: Color) -> void:
	for part: CanvasItem in [_body, _hammer, _tongs]:
		part.self_modulate = color if part == _body else Color.WHITE
		part.modulate = Color.WHITE if part == _body else color
