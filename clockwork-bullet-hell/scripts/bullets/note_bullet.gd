class_name NoteBullet
extends Bullet
## A note of the Musical Boat's song: an enemy bullet that only moves on the beat. All notes
## share the song's `flow` (0 = hanging still), which the boat sets every frame, so the whole
## room moves and rests together. They still hurt while they hang. `glow` warns of the encore.

## Speed of every note, as a share of its own speed (above 1 in the middle of a step).
static var flow: float = 1.0
## Glow of every note, 0 to 1.
static var glow: float = 0.0

@onready var _note: Sprite2D = $Sprite2D
@onready var _ring: Sprite2D = $Glow


func _physics_process(delta: float) -> void:
	super(delta * flow)
	_note.global_rotation = 0.0  # a note always hangs upright
	_ring.modulate.a = glow


## Back to normal flight once the song is over.
static func end_song() -> void:
	flow = 1.0
	glow = 0.0
