class_name SecretCrack
extends Node2D
## The hairline crack in front of a secret room, placed once in room_base.tscn (hidden).
## The Stage puts it on a closed door spot (`arm`) and wakes it when the room is cleared:
## then it shows and ticks, louder the closer you are. A few shots (`shots`) break it.
## Bullets that hit a wall report where (`bullet_hit`), so it needs no body of its own.

signal broken

const GROUP: StringName = &"secret_cracks"
## Half the size of the door gap it covers, plus a little help with aiming.
const REACH: Vector2 = Vector2(20, 14)

@export var shots: int = 3
## Ticking is heard from this close, in px.
@export var hear_distance: float = 260.0
@export var tick_time: float = 0.8

var _hits: int = 0
var _wait: float = 0.0

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	hide()
	set_process(false)
	set_physics_process(false)


## Sits on `door`, the closed spot that leads to the secret room. Still silent and hidden.
func arm(door: Node2D) -> void:
	position = door.position
	rotation = door.rotation


func wake() -> void:
	if _hits > 0 or is_in_group(GROUP):
		return
	add_to_group(GROUP)
	show()
	set_process(true)
	set_physics_process(true)


func _process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = tick_time
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	if player == null:
		return
	var share: float = player.global_position.distance_to(global_position) / hear_distance
	if share >= 1.0:
		return
	AudioManager.play(&"watch_tick", lerpf(0.0, -22.0, share))
	_sprite.modulate = Color(1.7, 1.6, 1.4)
	create_tween().tween_property(_sprite, ^"modulate", Color.WHITE, 0.3)


## Standing right at the wall, the muzzle is already behind it and the shot never meets
## the wall: such a bullet counts too.
func _physics_process(_delta: float) -> void:
	for bullet: Node2D in get_tree().get_nodes_in_group(&"player_bullets"):
		var local: Vector2 = to_local(bullet.global_position)
		if bullet.is_queued_for_deletion() or absf(local.x) > REACH.x or local.y > -8.0 or local.y < -64.0:
			continue
		bullet.queue_free()
		bullet_hit(global_position)
		return


## A player bullet hit a wall at `at` (called on the group by Bullet).
func bullet_hit(at: Vector2) -> void:
	var local: Vector2 = to_local(at).abs()
	if local.x > REACH.x or local.y > REACH.y:
		return
	_hits += 1
	Fx.spawn(self, Fx.DASH_DUST, global_position)
	AudioManager.play(&"hit_enemy")
	if _hits < shots:
		_sprite.frame = mini(_hits, _sprite.hframes - 1)
		return
	remove_from_group(GROUP)
	set_process(false)
	set_physics_process(false)
	hide()
	Fx.spawn(self, Fx.DEATH_PUFF, global_position)
	Fx.shake(self, &"enemy_death")
	AudioManager.play(&"wall_break")
	broken.emit()
