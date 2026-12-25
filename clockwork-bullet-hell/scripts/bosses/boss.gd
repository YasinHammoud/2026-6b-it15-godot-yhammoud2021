class_name Boss
extends CharacterBody2D
## Multi-phase boss. Phases come from BossData; each phase swaps the attack,
## the sway speed and the spin. Emits `died` like normal enemies so rooms count it.

signal died(boss: Node)
signal phase_changed(index: int)

@export var data: BossData
## How close the camera goes in its entrance (whole numbers keep the pixels even).
@export var intro_zoom: float = 2.0

var phase_index: int = -1
var _time: float = 0.0
var _flash: float = 0.0
var _pause_left: float = 0.0
## Brakes builds that would skip the fight.
var governor := BossGovernor.new()

@onready var health: Health = $Health
@onready var emitter: BulletEmitter = find_child("BulletEmitter") as BulletEmitter  # may sit under Turret
@onready var _body: Node2D = $Body
## What the phase's spin_speed turns: a "Turret" child if there is one, else the body.
@onready var _spinner: Node2D = $Turret if has_node("Turret") else $Body


func _ready() -> void:
	governor.limit = data.damage_limit
	add_child(governor)
	health.max_hp = data.max_hp
	health.reset()
	health.died.connect(_on_died)
	health.changed.connect(_on_health_changed)
	_enter_phase(0, 1.5)


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	emitter.active = player != null and player.visible
	var time_scale: float = TimeWarp.enemy_scale()
	_time += delta * time_scale
	velocity = Vector2(cos(_time * 0.7) * current_phase().move_speed * time_scale, 0.0)
	move_and_slide()


func _process(delta: float) -> void:
	_spinner.rotation += delta * current_phase().spin_speed * TimeWarp.enemy_scale()
	_flash = maxf(_flash - delta, 0.0)
	if _pause_left > 0.0:
		_pause_left -= delta
		health.invincible = _pause_left > 0.0
	# A hit shows solid white; the phase-change pause blinks.
	var white: bool = fmod(_flash, 0.1) > 0.05 if _pause_left > 0.0 else _flash > 0.0
	_body.modulate = Fx.hit_flash_color() if white else Color.WHITE


func current_phase() -> BossPhase:
	return data.phases[phase_index]


## Called by player bullets. Returns false if the hit was ignored.
func take_hit(amount: int) -> bool:
	if not health.is_invulnerable():
		amount = governor.brake(amount)
	var landed: bool = health.take_damage(amount)
	if landed:
		AudioManager.play(&"hit_enemy", -3.0)
		Fx.shake(self, &"boss_hit")
	if landed and _pause_left <= 0.0:
		_flash = 0.08
	return landed


func _on_health_changed(hp: int, max_hp: int) -> void:
	var fraction: float = float(hp) / max_hp
	var next: int = phase_index
	while next + 1 < data.phases.size() and fraction <= data.phases[next + 1].start_fraction:
		next += 1
	if next != phase_index and hp > 0:
		_enter_phase(next, data.phase_change_pause)


func _enter_phase(index: int, pause: float) -> void:
	phase_index = index
	emitter.set_attack(current_phase().attack, pause)
	if index > 0:
		_flash = pause
		_pause_left = pause
		health.invincible = true
		AudioManager.play(&"boss_phase")
		Fx.shake(self, &"boss_phase")
		if index == data.phases.size() - 1:
			AudioManager.heat(true)
	phase_changed.emit(index)


func _on_died() -> void:
	AudioManager.play(&"enemy_death")
	AudioManager.play(&"boss_phase")
	Fx.spawn(self, Fx.DEATH_PUFF, global_position)
	Fx.shake(self, &"boss_death")
	if data.music != &"":
		AudioManager.play_music(AudioManager.base_track, 2.0)
	died.emit(self)
	queue_free()


## The entrance calls this when the name appears.
func start_music() -> void:
	if data.music != &"":
		AudioManager.play_music(data.music, 0.2)


## Its move in the entrance (BossIntro): steps added to `intro.tween`, ending in the normal
## pose. This one is the Mainspring's: it winds itself tighter, shakes and springs back.
func play_intro(intro: BossIntro) -> void:
	var rest: Vector2 = _body.position
	for i in 6:
		intro.sound(&"gear_click", -4.0 + i)
		intro.tween.tween_property(_body, ^"rotation", -0.35 * (i + 1), 0.07).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		intro.tween.parallel().tween_property(_body, ^"scale", Vector2.ONE * (1.0 - 0.03 * (i + 1)), 0.07)
		intro.tween.tween_interval(0.12 - i * 0.014)
	for i in 10:
		intro.tween.tween_property(_body, ^"position", rest + Vector2(1.5 if i % 2 == 0 else -1.5, 0), 0.03)
	intro.tween.tween_property(_body, ^"position", rest, 0.0)
	intro.sound(&"ram")
	intro.shake(&"ram_stun")
	intro.puff(Vector2(-30, 22))
	intro.puff(Vector2(30, 22))
	intro.tween.tween_property(_body, ^"rotation", TAU, 0.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	intro.tween.parallel().tween_property(_body, ^"scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	intro.tween.tween_property(_body, ^"rotation", 0.0, 0.0)


## What stands under its name in the entrance.
func intro_line() -> String:
	return tr(data.lore)
