class_name Gun
extends Node2D
## Points at a target and spawns bullets described by GunData.

## Emitted when the number of charged shots left changes (for the HUD).
signal charged_shots_changed(count: int)
## Emitted when a damage boost starts or ends (multiplier 1.0 = none).
signal boost_changed(multiplier: float)

## Emitted when the ammo count or reload state changes (for the HUD).
signal ammo_changed(ammo: int, magazine_size: int, reloading: bool)
## A reload is done; share (0..1) of the magazine was empty.
signal reloaded(share: float)
## The player pulled the trigger and a shot left the barrel (Remontoire).
signal fired

@export var data: GunData

var charged_shots: int = 0
var ammo: int = 0
## Wall bounces per shot (Crown Wheel fitting, set by FittingSlots).
var bounces: int = 0
## Every `split_every`th shot fires `split_count` bullets (Cannon Differential; 0 = off).
var split_every: int = 0
var split_count: int = 3
## Crown Wheel + Cannon Differential: split shots bounce more and grow (null = not worn).
var split_pair: FittingPair
const SPLIT_ANGLE: float = 0.21  # ~12 degrees between split bullets
## Shots curve toward enemies ahead, degrees per second (Feather Vane; 0 = off).
var homing: float = 0.0
## Every `heavy_every`th shot is a heavy bolt: pierces, `heavy_multiplier` damage (Tiller Latch; 0 = off).
var heavy_every: int = 0
var heavy_multiplier: float = 3.0
# What tuned Gear Train fittings add (FittingData, BulletTricks).
var bounce_homing: float = 0.0
var burst_count: int = 0
var turn_after: float = 0.0
var heavy_sweeps: float = 0.0
# Gear Train flight fittings (ShotTricks, ChainLink; 0 = off).
var kill_hops: int = 0
var shrapnel: FittingData
var orbit_laps: int = 0
var chain_damage: int = 0
var chain_window: float = 0.3
var chain_blocks: bool = false
var _chain_from: Bullet
var _chain_left: float = 0.0
## Every shot also fires one the other way (Double Entry).
var back_shots: bool = false
var back_note_share: float = 1.0
## Damage of the last shot in the magazine, which also pierces (Final Demand; 0 = off).
var last_multiplier: float = 0.0
## Damage of the first shot after a dash (Pommel Weight; 0 = off); tuned it also pierces.
var dash_multiplier: float = 0.0
var dash_pierces: bool = false
var _primed: bool = false
var _shots: int = 0
## Where the player aims (the encore flies there).
var _target: Vector2 = Vector2.ZERO
var _reload_left: float = 0.0
var _charge_multiplier: float = 2.0
var _cooldown: float = 0.0
var _boost: float = 1.0
var _boost_left: float = 0.0
## Rewind Spring: fire-rate multiplier until this magazine is empty (1 = off), tuned it pierces.
var _rewind: float = 1.0
var _rewind_pierce: bool = false
## Rewind Spring + Windlass Ratchet: longest pause between shots that keeps the streak (0 = off).
var longest_pause: float = 0.0
var _streak: bool = false
var _paused_for: float = 0.0

@onready var _muzzle: Marker2D = $Muzzle
@onready var _flash: MuzzleFlash = $Muzzle/MuzzleFlash


func _ready() -> void:
	equip(Unlocks.selected_gun(data))


## Takes another gun in hand, fully loaded.
func equip(gun: GunData) -> void:
	data = gun
	if data == null:
		return
	if data.sprite:
		$Sprite2D.texture = data.sprite
	_reload_left = 0.0
	_rewind = 1.0
	_streak = false
	ammo = data.magazine_size
	ammo_changed.emit(ammo, data.magazine_size, false)


## Rewind Spring: a full magazine that fires `rate` times as fast until it is empty.
func rewind(rate: float, pierce: bool) -> void:
	if data == null or data.magazine_size <= 0:
		return
	add_ammo()
	_rewind = maxf(rate, 1.0)
	_rewind_pierce = pierce
	_streak = longest_pause > 0.0
	_paused_for = 0.0


func _process(delta: float) -> void:
	PlayerNote.last_call = is_last_note()
	_cooldown = maxf(_cooldown - delta, 0.0)
	_chain_left -= delta
	_paused_for += delta
	if _paused_for > maxf(longest_pause, data.fire_interval * 1.5 if data else 0.0):
		_streak = false
	if _reload_left > 0.0:
		_reload_left -= delta
		if _reload_left <= 0.0:
			reloaded.emit(1.0 - float(ammo) / data.magazine_size)
			ammo = data.magazine_size
			ammo_changed.emit(ammo, data.magazine_size, false)
	if _boost_left > 0.0:
		_boost_left -= delta
		if _boost_left <= 0.0:
			_boost = 1.0
			boost_changed.emit(_boost)


