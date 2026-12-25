class_name Player
extends CharacterBody2D
## Top-down player: WASD move, mouse or right stick aim (PlayerAim), shoot, dash with i-frames, watch ability.

signal died
## Emitted after a pickup was collected (for the HUD).
signal picked_up(pickup: PickupData)
## Emitted when a hit lands (a shield block counts too). Used by watch challenges.
signal hit
## Emitted once for every enemy bullet the player dashes through (see Bullet; Grace Note).
signal dodged_bullet
signal dashed
## Only for a dash the player pressed, not for a leap (Grasshopper Lever) or a lunge.
signal own_dash(direction: Vector2)
## Cogs were picked up from the floor (Brass Hoard).
signal picked_cogs(amount: int)

@export var stats: PlayerStats
## Afterimage left behind while dashing, one every `ghost_every` seconds.
@export var ghost_scene: PackedScene
@export var ghost_every: float = 0.045
## False in the workshop: walk and dash only, no shooting or watch.
@export var armed: bool = true
## False behind the dial: only walking.
@export var can_dash: bool = true

## What carries the player along, px/s (the Water Wheel's river). A dash ignores it.
var drift: Vector2 = Vector2.ZERO
## Seconds left soaked by the river's splash: walking at `SOAKED` of the normal speed.
var soaked_left: float = 0.0
## The bullet that `dodged_bullet` is about.
var last_dodged: Bullet
## Where the player steers, 0 to 1 long, also while a wall or a dash decides where they go.
var steer: Vector2 = Vector2.ZERO
const SOAKED: float = 2.0 / 3.0
const SOAKED_TINT: Color = Color(0.78, 0.9, 0.95)
var _lunge_left: float = 0.0
var _lunge_velocity: Vector2
## Untouchable for this long (the lunge and a little after it).
var _lunge_safe_left: float = 0.0
var _walking: bool = false
var _dash_left: float = 0.0
var _dash_iframes_left: float = 0.0
var _dash_cooldown: float = 0.0
var _dash_dir: Vector2 = Vector2.ZERO
## Speed of the running dash; a leap (Grasshopper Lever) is a longer one.
var _dash_speed: float = 0.0
## > 0: a leap that pushes enemy bullets this close away where it lands.
var _land_clear: float = 0.0
## The running dash is a leap (Grasshopper Lever + Grace Note).
var _leaping: bool = false
const RETURNED: PackedScene = preload("res://scenes/bullets/player_bullet.tscn")
var _ghost_wait: float = 0.0
## Seconds left of the red "got hit" flash.
var _hurt_flash: float = 0.0

@onready var health: Health = $Health
@onready var gun: Gun = $Gun
@onready var watch_slot: WatchSlot = $WatchSlot
@onready var fittings: FittingSlots = $Fittings
@onready var aim: PlayerAim = $Aim
@onready var interactor: Interactor = $Interactor
@onready var _body: Node2D = $Body
@onready var _anim: AnimationPlayer = $Anim
@onready var _shield: Sprite2D = $Shield
@onready var _reload_bar: TextureProgressBar = $ReloadBar
@onready var _last_note: Sprite2D = $LastNote


func _ready() -> void:
	add_to_group("player")
	health.max_hp = stats.max_hp
	health.hit_invuln_time = stats.hit_invuln_time
	health.reset()
	health.died.connect(_on_died)
	# Health and GameState mirror each other: report changes up, follow changes down.
	health.changed.connect(func(hp: int, _max_hp: int) -> void: GameState.set_health(hp))
	GameState.health_changed.connect(health.set_hp)
	health.shield_changed.connect(func(shield: int) -> void: _shield.visible = shield > 0)


