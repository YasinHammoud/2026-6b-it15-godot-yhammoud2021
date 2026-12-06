class_name Enemy
extends CharacterBody2D
## Basic clockwork enemy: keeps its distance and fires its AttackData.

signal died(enemy: Node)

@export var data: EnemyData

var _flash: float = 0.0

@onready var health: Health = $Health
@onready var emitter: BulletEmitter = $BulletEmitter
@onready var _body: Node2D = $Body


func _ready() -> void:
	health.max_hp = data.max_hp
	health.reset()
	health.died.connect(_on_died)
	emitter.set_attack(data.attack, randf_range(0.8, 1.6))  # stagger enemies


func _physics_process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var active: bool = player != null and player.visible
	emitter.active = active
	velocity = _steer(player) * TimeWarp.enemy_scale() if active else Vector2.ZERO
	move_and_slide()


func _process(delta: float) -> void:
	_body.rotation += delta * data.spin_speed * TimeWarp.enemy_scale()
	_flash = maxf(_flash - delta, 0.0)
	_body.modulate = Color(2.5, 2.5, 2.5) if _flash > 0.0 else Color.WHITE


## Called by player bullets. Returns false if the hit was ignored.
func take_hit(amount: int) -> bool:
	var landed: bool = health.take_damage(amount)
	if landed:
		_flash = 0.07
		AudioManager.play(&"hit_enemy")
	return landed


func _steer(player: Node2D) -> Vector2:
	var offset: Vector2 = player.global_position - global_position
	var distance: float = offset.length()
	if distance > data.keep_distance + 20.0:
		return offset.normalized() * data.move_speed
	if distance < data.keep_distance - 20.0:
		return -offset.normalized() * data.move_speed
	return Vector2.ZERO


func _on_died() -> void:
	AudioManager.play(&"enemy_death")
	Fx.spawn(self, Fx.DEATH_PUFF, global_position)
	Fx.shake(self, &"enemy_death")
	died.emit(self)
	queue_free()