func aim_at(target: Vector2) -> void:
	_target = target
	look_at(target)
	# Flip the sprite so the gun is never upside down when aiming left.
	scale.y = -1.0 if absf(wrapf(rotation, -PI, PI)) > PI / 2.0 else 1.0


## Bullets deal `multiplier` times damage for `seconds`.
func boost(multiplier: float, seconds: float) -> void:
	_boost = multiplier
	_boost_left = seconds
	boost_changed.emit(_boost)


func boost_time_left() -> float:
	return maxf(_boost_left, 0.0)


## `count` more shots pierce and deal `multiplier` times damage, never more than `most`
## at once: a second use or a Strike Hammer echo only fills them up again.
func charge_shots(count: int, multiplier: float, most: int) -> void:
	charged_shots = maxi(charged_shots, mini(charged_shots + count, most))
	_charge_multiplier = multiplier
	charged_shots_changed.emit(charged_shots)


func is_reloading() -> bool:
	return _reload_left > 0.0


## Share of the running reload that is done (0..1), or 0 when not reloading.
func reload_progress() -> float:
	if not is_reloading() or data.reload_time <= 0.0:
		return 0.0
	return 1.0 - _reload_left / data.reload_time


## count bullets more in the magazine (Grace Note), all of them without a number (Windlass).
func add_ammo(count: int = 1000) -> void:
	if data == null or data.magazine_size <= 0 or (is_reloading() and count < data.magazine_size):
		return
	_reload_left = 0.0
	ammo = mini(ammo + count, data.magazine_size)
	ammo_changed.emit(ammo, data.magazine_size, false)


## Starts a reload unless one is running or the magazine is full.
func reload() -> void:
	if data == null or data.magazine_size <= 0 or is_reloading() or ammo >= data.magazine_size:
		return
	# An unbroken Rewind Spring magazine is full again on the next frame.
	_reload_left = 0.001 if _streak and ammo <= 0 else data.reload_time
	_streak = false
	_rewind = 1.0  # a Rewind Spring magazine ends with it
	AudioManager.play(&"reload")
	ammo_changed.emit(ammo, data.magazine_size, true)
	if data.hang_distance > 0.0:
		_encore.call_deferred()  # deferred: the shot that emptied the magazine joins in


## True while the next shot is the Encore's last one, the one that sets the encore off.
func is_last_note() -> bool:
	return data != null and data.hang_distance > 0.0 and ammo == 1 and not is_reloading()


## Every note hanging in the air flies at the cursor. A controller has no cursor, only a
## direction: there they all fly that way, side by side.
func _encore() -> void:
	var notes := get_tree().get_nodes_in_group(PlayerNote.GROUP)
	for note: PlayerNote in notes:
		var to: Vector2 = note.global_position + global_position.direction_to(_target) * 100.0 if Pad.active else _target
		note.release(to, data.encore_speed)
	if not notes.is_empty():
		AudioManager.play(&"note_harp", -4.0)
		Fx.shake(self, &"volley")


func try_fire() -> void:
	if data == null or _cooldown > 0.0 or is_reloading():
		return
	var last: bool = last_multiplier > 0.0 and data.magazine_size > 0 and ammo == 1
	var rewound_rate: float = _rewind  # read first: the reload on the last shot ends it
	var rewound: bool = rewound_rate > 1.0
	if data.magazine_size > 0:
		if ammo <= 0:
			reload()
			return
		ammo -= 1
		ammo_changed.emit(ammo, data.magazine_size, false)
		if ammo <= 0:
			reload()  # auto-reload on the last shot
	_cooldown = data.fire_interval / rewound_rate
	_paused_for = 0.0
	fired.emit()
	var spread: float = deg_to_rad(randf_range(-data.spread_degrees, data.spread_degrees))
	var direction := Vector2.RIGHT.rotated(global_rotation + spread)
	var heavy: bool = heavy_every > 0 and (_shots + 1) % heavy_every == 0
	var splits: bool = split_every > 0 and (_shots + 1) % split_every == 0
	var bolt: float = maxf(heavy_multiplier if heavy else 0.0, last_multiplier if last else 0.0)
	var shot := _spawn(direction, charged_shots > 0, bolt)
	shot.pierce = shot.pierce or (rewound and _rewind_pierce)
	if _primed:
		_strike(shot)
	_teach(shot, splits, heavy)
	_chain(shot)
	if back_shots:
		var back := _spawn(-direction, false, 0.0, global_position)
		if back is PlayerNote:
			back.damage = maxi(roundi(back.damage * back_note_share), 1)
		_teach(back, false, false)
	if charged_shots > 0:
		shot.winds_watch = false  # the Gearheart never winds its own spring
		charged_shots -= 1
		charged_shots_changed.emit(charged_shots)
	_shots += 1
	if splits:
		# Cannon Differential: plain extra bullets either side (a charge is never copied).
		for i in range(1, split_count):
			var side: float = SPLIT_ANGLE * ceili(i / 2.0) * (1 if i % 2 == 1 else -1)
			_teach(_spawn(direction.rotated(side), false), true, false)
	_flash.flash()
	AudioManager.play(&"shoot", -4.0)
	if is_last_note():
		AudioManager.play(&"note_tambourine", -6.0)


