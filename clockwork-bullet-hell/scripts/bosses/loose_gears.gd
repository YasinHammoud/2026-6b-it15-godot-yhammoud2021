class_name LooseGears
extends Boss
## The Loose Gears: three gears (`LooseGear`) that bounce round the room on one health bar.
## When two touch, their teeth lock and grind with sparks for a moment, then they burst
## apart and a ring of bullets flies from where they met. Every `mesh_interval` s two of them
## look for each other. From phase 2 one revs up and charges at the player, in phase 3 two do.
## The boss itself stays where it was placed. Numbers: BossPhase "Loose gears".

const SEEK_SPEED: float = 1.5
## Gears looking for each other give up after this long.
const SEEK_TIME: float = 4.0
## Gears that just burst apart only bounce off each other for a moment.
const CALM_TIME: float = 0.7
## A charging gear no longer follows the player this long before it goes.
const LOCK_TIME: float = 0.15
const SECOND_CHARGE: float = 0.4

var _pair: Array[LooseGear] = []
var _mesh_left: float = 2.0
var _calm_left: float = 0.0
var _charge_left: float = 0.0
var _charges: int = 0

@onready var _gears: Array[LooseGear] = [$Body/Big, $Body/Mid, $Body/Small]
@onready var _sparks: AnimatedSprite2D = $Sparks


func _ready() -> void:
	phase_changed.connect(_on_phase_changed)
	super()
	for gear in _gears:
		gear.way = Vector2.from_angle(randf_range(0.2, 0.8) * PI)  # into the room


func _physics_process(delta: float) -> void:
	if not health.is_alive():
		return
	delta *= TimeWarp.enemy_scale()
	var player := get_tree().get_first_node_in_group(&"player") as Player
	var alive: bool = player != null and player.visible
	var phase := current_phase()
	_calm_left -= delta
	if alive:
		_plan(delta, phase)
	for gear in _gears:
		_move(gear, delta, phase, player)
		if alive and gear.touches_player(player):
			player.take_hit(phase.contact_damage)
	_check_touching(phase)


## A hit lights up only the gear that took it; a new phase blinks all three.
func take_hit(amount: int) -> bool:
	var landed: bool = super(amount)
	if landed and _pause_left <= 0.0:
		_flash = 0.0
	return landed


## Who looks for whom, and who charges next.
func _plan(delta: float, phase: BossPhase) -> void:
	_mesh_left -= delta
	if _mesh_left <= 0.0 and _pair.is_empty():
		var free := _rolling()
		if free.size() >= 2:
			free.shuffle()
			_pair = [free[0], free[1]]
			for gear in _pair:
				gear.set_step(LooseGear.Step.SEEK, SEEK_TIME)
	if phase.charge_interval <= 0.0:
		return
	_charge_left -= delta
	if _charge_left > 0.0:
		return
	var able := _rolling()
	if able.is_empty():
		return
	(able.pick_random() as LooseGear).set_step(LooseGear.Step.REV, phase.charge_warning)
	AudioManager.play(&"bow_creak")
	_charges += 1
	if _charges < phase.charge_count:
		_charge_left = SECOND_CHARGE
	else:
		_charges = 0
		_charge_left = phase.charge_interval


