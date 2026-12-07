class_name UnlockList
extends Resource
## Every watch in the game, in the order the Collectibles and watch-select
## screens show them. data/unlocks/unlock_list.tres is the only one.

@export var unlocks: Array[WatchUnlock] = []
