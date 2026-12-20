---
name: floor-maker
description: Make, change or check how a stage's floor is laid out in Clockwork Bullet Hell (clockwork-bullet-hell/). Use for any task that tunes random floors (floor_recipe.tres, FloorGenerator), adds or edits a hand-made floor plan, changes how rooms are picked for a floor (FloorBuilder, stage pools), adds a new room role or stage, or asks why a floor can't be filled. Single rooms are the room-maker skill.
---

# Floors in Clockwork Bullet Hell

The game is in `clockwork-bullet-hell/` (Godot 4.7). Read its `PROJECT.md` first as usual; this skill is only about the floor layout. Making or changing a single room is the **room-maker** skill; use both when a floor needs new rooms.

## How a floor is built (runtime)
`Stage.build_floor()` (`scripts/stages/stage.gd`) runs once per run:
1. With chance `floor_recipe.generated_chance` it asks `FloorGenerator.generate()` for a random layout, up to `attempts` times.
2. Otherwise, or when no random layout could be filled, it shuffles the placed `FloorPlan`s under `FloorPlans` in `scenes/stages/stage.tscn` and takes the first one that can be filled.
3. `FloorBuilder.build()` fills every cell with an **unused placed room** of the cell's role that has a door spot towards every neighbour (most constrained cells first, backtracking). Door spots without a neighbour become wall.

A layout is only a `Dictionary[Vector2i, FloorSlot.Role]` on a grid of at most `FloorPlan.MAX_SIZE` (5x5, the minimap grid). Roles: START, FIGHT, SPECIAL (treasure), SHOP, BOSS, SURPRISE; pools: `StartRoom`, `Rooms/Pool`, `Rooms/Special`, `Rooms/Shops`, `Rooms/BossRooms`, `Rooms/Surprise`.

**Hard rule (CLAUDE.md):** randomness only picks among placed scenes. The generator may choose which cell holds which role; it never makes rooms, walls or props. Never add code that builds or edits rooms at runtime.

## Random floors: `data/floors/floor_recipe.tres` (`FloorRecipe`)
| Field | Now | Effect |
|---|---|---|
| `generated_chance` | 0.75 | Share of runs with a random layout; the rest use placed plans. |
| `min_fights`/`max_fights` | 5/6 | Fight rooms per floor. More = longer runs and more door combos needed. |
| `secret_chance` | 0.85 / 1.0 / 0.95 | Secret room behind a fight room's wall, added by the Stage after the layout (`SecretSpot`). Only 6 to 7 of 10 floors have a free spot, so about 6 of 10 get one. |
| `specials`, `shops`, `surprises` | 1, 1, 1 | Dead ends hung off fight rooms. Each needs a free room in its pool. |
| `min_boss_distance` | 4 | Boss at least this many rooms from the start. Too high with few fights = more stuck tries. |
| `max_junctions`/`max_crossings` | 2/1 | Caps fight rooms with 3+/4 doors, because few fight rooms have 3-4 door spots. |
| `straightness` | 0.6 | High = long corridors of rooms, low = bushy. |
| `loop_chance` | 0.15 | Keeping a room that touches two rooms (loops). Loops need more 3-4 door rooms. |
| `attempts` | 30 | Tries before falling back to a placed plan. |

Tune numbers in the `.tres` only, never in `floor_generator.gd`. Before raising fights, junctions or loops, check the pools have enough rooms with those door combinations (see "Checking").

## Hand-made floor plans (`scenes/floors/floor_plan_XX.tscn`)
Use a plan for shapes the generator doesn't make (rings, long galleries, two wings). Current: 01-04, 06 ring, 07 gallery, 08 two wings; 05 is an unplaced old copy.
- Root `Node2D` with `floor_plan.gd`; children are `FloorSlot`s (`Sprite2D` + `floor_slot.gd`, texture `assets/ui/minimap/cell_visited.png`, `scale` (4, 4), `role` 0-4) with an `Icon` `Sprite2D` child (`icon_start/boss/shop/treasure.png`) so the plan reads in the 2D view.
- Slots sit on the **64 px grid** (`FloorPlan.CELL`); touching slots are joined by a door. Exactly one START and one BOSS. Keep within 5x5 cells.
- Make one by duplicating a plan and editing slot positions/roles (copy the node pattern above), then add it as an instance under `FloorPlans` in `stage.tscn` (ext_resource + node, like `FloorPlan06`). Plans are hidden in game.
- Design: the boss at the end of the longest path, specials/shop as side branches, at least one choice of route. Avoid 4-door fight cells unless 4-door fight rooms exist.

## Checking
There is no separate floor tool: the room checker covers floors. Run it after every floor change, from `clockwork-bullet-hell/`:
```powershell
& $godot --headless --path . -s res://addons/room_tools/cli_check_rooms.gd
```
(`FloorChecker` in `addons/room_tools/floor_checker.gd`.) It reports, per placed plan, whether it can be filled (same backtracking as `FloorBuilder`), runs `FloorGenerator` with the recipe 300 times and warns which door combinations random floors run short of, plus overlapping rooms in the stage. In the editor: the Rooms dock's **All + floors** button.

Fixing "runs short of X": add a room with those door spots (room-maker skill), or give an existing room that spot, or lower `max_junctions`/`max_crossings`/`loop_chance`. Prefer more rooms: variety is the point.

To replay a floor: set `run_seed` on the Stage node (0 = random). Cloud sessions have no Godot: say what you changed and ask Yasin to run the check, or use a Remote Control session on his PC.

## When you change the floor system
`FloorChecker` mirrors `FloorBuilder` (fit rule, order) and `FloorGenerator` (it calls it). A new role means: `FloorSlot.Role`, its pool node in `stage.tscn`, `Stage.build_floor()` pools, a minimap icon, the generator's attach step and `FloorChecker`. **Stages:** each stage is its own scene with its own pools, plans and recipe: `stage.tscn` (`floor_recipe.tres`) and `stage_2.tscn` (`floor_recipe_2.tres`, 80% random, stage 1's plans 01 and 03 as fallback), plus `stage_3.tscn` (`floor_recipe_3.tres`, same fallback), each in a game scene (`main.tscn`, `main_2.tscn`, `main_3.tscn`). A new stage: a new `stage_N.tscn` + `main_N.tscn` (`first_stage` off), the previous Stage's `next_stage` pointing at it, and its path added to `StageRegistry.STAGES` (the checker then covers it) and `STAGE_TILES` in `cli_new_room.gd`. Keep this file, room-maker and `PROJECT.md` up to date along with it.
