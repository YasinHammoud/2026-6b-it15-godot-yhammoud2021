class_name BossBomb
extends Node2D
## A bomb the Ornithopter drops while flying. It lies on the floor with its
## blast ring blinking, then bursts: it hurts the player inside `blast_radius`
## and fires a ring of `ring` enemy bullets. Spawned from its packed scene.

@export var fuse: float = 1.2
@export var blast_radius: float = 22.0
@export var bullet_scene: PackedScene
@export var bullet_speed: float = 75.0

## Bullets in the burst ring (set by the Ornithopter from its phase).
var ring: int = 6
var _left: float = 0.0

@onready var _warning: Sprite2D = $Warning


func _ready() -> void:
	_left = fuse


func _process(delta: float) -> void:
	_left -= delta * TimeWarp.enemy_scale()
	_warning.modulate.a = 0.4 + 0.6 * float(fmod(_left, 0.24) > 0.12 or _left > fuse * 0.5)
	if _left <= 0.0:
		_burst()


func _burst() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player and player.visible and player.global_position.distance_to(global_position) < blast_radius:
		player.take_hit(1)
	var offset: float = randf() * TAU
	for i in ring:
		var bullet: Bullet = bullet_scene.instantiate()
		bullet.setup(global_position, Vector2.from_angle(offset + TAU * i / ring) * bullet_speed, 1)
		get_tree().current_scene.add_child(bullet)
	Fx.spawn(self, Fx.DEATH_PUFF, global_position)
	AudioManager.play(&"hit_enemy", -6.0)
	queue_free()