func _move(gear: LooseGear, delta: float, phase: BossPhase, player: Player) -> void:
	gear.left -= delta
	var speed: float = phase.move_speed * gear.pace
	match gear.step:
		LooseGear.Step.ROLL:
			gear.roll(speed * delta)
		LooseGear.Step.SEEK:
			var other: LooseGear = _pair[1] if gear == _pair[0] else _pair[0]
			gear.way = gear.global_position.direction_to(other.global_position)
			if gear.roll(speed * SEEK_SPEED * delta) or gear.left <= 0.0:
				_let_go(1.0)  # something is in between
		LooseGear.Step.LOCKED:
			gear.spin((8.0 if gear == _pair[0] else -8.0) * delta)
			gear.shake(1.0)
			if gear.left <= 0.0:
				_burst(phase)
		LooseGear.Step.REV:
			if player and gear.left > LOCK_TIME:
				gear.way = gear.global_position.direction_to(player.global_position)
			gear.spin(signf(gear.way.x + 0.01) * 22.0 * delta)
			gear.shake(1.0)
			if gear.left <= 0.0:
				gear.set_step(LooseGear.Step.CHARGE)
				AudioManager.play(&"ram")
				Fx.spawn(self, Fx.DASH_DUST, gear.global_position - gear.way * gear.radius)
		LooseGear.Step.CHARGE:
			if gear.roll(phase.charge_speed * delta):
				gear.set_step(LooseGear.Step.ROLL)
				AudioManager.play(&"bench_wall")
				Fx.shake(self, &"volley")


## Two gears that touch lock; while two are locked (or just burst) the others bounce off.
func _check_touching(phase: BossPhase) -> void:
	for i in _gears.size():
		for k in range(i + 1, _gears.size()):
			var a: LooseGear = _gears[i]
			var b: LooseGear = _gears[k]
			if not a.touches(b):
				continue
			if _calm_left <= 0.0 and not _is_locked():
				_lock(a, b, phase)
			else:
				_bounce(a, b)


func _lock(a: LooseGear, b: LooseGear, phase: BossPhase) -> void:
	_let_go(0.0)
	_pair = [a, b]
	for gear in _pair:
		gear.set_step(LooseGear.Step.LOCKED, phase.mesh_time)
	_sparks.global_position = a.contact(b)
	_sparks.show()
	_sparks.play()
	AudioManager.play(&"shield_block")


func _burst(phase: BossPhase) -> void:
	var at: Vector2 = _pair[0].contact(_pair[1])
	var offset: float = randf() * TAU
	for ring in phase.mesh_rings:  # every further ring is slower and fills the gaps
		for i in phase.mesh_ring:
			emitter.fire(offset + TAU * (i + 0.5 * ring) / phase.mesh_ring, at, 1.0 - 0.3 * ring)
	for gear in _pair:
		gear.way = at.direction_to(gear.global_position).rotated(randf_range(-0.5, 0.5))
	_sparks.hide()
	_let_go(phase.mesh_interval)
	_calm_left = CALM_TIME
	AudioManager.play(&"bench_hammer", -3.0)
	Fx.shake(self, &"volley")


## The pair rolls on by itself; the next one looks for each other in `pause` s.
func _let_go(pause: float) -> void:
	for gear in _pair:
		gear.set_step(LooseGear.Step.ROLL)
	_pair = []
	_mesh_left = pause


func _bounce(a: LooseGear, b: LooseGear) -> void:
	var apart: Vector2 = a.global_position.direction_to(b.global_position)
	for gear: LooseGear in [a, b]:
		var out: Vector2 = -apart if gear == a else apart
		if gear.step in [LooseGear.Step.ROLL, LooseGear.Step.CHARGE] and gear.way.dot(out) < 0.0:
			gear.way = gear.way.bounce(out)
			gear.set_step(LooseGear.Step.ROLL)


func _rolling() -> Array[LooseGear]:
	return _gears.filter(func(gear: LooseGear) -> bool: return gear.step == LooseGear.Step.ROLL)


func _is_locked() -> bool:
	return not _pair.is_empty() and _pair[0].step == LooseGear.Step.LOCKED


func _on_phase_changed(index: int) -> void:
	_charge_left = 1.5 if index > 0 else 0.0


func _on_died() -> void:
	for gear in _gears:
		Fx.spawn(self, Fx.DEATH_PUFF, gear.global_position)
	super()


## Entrance: they turn as one clockwork again, faster and faster, jam, and burst apart.
func play_intro(intro: BossIntro) -> void:
	LooseGearsIntro.play(intro, _gears, _sparks)
