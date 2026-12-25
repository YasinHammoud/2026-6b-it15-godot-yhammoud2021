class_name Enemy
extends CharacterBody2D
## Basic clockwork enemy: moves with its EnemyBrain (flank, keep distance, circle, spread out)
## and fires its AttackData while it can see the player.

signal died(enemy: Node)

@export var data: EnemyData
## Wound one turn too far: tougher and with one changed rule. Set before it enters the room.
var overwound: bool = false

var _flash: float = 0.0
var _brain: EnemyBrain

@onready var health: Health = $Health
@onready var emitter: BulletEmitter = $BulletEmitter
@onready var _body: Node2D = $Body
## Optional: plays "walk" while moving and "idle" otherwise (frames of the Body sprite sheet).
@onready var _anim: AnimationPlayer = get_node_or_null(^"Anim")


func _ready() -> void:
	health.max_hp = data.max_hp * (OverwindData.shared().health_times if overwound else 1)
	health.reset()
	health.died.connect(_on_died)
	_brain = EnemyBrain.new(self)
	emitter.set_attack(data.attack, randf_range(0.8, 1.6))  # stagger enemies
	if overwound:
		scale = Vector2.ONE * OverwindData.shared().size
		$SpringSpot.add_child(OverwindData.shared().spring.instantiate())


func _physics_process(delta: float) -> void:
	var player := foe()
	var active: bool = player != null and player.visible
	if active:
		_brain.tick(delta * TimeWarp.enemy_scale(), player)
	emitter.active = active and can_see_player()
	_move_smooth(_steer(player) if active else Vector2.ZERO, delta)


## Brass cogs it drops.
func cogs() -> int:
	return data.cogs * (OverwindData.shared().cogs_times if overwound else 1)


## Only enemies with a placed `SpringSpot` have a rule for it.
func can_be_overwound() -> bool:
	return has_node(^"SpringSpot")


## Who it fights: the Master's Watch copy while that one is after it, else the nearest
## Ticking Lure, else the player.
func foe() -> Node2D:
	var copy := CopyFighter.foe_of(self)
	if copy:
		return copy
	var lure := TickingLure.nearest(self)
	return lure if lure else get_tree().get_first_node_in_group(&"player") as Node2D


## True when it may shoot: it sees the player, or its data says it doesn't need to.
func can_see_player() -> bool:
	return not data.needs_line_of_sight or _brain.has_line_of_sight


## Accelerates towards `desired` (scaled by the enemy time warp) and moves.
func _move_smooth(desired: Vector2, delta: float) -> void:
	var warp: float = TimeWarp.enemy_scale()
	velocity = velocity.move_toward(desired * warp, data.acceleration * warp * delta)
	move_and_slide()


func _process(delta: float) -> void:
	_body.rotation += delta * data.spin_speed * TimeWarp.enemy_scale()
	_flash = maxf(_flash - delta, 0.0)
	_body.modulate = Fx.hit_flash_color() if _flash > 0.0 else Color.WHITE
	if _anim:
		_anim.speed_scale = TimeWarp.enemy_scale()
		_anim.play(_animation())
		if _body is Sprite2D:
			(_body as Sprite2D).flip_h = _faces_left((_body as Sprite2D).flip_h)


## The animation to show now. Enemies with more rows than idle and walk override it.
func _animation() -> StringName:
	return &"walk" if velocity.length() > 5.0 else &"idle"


## Sprites are drawn facing right; `now` is how it is turned at the moment.
func _faces_left(now: bool) -> bool:
	return velocity.x < 0.0 if absf(velocity.x) > 5.0 else now


## Called by player bullets. Returns false if the hit was ignored.
func take_hit(amount: int) -> bool:
	var landed: bool = health.take_damage(amount)
	if landed:
		_flash = 0.07
		AudioManager.play(&"hit_enemy")
	return landed


func _steer(player: Node2D) -> Vector2:
	return _brain.desired_velocity(player)


func _on_died() -> void:
	AudioManager.play(&"enemy_death")
	Fx.spawn(self, Fx.DEATH_PUFF, global_position)
	Fx.shake(self, &"enemy_death")
	died.emit(self)
	get_tree().call_group(WindFittings.GROUP, &"enemy_died", global_position)
	queue_free()
