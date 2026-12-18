extends WatchAbility
## Orrery: the placed planets under `Planets` orbit the player like a little
## brass heaven and swallow enemy bullets that touch them. Each planet takes
## `hits_per_planet` bullets, then it is gone. WatchData: `duration` = seconds
## the orbit lasts (times `strength`, so fittings make it last longer),
## `radius` = orbit radius. When every planet is used up, it ends early.

const ORBIT_SPEED: float = 3.2
const FADE: float = 0.4
const FLASH_TIME: float = 0.08

## Bullets one planet can swallow before it breaks off.
@export var hits_per_planet: int = 4
## How close (px) an enemy bullet must come to a planet to be swallowed.
@export var catch_radius: float = 8.0

var _user: Node2D
var _data: WatchData
var _life: float = 0.0
var _angle: float = 0.0
var _hits: Array[int] = []
var _flash: Array[float] = []

@onready var _planets: Array[Node] = $Planets.get_children()


func activate(data: WatchData, user: Node2D) -> void:
	_data = data
	_user = user
	_life = data.duration * strength
	_angle = randf() * TAU
	for i in _planets.size():
		_hits.append(hits_per_planet)
		_flash.append(0.0)


func _process(delta: float) -> void:
	if _data == null or not is_instance_valid(_user):
		queue_free()
		return
	_life -= delta
	_angle += ORBIT_SPEED * delta
	global_position = _user.global_position
	var alive: int = 0
	for i in _planets.size():
		var planet: Sprite2D = _planets[i]
		if _hits[i] <= 0:
			continue
		alive += 1
		planet.position = Vector2.from_angle(_angle + TAU * i / _planets.size()) * _data.radius
		_flash[i] = maxf(_flash[i] - delta, 0.0)
		planet.frame = 1 if _flash[i] > 0.0 else 0
		_catch(i, planet)
	modulate.a = clampf(_life / FADE, 0.0, 1.0)
	if _life <= 0.0 or alive == 0:
		queue_free()


func _catch(i: int, planet: Sprite2D) -> void:
	for bullet: Node2D in get_tree().get_nodes_in_group(&"enemy_bullets"):
		if bullet.is_queued_for_deletion():
			continue
		if planet.global_position.distance_to(bullet.global_position) > catch_radius:
			continue
		bullet.queue_free()
		_hits[i] -= 1
		_flash[i] = FLASH_TIME
		if _hits[i] <= 0:
			planet.hide()
			return
