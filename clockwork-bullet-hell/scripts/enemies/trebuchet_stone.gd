class_name TrebuchetStone
extends Node2D
## The Trebuchet's landing mark and, once thrown, its stone. The stone flies in a high arc
## over cover, hurts the player inside `blast_radius` where it lands, and breaks into
## `fan_count` pieces of rubble (bullets) over `fan_spread_degrees`, flying onwards.

## Top of the arc, px.
const ARC: float = 70.0
const SPIN_FPS: float = 12.0
## The rubble starts this far from the mark's middle.
const RUBBLE_START: float = 6.0

var _data: EnemyData
var _from: Vector2
var _age: float = 0.0

@onready var _mark: Sprite2D = $Mark
@onready var _shadow: Sprite2D = $Shadow
@onready var _stone: Sprite2D = $Stone


func _ready() -> void:
	add_to_group(&"room_effects")  # goes away with the floor
	_stone.hide()
	_shadow.hide()


## Every click of the winch closes the ring further.
func show_click(click: int) -> void:
	_mark.frame = clampi(click - 1, 0, _mark.hframes - 1)


func throw_from(from: Vector2, data: EnemyData) -> void:
	_from = from
	_data = data
	_stone.show()
	_shadow.show()
	_place(0.0)


func _process(delta: float) -> void:
	if _data == null:
		return
	_age += delta * TimeWarp.enemy_scale()
	_mark.visible = fmod(_age, 0.16) < 0.1
	if _age >= _data.flight_time:
		_land()
	else:
		_place(_age / _data.flight_time)


func _place(share: float) -> void:
	var ground: Vector2 = (_from - global_position) * (1.0 - share)
	_shadow.position = ground
	_stone.position = ground + Vector2.UP * ARC * sin(PI * share)
	_stone.frame = int(_age * SPIN_FPS) % _stone.hframes


func _land() -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player and player.visible and player.global_position.distance_to(global_position) < _data.blast_radius:
		player.take_hit(_data.attack.bullet_damage, _data)
	var onwards: float = _from.angle_to_point(global_position)
	var spread: float = deg_to_rad(_data.attack.fan_spread_degrees)
	var count: int = _data.attack.fan_count
	for i in count:
		var way := Vector2.from_angle(onwards + spread * (float(i) / maxi(count - 1, 1) - 0.5))
		var bullet: Bullet = _data.attack.bullet_scene.instantiate()
		bullet.setup(global_position + way * RUBBLE_START, way * _data.attack.bullet_speed, _data.attack.bullet_damage)
		bullet.shooter = _data
		get_tree().current_scene.add_child(bullet)
	Fx.spawn(self, Fx.DEATH_PUFF, global_position)
	AudioManager.play(&"wall_break", -6.0)
	queue_free()
