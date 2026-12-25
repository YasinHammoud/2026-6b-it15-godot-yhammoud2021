class_name CogTurret
extends Enemy
## Cog Turret: fires its patterns in a loop while it sees you (all in Enemy).
## Overwound: it glows before it fires, and every ring is followed by one that fills its gaps.

const GLOW := Color(1.6, 1.4, 1.1)


func _ready() -> void:
	super()
	if overwound:
		emitter.ring_echo = OverwindData.shared().ring_echo


func _process(delta: float) -> void:
	super(delta)
	if not overwound:
		return
	var warning: float = OverwindData.shared().ring_warning
	if not emitter.active:
		emitter.hold(warning)  # coming back into view never skips the warning
	_body.self_modulate = GLOW if emitter.fires_within(warning) else Color.WHITE