func _physics_process(delta: float) -> void:
	_dash_cooldown = maxf(_dash_cooldown - delta, 0.0)
	if soaked_left > 0.0:
		soaked_left -= delta
		if soaked_left <= 0.0:
			_body.self_modulate = Color.WHITE
	if _dash_iframes_left > 0.0:
		_dash_iframes_left -= delta
		if _dash_iframes_left <= 0.0:
			health.invincible = _lunge_safe_left > 0.0
	if _lunge_safe_left > 0.0:
		_lunge_safe_left -= delta
		health.invincible = _lunge_safe_left > 0.0 or _dash_iframes_left > 0.0
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	steer = input
	_walking = input != Vector2.ZERO and not is_dashing() and not is_lunging()
	if is_lunging():
		_lunge_left -= delta
		velocity = _lunge_velocity
	elif is_dashing():
		_dash_left -= delta
		velocity = _dash_dir * _dash_speed
		if _dash_left <= 0.0 and _land_clear > 0.0:
			_push_bullets(_land_clear)
			_land_clear = 0.0
	else:
		velocity = input * walk_speed() + drift
		if can_dash and Input.is_action_just_pressed("dash") and _dash_cooldown <= 0.0:
			_start_dash(input)
			own_dash.emit(_dash_dir)
	move_and_slide()


func _process(delta: float) -> void:
	gun.aim_at(aim.point())
	if armed:
		if Input.is_action_pressed("shoot") and not is_dashing() and not is_lunging():
			gun.try_fire()
		if Input.is_action_just_pressed("reload"):
			gun.reload()
		if Input.is_action_just_pressed("watch_ability"):
			watch_slot.use()
	_update_look()
	_leave_ghosts(delta)
	_last_note.visible = armed and gun.is_last_note()
	_reload_bar.visible = gun.is_reloading()
	_reload_bar.value = gun.reload_progress()


## The time lender keeps `count` ticks of your maximum (0 = they are back, but empty).
func lend_ticks(count: int) -> void:
	health.set_max(stats.max_hp - count)


## Soaked by a splash: slower on foot for `time` s, so the current takes over.
func soak(time: float) -> void:
	soaked_left = maxf(soaked_left, time)
	_body.self_modulate = SOAKED_TINT


## On their own feet: being carried doesn't count.
func is_walking() -> bool:
	return _walking


## px/s on foot, slower while soaked.
func walk_speed() -> float:
	return stats.move_speed * (SOAKED if soaked_left > 0.0 else 1.0)


func is_dashing() -> bool:
	return _dash_left > 0.0


## Pressing dash now would dash.
func is_dash_ready() -> bool:
	return can_dash and _dash_cooldown <= 0.0 and not is_dashing() and not is_lunging()


## Gauntlet Watch: carried at `lunge_velocity` for `time` s, untouchable for `safe_after` s
## more. Not a dash: no dash fittings, no Grace Note, the dash stays ready.
func lunge(lunge_velocity: Vector2, time: float, safe_after: float) -> void:
	_lunge_velocity = lunge_velocity
	_lunge_left = time
	_lunge_safe_left = time + safe_after
	health.invincible = true


func is_lunging() -> bool:
	return _lunge_left > 0.0


## True as long as the dash i-frames last (a bit longer than the dash itself).
func is_dodging() -> bool:
	return _dash_iframes_left > 0.0


## An enemy bullet met you mid-dash. Leaping with a Grasshopper Lever and a Grace Note sends
## it back.
func dodge(bullet: Bullet) -> void:
	last_dodged = bullet
	dodged_bullet.emit()
	var pair: FittingPair = fittings.pair(&"leap_return") if _leaping else null
	if pair:
		ReturnShot.fire(RETURNED, bullet.global_position, self, pair)
		bullet.queue_free()


## Stands still, unhurt and fully visible, while a scene plays (`on` false: you play again).
func hold(on: bool) -> void:
	if on:
		_hurt_flash = 0.0
		_body.modulate = Color.WHITE
		velocity = Vector2.ZERO
		_anim.play(&"idle")
	process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT


## Called by enemy bullets. Returns false if the hit was ignored. `by` is the data of what
## hit (enemy or hazard); without it, it was the boss of the room.
func take_hit(amount: int, by: Resource = null) -> bool:
	if health.is_alive() and not health.is_invulnerable():
		GameState.last_hit_by = by if by else _boss_here()
	var blocked: bool = not health.is_invulnerable() and health.is_alive() and watch_slot.spend_stored()
	if blocked:
		health.start_invulnerable()
	var landed: bool = blocked or health.take_damage(amount)
	if landed:
		_hurt_flash = 0.18
		AudioManager.play(&"player_hurt")
		Fx.shake(self, &"player_hit")
		hit.emit()
	return landed