## The player dashed: with a Pommel Weight the gun shines until the next shot.
func prime() -> void:
	_primed = dash_multiplier > 0.0
	$Sprite2D.self_modulate = Color(1.6, 1.5, 1.1) if _primed else Color.WHITE


func _strike(shot: Bullet) -> void:
	var pierces: bool = shot.pierce or dash_pierces
	shot.charge(maxf(dash_multiplier, 1.0))
	shot.pierce = pierces
	_primed = false
	$Sprite2D.self_modulate = Color.WHITE


## `count` plain shots all round from the gun's grip: no ammo used, and their hits don't
## wind the watch (Thirteenth Bell, so the ability can't pay for itself). With
## `return_after` they pierce and fly back to the player after that many seconds.
func fire_ring(count: int, return_after: float = 0.0) -> void:
	for i in count:
		var bullet := _spawn(Vector2.from_angle(TAU * i / count), false, 0.0, global_position)
		bullet.winds_watch = false
		if return_after > 0.0:
			bullet.pierce = true
			bullet.bounces = 0
			bullet.tricks = BulletTricks.new()
			bullet.tricks.return_after = return_after
			bullet.tricks.home = self
		if bullet is PlayerNote:
			(bullet as PlayerNote).hang_distance = 0.0  # the ring flies on


## Gives a shot what the tuned fittings add to it.
func _teach(bullet: Bullet, splits: bool, heavy: bool) -> void:
	var tricks := ShotTricks.new()
	tricks.bounce_homing = deg_to_rad(bounce_homing)
	tricks.turn_after = turn_after
	tricks.burst_count = burst_count if splits else 0
	tricks.sweeps = heavy_sweeps if heavy else 0.0
	tricks.kill_hops = kill_hops
	tricks.take_shrapnel(shrapnel)
	tricks.orbit_laps = orbit_laps
	tricks.pivot = get_parent() as Node2D
	if splits and split_pair:
		bullet.bounces = maxi(bounces, split_pair.split_bounces)
		tricks.grow_with(split_pair, bullet)
	if not tricks.is_idle():
		bullet.tricks = tricks


## Chain Drive: two shots in a row, `chain_window` seconds apart at most, are joined;
## slow guns get 1.5 times their fire interval, so every gun can chain.
func _chain(shot: Bullet) -> void:
	if chain_damage <= 0:
		_chain_from = null
		return
	if is_instance_valid(_chain_from) and _chain_left > 0.0:
		ChainLink.join(_chain_from, shot, chain_damage, chain_blocks)
		_chain_from = null
		return
	_chain_from = shot
	_chain_left = maxf(chain_window, data.fire_interval * 1.5)


## `bolt` > 0 makes it a heavy bolt: pierces, that many times the damage, big sprite.
func _spawn(direction: Vector2, charged: bool, bolt: float = 0.0, from: Vector2 = _muzzle.global_position) -> Bullet:
	var bullet: Bullet = data.bullet_scene.instantiate()
	bullet.setup(from, direction * data.bullet_speed, roundi(data.damage * _boost))
	bullet.bounces = bounces
	bullet.pierce = data.pierce
	bullet.homing = deg_to_rad(homing)
	if bullet is PlayerNote:
		(bullet as PlayerNote).hang_distance = data.hang_distance * randf_range(0.7, 1.3)
	if charged:
		bullet.charge(_charge_multiplier)
	if bolt > 0.0:
		bullet.charge(bolt)  # Tiller Latch, Final Demand
		bullet.scale *= 1.4
	get_tree().current_scene.add_child(bullet)
	return bullet
