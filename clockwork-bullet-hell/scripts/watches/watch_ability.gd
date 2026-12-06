class_name WatchAbility
extends Node2D
## Base for a watch's effect scene. It is added to the room at the
## player's position, then activate() is called with the watch's data
## and the player who used it.


func activate(_data: WatchData, _user: Node2D) -> void:
	pass
