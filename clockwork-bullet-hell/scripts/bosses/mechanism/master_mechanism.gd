class_name MasterMechanism
extends Boss
## The final boss: the tower clock's pin barrel, playing back a copy of the master's mind.
## Phases 1 and 2 run the phase's `attacks` one after another, with the clock hands next to
## them from phase 2, when a rail closes the dial. In phase 3 the barrel falls silent and
## stays as cover, and the clone it recorded (CloneDuelist) steps out (DuelEntrance): hits on
## the clone count on the same health bar.
## A hit never takes it past the start of the next phase, so no phase is skipped.

## The voice of the copy, one line per phase (the Hud shows it).
signal spoke(line: String)

const FIRST_LINE_DELAY: float = 2.2
const SPEAK_TIME: float = 2.2
const TURN_FRAMES: int = 4
## How dark it is round the dial in each phase.
const SHADE: Array[float] = [0.0, 0.55, 1.0]
const LOW_MUSIC: StringName = &"duel_low"

## Phase it starts in (0 = the first). Only the test arena's duel starts later.
@export var start_phase: int = 0

var _attack: MechanismAttack
var _next_attack: int = 0
var _wait: float = 0.0
var _turn: float = 0.0
var _speak_left: float = 0.0
var _line_wait: float = 0.0
var _duel: bool = false
var _music_on: bool = false
var _nearly_beaten: bool = false

@onready var _barrel: Sprite2D = $Body
@onready var _mask: Sprite2D = $Body/Mask
@onready var _dial: Node2D = $Dial
@onready var _hands: ClockHands = $Dial/Hands
@onready var _rail: DialRail = $Dial/Rail
@onready var _entrance: DuelEntrance = $Entrance
@onready var _end: DuelEnd = $DuelEnd
## Darkness over the room (not over the fighters and bullets), and the warm light afterwards.
@onready var _shade: Sprite2D = $Shade
@onready var _dawn: Sprite2D = $Dawn
@onready var _ghost: PathGhost = $Ghost
@onready var _rest: MechanismRest = $Rest
## Blocks walking only (the water layer) until the duel, then bullets too.
@onready var _solid: StaticBody2D = $Solid
@onready var _clone: CloneDuelist = $Clone
## In the order of MechanismPhase.Attack.
@onready var _attacks: Array[MechanismAttack] = [$Dial/Strike, $PinRows, $Falling, $Ghost]


func _ready() -> void:
	phase_changed.connect(_on_phase_changed)
	super._ready()
	health.changed.connect(_on_hurt)
	_clone.on_hit = hurt_by_clone
	_entrance.clone_out.connect(_on_clone_out)
	_end.gear_taken.connect(_on_gear_taken)
	if start_phase > 0:
		health.set_hp(_phase_hp(start_phase))


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null or not player.visible or health.hp <= 0:
		return
	delta *= TimeWarp.enemy_scale()
	_speak(delta)
	if _duel:
		return
	if not _music_on:  # the player just came in
		_music_on = true
		AudioManager.play_music((current_phase() as MechanismPhase).music)
	_turn += delta * (9.0 if _attack == _attacks[MechanismPhase.Attack.PIN_ROWS] else 4.0)
	_barrel.frame = int(_turn) % TURN_FRAMES
	var phase := current_phase() as MechanismPhase
	if _ghost.recording:
		_ghost.record(delta, player, phase.ghost_time)
	_wait -= delta
	if _wait > 0.0:
		return
	if phase.hands:
		_hands.tick(delta, player)
	if _attack == null:
		_start_next(phase, player)
	_attack.tick(delta, player)
	if not _attack.is_busy():
		_attack = null if _attack == _rest else _start_rest(phase)


func take_hit(amount: int) -> bool:
	return false if _duel else _hurt(amount)


## The clone was hit.
func hurt_by_clone(amount: int) -> bool:
	return _hurt(amount)


func _hurt(amount: int) -> bool:
	var left: int = amount
	if phase_index + 1 < data.phases.size():
		left = mini(amount, health.hp - _phase_hp(phase_index + 1))
	return super.take_hit(left)


func _phase_hp(index: int) -> int:
	return roundi(data.max_hp * data.phases[index].start_fraction)


func _start_next(phase: MechanismPhase, player: Player) -> void:
	_attack = _attacks[phase.attacks[_next_attack % phase.attacks.size()]]
	_next_attack += 1
	if _attack == _ghost and not _ghost.recording:
		_start_next(phase, player)  # the ghost walks only once
		return
	_attack.start(phase, player)


## The hands go on during the rest, so it can't be done with `_wait`.
func _start_rest(phase: MechanismPhase) -> MechanismRest:
	_rest.seconds = phase.attack_pause
	return _rest


