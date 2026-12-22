# Clockwork Bullet Hell: rules for Claude

Read `PROJECT.md` first. It maps the project and its current status. `ROADMAP.md` lists what is still to do: tick a task (`- [x]`) when you finish it.

## Tech
- Godot 4.7, GDScript with static typing, small files (aim for under 150 lines), snake_case files and PascalCase `class_name`.
- Viewport is 640x360, pixel-perfect. Every room and every entity is its own scene, composed in the editor.
- **Always use real scenes, placed as instances in the `.tscn`, so everything is visible in the Godot 2D view.** Rooms contain their walls, floor, door, `PlayerSpawn`, obstacles and enemies as placed nodes. The stage contains all of its rooms, the player, the camera and the HUD. Code may only spawn dynamic things (bullets, effects, pickups, and enemies from a room's `RoomSpawns` inside its placed `SpawnAreas`) from a `PackedScene`, and it never builds levels, rooms or UI.
- Randomness only picks among placed scenes (e.g. room order from `Rooms/Pool`) and rolls enemies within each room's rules; it never generates rooms. The one exception is the floor grid: `FloorGenerator` picks which cells hold which kind of room, and those cells are still filled with the placed rooms.
- Gameplay numbers go in `.tres` files under `data/`. Scripts talk to each other through signals, without long `get_parent()` chains.
- Never draw art in code (`_draw`, `Polygon2D`). Every visual is a sprite showing a PNG from `assets/`. The art spec is `assets/README.md`.

## Saving tokens
- Don't read `.godot/`, `*.import`, `*.uid`, images or audio.
- Make small edits in place rather than rewriting whole files.
- Before each commit, do one quick smoke check: launch headless and confirm there are no errors.

## Slow tests and checks
- Still run every test and check you normally would, just as often, including the slow ones. Make them finish sooner instead: split slow ones into parts that don't depend on each other and run those at the same time in one tool call.
- Run at most 4 Godot processes at once, each with its own scratch `APPDATA` folder so they never touch the real save. Run `--import` on its own, before the others start.
- When you write a test script, make it finish in about a minute, unless it needs a longer run to give a reliable answer.

## Git
- Commit after each step with conventional commits (`feat:`, `fix:`, `refactor:`, `docs:`, `chore:`).
- Never force-push. Never commit the repo-root `project.godot` or `icon.svg.import`, and don't touch other top-level folders.

## Docs
- The only docs to keep updated are `PROJECT.md`, `ROADMAP.md` and `assets/README.md`. Update `PROJECT.md` whenever files or status change, and update `assets/README.md` whenever art files change.
- `docs/GDD.md` is the design reference. Change it only when asked.
