class_name WindupSoldier
extends TimedEnemy
## Wind-up Soldier: marches towards the player, then stops and winds its key (the key
## spins fast and it takes extra damage), then fires a quick burst of aimed shots
## (`salvo_shots` every `salvo_interval` from its AttackData).

## Key spin in radians per second while marching and while winding.
@export var key_spin_walking: float = 2.0
@export var key_spin_winding: float = 18.0

var _burst_left: int = 0
var _burst_timer: float = 0.0

@onready var _key: Sprite2D = $Key


func _on_attack() -> void:
	_burst_left = data.attack.salvo_shots
	_burst_timer = 0.0


## Marches and circles between attacks, stands still to wind and fire. It won't start
## winding (double damage) with the player closer than `min_attack_distance`; it backs off first.
func _move(player: Node2D) -> Vector2:
	return _steer(player) if phase == Phase.WAIT else Vector2.ZERO


func _update(delta: float, _player: Node2D) -> void:
	var winding: bool = phase == Phase.WINDUP
	_key.rotation += delta * (key_spin_winding if winding else key_spin_walking)
	_body.scale = Vector2(1.0, 1.0 - 0.15 * windup_progress())  # squashes while winding
	if _burst_left <= 0:
		return
	_burst_timer -= delta
	while _burst_timer <= 0.0 and _burst_left > 0:
		_burst_timer += data.attack.salvo_interval
		emitter.fire(emitter.aim_angle())  # re-aims (with lead) for every shot
		_burst_left -= 1