func _on_phase_changed(index: int) -> void:
	var phase := current_phase() as MechanismPhase
	for attack in _attacks:
		attack.stop()
	_attack = null
	_next_attack = 0
	_wait = FIRST_LINE_DELAY + SPEAK_TIME * 0.5 if index == 0 else data.phase_change_pause
	_line_wait = FIRST_LINE_DELAY if index == 0 else 0.01
	_mask.frame = 0 if index == 0 else 2
	create_tween().tween_property(_shade, ^"modulate:a", SHADE[index], 1.5)
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if index > 0:
		_clear_bullets()
		_rail.raise()
	if player and phase.player_heal > 0:
		player.health.heal(phase.player_heal)
		Fx.spawn(self, Fx.PICKUP_FLASH, player.global_position)
	if phase.hands:
		_ghost.recording = true
		_hands.start(phase, player)
	if index == data.phases.size() - 1:
		_start_duel()


## The line comes a moment after the phase starts; the mask's mouth moves with it.
func _speak(delta: float) -> void:
	if _line_wait > 0.0:
		_line_wait -= delta
		if _line_wait <= 0.0:
			_say_line()
	if _speak_left <= 0.0 or _duel:
		return
	_speak_left -= delta
	var resting: int = 0 if phase_index == 0 else 2
	_mask.frame = 1 if _speak_left > 0.0 and fmod(_speak_left, 0.3) > 0.15 else resting


func _say_line() -> void:
	_speak_left = SPEAK_TIME
	spoke.emit((current_phase() as MechanismPhase).line)
	AudioManager.play(&"mechanism_voice", -2.0)


func _start_duel() -> void:
	_duel = true
	_line_wait = 0.0  # the clone's arrival is the moment for the line
	_hands.stop()
	_barrel.modulate = Color.WHITE
	_body = _clone.sprite  # hits flash the clone now
	AudioManager.stop_music(1.2)
	# The last hit came out of a physics callback, so the bodies change after it.
	set_deferred(&"collision_layer", 0)
	_solid.set_deferred(&"collision_layer", 1)
	remove_from_group(&"enemies")
	_play_entrance.call_deferred()


func _play_entrance() -> void:
	_entrance.play(_barrel, _mask, $Body/Eyes, _clone, get_tree().get_first_node_in_group(&"player") as Player)


func _on_clone_out() -> void:
	_say_line()
	AudioManager.play_music((current_phase() as MechanismPhase).music)


func _on_hurt(hp: int, _max_hp: int) -> void:
	if _duel and hp > 0 and hp <= _phase_hp(phase_index) / 2:
		_clone.borrow_watch()
	if _duel and hp > 0 and hp <= _phase_hp(phase_index) / 4 and not _nearly_beaten:
		_nearly_beaten = true  # only the heartbeat and the music box are left
		AudioManager.play_music(LOW_MUSIC, 0.9, true)


func _clear_bullets() -> void:
	for bullet in get_tree().get_nodes_in_group(&"enemy_bullets"):
		bullet.queue_free()


## Left in the middle of the fight (restart, menu): the normal music comes back.
func _exit_tree() -> void:
	if health.hp > 0:
		AudioManager.play_music()


## The copy is beaten, but it only counts once the player took the gear (DuelEnd). Called
## out of a physics callback, so the scene starts after it.
func _on_died() -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player and player.health.is_alive():
		_end.play.call_deferred(_clone, player, _rail, _bring_dawn)


func _bring_dawn() -> void:
	var tween := create_tween().set_parallel()
	tween.tween_property(_shade, ^"modulate:a", 0.0, 2.5)
	tween.tween_property(_dawn, ^"modulate:a", 1.0, 3.5)


## The dial, the silent barrel, the kneeling copy and the light stay in the room.
func _on_gear_taken() -> void:
	var room: Node = get_parent().get_parent()
	for part: Node2D in [_dial, _shade, _dawn, _solid, _barrel, _clone]:
		part.owner = null
		part.reparent(room)
	room.move_child(_clone, -1)
	died.emit(self)
	queue_free()


## Entrance: the dial lights up from I to XII, and where the thirteenth should be it speaks.
func play_intro(intro: BossIntro) -> void:
	var numerals: Array[Node] = $Dial/Strike/Numerals.get_children()
	numerals.append(numerals.pop_front())  # XII is placed first
	for numeral: Sprite2D in numerals:
		intro.tween.parallel().tween_property(numeral, ^"modulate", Color(0.3, 0.3, 0.35), 0.2)
	for i in numerals.size():
		intro.sound(&"great_tick" if i % 3 == 2 else &"gear_click", -6.0)
		intro.tween.tween_property(numerals[i], ^"modulate", Color(1.9, 1.7, 1.3), 0.04)
		intro.tween.tween_property(_barrel, ^"frame", i % TURN_FRAMES, 0.0)
		intro.tween.tween_interval(0.07)
	for numeral: Sprite2D in numerals:
		intro.tween.parallel().tween_property(numeral, ^"modulate", Color.WHITE, 0.25)
	intro.sound(&"mechanism_voice")
	for i in 6:
		intro.tween.tween_property(_mask, ^"frame", 1 - i % 2, 0.0)
		intro.tween.tween_interval(0.06)
	intro.tween.tween_callback(func() -> void:
		_line_wait = 0.0  # said already
		_wait = 1.0)


func intro_line() -> String:
	return tr("\"%s\"") % tr((current_phase() as MechanismPhase).line)
