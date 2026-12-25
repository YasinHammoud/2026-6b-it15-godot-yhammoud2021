class_name SurpriseData
extends Resource
## What a floor's fight rooms may surprise you with (data/stages/surprises_*.tres):
## a miniboss that takes over a room, and overwound enemies. FloorSurprises rolls them.

@export_group("Miniboss")
@export var mini_boss: PackedScene
## Chance that this floor has one at all.
@export_range(0.0, 1.0) var mini_boss_chance: float = 0.33
## It waits for a fight between these two (rolled, counted from the first one you enter)
## and takes the first suitable room from then on.
@export var earliest_fight: int = 2
@export var latest_fight: int = 4
## Appears where it stood when it is beaten (a MiniBossReward).
@export var reward: PackedScene
@export_group("Overwound enemies")
## Share of all fights of the floor that have one.
@export_range(0.0, 1.0) var overwound_chance: float = 0.0
## A floor can end before a chance handed on is used up. It starts with this many fights'
## worth of chance, so the share above comes out right (measured with thousands of floors).
@export var overwound_head_start: float = 0.0
## Enemies that can be overwound here.
@export var overwound: Array[PackedScene] = []
