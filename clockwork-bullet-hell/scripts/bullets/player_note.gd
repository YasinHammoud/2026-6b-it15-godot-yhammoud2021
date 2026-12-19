class_name PlayerNote
extends Bullet
## A note from the Encore (the Peg Drum's gun). It flies `hang_distance` px, or up to a wall,
## and then hangs there; an enemy that walks into it is hit. When the gun reloads, every
## hanging note flies at the spot the player aims at (Gun.reload calls `release` on the group).

const GROUP: StringName = &"hung_notes"
const HANG_TIME: float = 8.0
const FLY_TIME: float = 2.0
const BLINK: Color = Color(1.9, 1.5, 1.2)
const BLINK_TIME: int = 120  # ms

## Set by the gun: one shot left, so the hanging notes blink.
static var last_call: bool = false

## Px left before it hangs; 0 = it just flies.
var hang_distance: float = 0.0
var _hanging: bool = false

@onready var _note: Sprite2D = $Sprite2D


func _physics_process(delta: float) -> void:
	_note.global_rotation = 0.0  # a note always hangs upright
	var lit: bool = last_call and _hanging and (Time.get_ticks_msec() / BLINK_TIME) % 2 == 0
	_note.self_modulate = BLINK if lit else Color.WHITE
	if _hanging:
		lifetime -= delta
		if lifetime <= 0.0:
			queue_free()
		return
	super(delta)
	if hang_distance > 0.0:
		hang_distance -= velocity.length() * delta
		if hang_distance <= 0.0:
			_hang()


func is_hanging() -> bool:
	return _hanging


## The encore: off to `target` at `speed`, whether it hangs already or not.
func release(target: Vector2, speed: float) -> void:
	remove_from_group(GROUP)
	var way: Vector2 = target - global_position
	velocity = (way if way.length() > 4.0 else velocity).normalized() * speed
	rotation = velocity.angle()
	hang_distance = 0.0
	_hanging = false
	lifetime = FLY_TIME


## A wall in the way stops it, but it waits there for the encore instead of breaking.
func _bounce_or_free(hit: Dictionary) -> void:
	if hang_distance > 0.0 and bounces <= 0 and hit.normal != Vector2.ZERO:
		_hang()
		return
	super(hit)


func _hang() -> void:
	_hanging = true
	lifetime = HANG_TIME
