class_name Enemy
extends CharacterBody2D
## Basic clockwork enemy: keeps its distance and cycles bullet patterns.

signal died(enemy: Enemy)

@export var data: EnemyData

var _fire_timer: float = 1.0
var _pattern: int = 0
var _flash: float = 0.0

@onready var health: Health = $Health
@onready var emitter: BulletEmitter = $BulletEmitter
@onready var _body: Node2D = $Body


func _ready() -> void:
	health.max_hp = data.max_hp
	health.reset()
	health.died.connect(_on_died)
	emitter.configure(data)
	_fire_timer = randf_range(0.8, 1.6)  # stagger enemies


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var active: bool = player != null and player.visible
	velocity = _steer(player) if active else Vector2.ZERO
	move_and_slide()
	_fire_timer -= delta
	if active and _fire_timer <= 0.0:
		_fire_timer = data.fire_interval
		_fire_pattern(player)


func _process(delta: float) -> void:
	_body.rotation += delta * 1.2
	_flash = maxf(_flash - delta, 0.0)
	_body.modulate = Color(2.5, 2.5, 2.5) if _flash > 0.0 else Color.WHITE


## Called by player bullets. Returns false if the hit was ignored.
func take_hit(amount: int) -> bool:
	var landed: bool = health.take_damage(amount)
	if landed:
		_flash = 0.07
	return landed


func _steer(player: Node2D) -> Vector2:
	var offset: Vector2 = player.global_position - global_position
	var distance: float = offset.length()
	if distance > data.keep_distance + 20.0:
		return offset.normalized() * data.move_speed
	if distance < data.keep_distance - 20.0:
		return -offset.normalized() * data.move_speed
	return Vector2.ZERO


func _fire_pattern(player: Node2D) -> void:
	match _pattern % 3:
		0:
			emitter.ring(data.ring_count, randf() * TAU)
		1:
			emitter.start_spiral(data.spiral_shots, data.spiral_step_degrees, data.spiral_interval)
		2:
			var aim: float = global_position.angle_to_point(player.global_position)
			emitter.fan(aim, data.fan_count, data.fan_spread_degrees)
	_pattern += 1


func _on_died() -> void:
	died.emit(self)
	queue_free()
