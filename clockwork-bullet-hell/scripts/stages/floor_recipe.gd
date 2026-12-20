class_name FloorRecipe
extends Resource
## Numbers for random floor layouts (FloorGenerator). Set on the Stage as `floor_recipe`.
## The rooms that fill a layout are still the placed ones; only the grid is random.

## Chance (0-1) that a run gets a generated layout instead of one of the placed FloorPlans.
@export_range(0.0, 1.0) var generated_chance: float = 0.75
@export var min_fights: int = 5
@export var max_fights: int = 7
## Treasure rooms (Rooms/Special), each a dead end off a fight room.
@export var specials: int = 1
@export var shops: int = 1
## Surprise rooms (Rooms/Surprise), dead ends too.
@export var surprises: int = 1
## The boss room is at least this many rooms away from the start.
@export var min_boss_distance: int = 4
## Most fight rooms with 3 or 4 doors (few fight rooms have that many door spots).
@export var max_junctions: int = 2
## Most fight rooms with all 4 doors.
@export var max_crossings: int = 1
## Chance (0-1) to grow from the newest room (long paths) instead of a random one (bushy).
@export_range(0.0, 1.0) var straightness: float = 0.6
## Chance (0-1) to keep a new fight room that touches two rooms (makes a loop).
@export_range(0.0, 1.0) var loop_chance: float = 0.15
## Layouts tried before falling back to a placed FloorPlan.
@export var attempts: int = 30
