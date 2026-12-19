class_name MastersWatch
extends WatchAbility
## The Master's Watch: a brass copy of the player unfolds, the watch flies from the wrist
## into its chest, and it fights beside the player until its time is up and the watch comes
## back. Meanwhile the WatchSlot is lent: no ability, no winding, its gauge shows the time
## left. WatchData: `duration` = seconds it fights (times `strength`). A second effect while
## one runs (Strike Hammer's echo) only adds time.

enum Phase { UNFOLD, HAND_OVER, FIGHT, RETURN, GONE }

const GROUP: StringName = &"masters_copy"
const BESIDE: float = 28.0
## Further from the player than this it was left in another room.
const LOST: float = 700.0
const ARC: float = 16.0

var _phase: Phase = Phase.UNFOLD
var _time: float = 0.0
var _left: float = 0.0
var _total: float = 1.0
var _idle: float = 0.0
var _player: Player
var _slot: WatchSlot

@onready var _fighter: CopyFighter = $Fighter
@onready var _watch: Sprite2D = $Watch


func activate(data: WatchData, user: Node2D) -> void:
	var seconds: float = data.duration * strength
	for other: MastersWatch in get_tree().get_nodes_in_group(GROUP):
		if other.add_time(seconds):
			queue_free()
			return
	add_to_group(GROUP)
	_player = user as Player
	_slot = _player.watch_slot
	_slot.lend()
	_left = seconds
	_total = seconds
	_watch.texture = data.icon
	_fighter.global_position = _free_spot()
	_fighter.prepare(_player)
	_fighter.hurt.connect(func() -> void: _left -= _fighter.stats.hit_cost)
	_watch.global_position = _player.global_position
	AudioManager.play(&"copy_unfold", -3.0)


## False once it is on its way out.
func add_time(seconds: float) -> bool:
	if _phase >= Phase.RETURN:
		return false
	_left += seconds
	_total = maxf(_total, _left)
	return true


func _physics_process(delta: float) -> void:
	if _player == null or _phase == Phase.GONE:
		return
	# The player died, left the room, or a scene plays: no goodbye.
	if not _player.visible or _player.process_mode == PROCESS_MODE_DISABLED \
			or _player.global_position.distance_to(_fighter.global_position) > LOST:
		Fx.spawn(self, Fx.PICKUP_FLASH, _fighter.global_position)
		queue_free()
		return
	_time += delta
	match _phase:
		Phase.UNFOLD:
			_fighter.unfold(_time / _fighter.stats.unfold_time)
			_watch.global_position = _player.global_position
			if _time >= _fighter.stats.unfold_time:
				_next(Phase.HAND_OVER)
				AudioManager.play(&"watch_wind", -4.0)
		Phase.HAND_OVER:
			if _fly(_player.global_position, _fighter.chest.global_position):
				_next(Phase.FIGHT)
				_watch.hide()
				_fighter.wake()
				Fx.spawn(self, Fx.PICKUP_FLASH, _fighter.chest.global_position)
				AudioManager.play(&"copy_wake", -2.0)
		Phase.FIGHT:
			_fight(delta)
		Phase.RETURN:
			if _fly(_fighter.chest.global_position, _player.global_position):
				_next(Phase.GONE)
				_watch.hide()
				_give_back()
				AudioManager.play(&"gear_click", -3.0)
				AudioManager.play(&"copy_fall", -5.0)
				_fighter.fall_apart().tween_callback(queue_free)


func _fight(delta: float) -> void:
	_left -= delta
	_idle = 0.0 if _fighter.brain.target else _idle + delta
	_slot.show_lent(_left / _total)
	if _left <= 0.0 or _idle > _fighter.stats.idle_time:
		_fighter.stop()
		_watch.show()
		_next(Phase.RETURN)
		AudioManager.play(&"copy_tick", -4.0)


## Moves the watch in a small arc; true when it arrived.
func _fly(from: Vector2, to: Vector2) -> bool:
	var share: float = clampf(_time / _fighter.stats.hand_over_time, 0.0, 1.0)
	_watch.global_position = from.lerp(to, share) + Vector2.UP * sin(share * PI) * ARC
	return share >= 1.0


func _next(phase: Phase) -> void:
	_phase = phase
	_time = 0.0


## Beside the player, away from walls; the side the player aims at first.
func _free_spot() -> Vector2:
	var from: Vector2 = _player.global_position
	var aim: float = _player.gun.global_rotation
	for turn: float in [0.9, -0.9, 1.8, -1.8, 2.7, -2.7]:
		var way := Vector2.from_angle(aim + turn)
		var query := PhysicsRayQueryParameters2D.create(from, from + way * BESIDE * 1.4, BulletSense.WALK_LAYERS)
		if get_world_2d().direct_space_state.intersect_ray(query).is_empty():
			return from + way * BESIDE
	return from


func _give_back() -> void:
	if is_instance_valid(_slot) and _slot.is_lent():
		_slot.take_back()
	_slot = null


## However it ends, the watch is back on the wrist.
func _exit_tree() -> void:
	_give_back()
