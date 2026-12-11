class_name WatchAbility
extends Node2D
## Base for a watch's effect scene. It is added to the room at the
## player's position, then activate() is called with the watch's data
## and the player who used it.

## Set by WatchSlot before activate(): fittings scale the effect with it
## (duration, radius or count, whatever fits the watch). 1.0 = normal.
var strength: float = 1.0

func activate(_data: WatchData, _user: Node2D) -> void:
	pass