func _boss_here() -> Resource:
	for enemy: Node in get_tree().get_nodes_in_group(&"enemies"):
		if enemy is Boss:
			return (enemy as Boss).data
	return null


## Called by pickups. Returns false if the pickup is no use right now (it stays).
func apply_pickup(pickup: PickupData) -> bool:
	match pickup.kind:
		PickupData.Kind.HEAL:
			if health.hp >= health.max_hp:
				return false
			health.heal(pickup.amount)
		PickupData.Kind.DAMAGE_BOOST:
			gun.boost(pickup.multiplier, pickup.duration)
		PickupData.Kind.SHIELD:
			health.add_shield(pickup.amount)
		PickupData.Kind.COGS:
			GameState.add_cogs(pickup.amount)
			picked_cogs.emit(pickup.amount)
			AudioManager.play(&"pickup", -8.0)
			return true  # no flash or message: cogs come in handfuls
	AudioManager.play(&"pickup")
	Fx.spawn(self, Fx.PICKUP_FLASH, global_position)
	picked_up.emit(pickup)
	return true


func _start_dash(input: Vector2) -> void:
	_dash_dir = input if input != Vector2.ZERO else global_position.direction_to(aim.point())
	_dash_left = stats.dash_time
	_dash_speed = stats.dash_speed
	_land_clear = 0.0
	_leaping = false
	_dash_iframes_left = stats.dash_time + stats.dash_iframes_extra
	_dash_cooldown = stats.dash_time + stats.dash_cooldown
	health.invincible = true
	_ghost_wait = 0.0
	Fx.spawn(self, Fx.DASH_DUST, global_position + Vector2(0, 11))
	AudioManager.play(&"dash", -3.0)
	gun.prime()
	dashed.emit()


## Grasshopper Lever: a long dash where you walk, untouchable; standing still you stay put.
## Either way your next dash is ready at once.
func leap(distance: float, clear: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input != Vector2.ZERO:
		_start_dash(input.normalized())
		_dash_speed = distance / stats.dash_time
		_land_clear = clear
		_leaping = true
	_dash_cooldown = 0.0


## Enemy bullets within `radius` turn round and fly away from you.
func _push_bullets(radius: float) -> void:
	Fx.spawn(self, Fx.DASH_DUST, global_position + Vector2(0, 11))
	for bullet: Node2D in get_tree().get_nodes_in_group(&"enemy_bullets"):
		if bullet is Bullet and bullet.global_position.distance_to(global_position) <= radius:
			var shot := bullet as Bullet
			shot.velocity = global_position.direction_to(shot.global_position) * shot.velocity.length()
			shot.rotation = shot.velocity.angle()


func _leave_ghosts(delta: float) -> void:
	_ghost_wait -= delta
	if not is_dashing() or _ghost_wait > 0.0:
		return
	_ghost_wait = ghost_every
	var ghost := ghost_scene.instantiate() as DashGhost
	add_sibling(ghost)
	get_parent().move_child(ghost, get_index())  # drawn behind the player
	ghost.copy_pose(_body as Sprite2D)


func _update_look() -> void:
	var faces_right: bool = aim.point().x > global_position.x
	if is_dashing():
		var lean: StringName = &"dash_side" if absf(_dash_dir.x) > 0.5 else &"dash_front"
		if _anim.assigned_animation != lean:
			_anim.play(lean)
		if not is_zero_approx(_dash_dir.x):
			faces_right = _dash_dir.x > 0.0
	else:
		_anim.play(&"walk" if _walking else &"idle")
	(_body as Sprite2D).flip_h = faces_right  # the art faces left
	_hurt_flash = maxf(_hurt_flash - get_process_delta_time(), 0.0)
	if _hurt_flash > 0.0:
		_body.modulate = Color(1.0, 0.65, 0.6) if Fx.reduce_flashes else Color(1.0, 0.3, 0.25)
	elif is_dodging():
		_body.modulate = Color(1.1, 1.16, 1.1)
	elif health.is_invulnerable():
		var blink: bool = int(Time.get_ticks_msec() / 80.0) % 2 == 0
		_body.modulate = Color(1, 1, 1, 0.3 if blink else 1.0)
	else:
		_body.modulate = Color.WHITE


func _on_died() -> void:
	set_physics_process(false)
	set_process(false)
	collision_layer = 0
	hide()
	died.emit()
