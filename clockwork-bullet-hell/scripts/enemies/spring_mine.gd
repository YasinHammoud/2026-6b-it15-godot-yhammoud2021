class_name SpringMine
extends TimedEnemy
## Spring Mine: sits still. When the player comes within `trigger_range` it winds up
## (wound sprite, shakes, the blast radius shows), then explodes: the player takes
## `attack.bullet_damage` if within `blast_radius`, and the mine is destroyed.

const BLAST_EFFECT: String = "res://scenes/effects/mine_blast.tscn"
## How far ahead (seconds) it predicts where the player runs to.
const PREDICT_TIME: float = 0.35

## Sprite shown while winding up.
@export var wound_texture: Texture2D
## How far the sprite shakes at the end of the wind-up, in pixels.
@export var shake_pixels: float = 2.0

@onready var _radius: Sprite2D = $BlastRadius


func _ready() -> void:
	super()
	# The radius sprite is drawn as a full circle filling its texture.
	_radius.scale = Vector2.ONE * data.blast_radius * 2.0 / _radius.texture.get_width()


## Arms when the player is in range now or will be in a moment, so running past
## it still sets it off.
func _in_range(player: Node2D) -> bool:
	var ahead: Vector2 = player.global_position
	if player is CharacterBody2D:
		ahead += (player as CharacterBody2D).velocity * PREDICT_TIME
	var range_now: float = global_position.distance_to(player.global_position)
	return super(player) or minf(range_now, global_position.distance_to(ahead)) <= data.trigger_range


func _on_wait() -> void:
	_radius.visible = false


func _on_windup() -> void:
	(_body as Sprite2D).texture = wound_texture
	_radius.visible = true


func _on_attack() -> void:
	var player := _target()
	if player and global_position.distance_to(player.global_position) <= data.blast_radius:
		player.take_hit(data.attack.bullet_damage)
	Fx.spawn(self, BLAST_EFFECT, global_position)
	health.take_damage(health.hp)  # destroyed by its own blast


func _update(_delta: float, _player: Node2D) -> void:
	var progress: float = windup_progress()
	var amount: float = shake_pixels * progress
	_body.position = Vector2(randf_range(-amount, amount), randf_range(-amount, amount)).round()
	_radius.modulate.a = lerpf(0.25, 0.8, progress)
