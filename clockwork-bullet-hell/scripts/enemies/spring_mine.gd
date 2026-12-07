class_name SpringMine
extends TimedEnemy
## Spring Mine: sits still. When the player comes within `trigger_range` it winds up
## (swaps to the wound sprite and shakes harder), then bursts into a ring of shots.

## Sprite shown while winding up.
@export var wound_texture: Texture2D
## How far the sprite shakes at the end of the wind-up, in pixels.
@export var shake_pixels: float = 2.0

var _idle_texture: Texture2D


func _ready() -> void:
	_idle_texture = ($Body as Sprite2D).texture
	super()


func _on_wait() -> void:
	(_body as Sprite2D).texture = _idle_texture


func _on_windup() -> void:
	(_body as Sprite2D).texture = wound_texture


func _on_attack() -> void:
	emitter.perform(BulletEmitter.Pattern.RING)
	(_body as Sprite2D).texture = _idle_texture


func _update(_delta: float, _player: Node2D) -> void:
	var amount: float = shake_pixels * windup_progress()
	_body.position = Vector2(randf_range(-amount, amount), randf_range(-amount, amount)).round()
