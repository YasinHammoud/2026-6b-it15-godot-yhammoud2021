class_name RunCarry
extends RefCounted
## What the player takes from one stage to the next (the Stage fills it when the
## lift is ridden, GameState keeps it while the next stage scene loads, and the
## next Stage gives it back to its new Player). Score, cogs and run time already
## live in GameState.

var health: int = 0
var shield: int = 0
## The watch's spring, 0..1.
var wind: float = 0.0
var fittings: Array[FittingData] = []
## The kinds of surprise rooms the run had so far (Room.surprise_id).
var surprises: Array[StringName] = []
