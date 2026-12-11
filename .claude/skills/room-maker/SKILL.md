---
name: room-maker
description: Make, change or check a room in Clockwork Bullet Hell (clockwork-bullet-hell/). Use for any task that adds a fight, treasure, rest, shop or boss room, changes a room's size, doors, cover or spawn areas, edits a floor plan, or asks whether rooms and floor plans still work. Covers the room rules, the Room Tools dock and the headless create/check commands.
---

# Rooms in Clockwork Bullet Hell

The game is in `clockwork-bullet-hell/` (Godot 4.7). Read its `PROJECT.md` first as usual; this skill is only about rooms.
The tools live in `clockwork-bullet-hell/addons/room_tools/` (editor plugin "Room Tools", enabled in `project.godot`).

## The rules a room must follow
- A room is a **New Inherited Scene of `scenes/rooms/room_base.tscn`** saved in `scenes/rooms/`. It keeps the base nodes: `Floor` (+ `Floor/Shade`, `Floor/Decor`), `Walls` (+ `Walls/Tiles`), `Doors/Top|Bottom|Left|Right`, `PlayerSpawn`, `Obstacles`, `Navigation`, `Enemies`, `SpawnAreas`. Never build rooms in code; everything is a placed node.
- Size and door spots are set on `Walls` (`RoomWalls`): `size` (at least 640x368, multiples of 16, at most 1152x784 so it fits its slot in the stage), `doors` flags (1 to 4 spots), `door_at_*` (0-1 along each wall, doors snap to the 16 px grid) and `tile_seed` (other floor/wall variants). Walls, floor tiles and doors follow live in the editor.
- **Tiles:** floor and walls are `TileMapLayer`s painted by `RoomWalls` from `scenes/rooms/room_tileset.tres` (the sheet `assets/sprites/tiles/tiles_sheet.png`, slots in `scripts/rooms/room_tiles.gd`). Never paint `Floor`, `Floor/Shade` or `Walls/Tiles` by hand: they are repainted on load. Hand-placed floor details go on `Floor/Decor`. The **top wall is 3 tiles (48 px) high** (cap, face, base) and solid; the other walls are 16 px. So the floor starts at y 48: keep PlayerSpawn, spawn areas, props and cover at y >= 48 (the checker uses `Walls.inner_rect()`).
- A floor plan slot only gets a room that has a door spot towards **every** neighbouring slot. More rooms with the door combinations the plans need = more variety. Spots without a neighbour become wall at runtime.
- Keep a **64x64 px space just inside every door spot** free of cover and props. Every door, and every spawn area, must be reachable on the nav floor (cover under `Obstacles` is cut out of it with a 10 px margin).
- Cover (pillars `pillar.tscn` 32x32, cover walls `low_wall_h.tscn` / `low_wall_v.tscn`, walls of any size `inner_wall.tscn` with `size` set on the instance) goes under `Obstacles`; only `RectangleShape2D` collision is used by spawning and the checker. Their art is a `Tiles` child (`TileBlock`, painted from the same sheet: a cap, plus a face at the bottom when 2+ tiles high), so keep sizes in multiples of 16 and edges on the 16 px grid (the dock snaps them).
- **Fight rooms**: `spawns` = a `RoomSpawns` `.tres` in `data/rooms/` (count, waves, one `SpawnRule` per enemy type) and at least one `SpawnArea` (Area2D + `spawn_area.gd` + `RectangleShape2D`) under `SpawnAreas`, fully inside the walls. Nothing spawns within `min_player_distance` of the door the player came in by.
- **Treasure / rest / special**: no `spawns`, a `title`, a `map_icon` (`assets/ui/minimap/icon_*.png`), props under `Props`.
- **Shop**: like special, with a `Shopkeeper` and `ShopPedestal`s (item, price, icon per pedestal).
- **Boss**: the boss scene from `scenes/bosses/` placed under `Enemies`, `map_icon` = `icon_boss.png`.
- A room only shows up in runs once it is placed in `scenes/stages/stage.tscn` under its pool: `Rooms/Pool` (fight), `Rooms/Special` (treasure/rest/special), `Rooms/Shops` (shop), `Rooms/BossRooms` (boss). Rooms in a pool sit 1200 px apart along x. `Rooms/StartRoom` is the only start room.

## Making a room
In the editor (what Yasin uses): the **Rooms** dock (top right). Fill in name, kind, width, height, door spots (and the spawns template, boss or title), keep "Place in stage.tscn" ticked, press **Create room**. It writes the scene (and a copy of the spawns `.tres` for fight rooms), places it in the stage pool, opens it and checks it. Then add cover with the dock's **Build in open room** part (pick a piece, click the live map; it lands under `Obstacles` and the room is re-checked) and move the spawn area by hand.

Headless (what Claude uses), from `clockwork-bullet-hell/`:
```powershell
& $godot --headless --path . -s res://addons/room_tools/cli_new_room.gd -- --name room_11 --kind fight --size 896x512 --doors top,left,right --spawns room_03_spawns.tres
& $godot --headless --path . --import
```
`--kind` is fight, treasure, rest, special, shop or boss (`--boss mainspring.tscn`); `--title "TEXT"` for non-fight rooms; `--no-stage` to skip placing it. Then edit the new `.tscn` in place to add cover under `Obstacles` (copy the ext_resource + node pattern from another room) and tune the new `data/rooms/<name>_spawns.tres`. `$godot` is the Godot console exe (see the local setup memory: `Godot_v4.7.2-stable_win64_console.exe`). Files written from PowerShell must be UTF-8 **without BOM**, or Godot can't parse them.

## Checking
Run the check after every room change and before committing:
```powershell
& $godot --headless --path . -s res://addons/room_tools/cli_check_rooms.gd
```
It prints every room scene with its errors and warnings, then whether each floor plan in the stage can be filled (the same backtracking rule as `FloorBuilder`), overlapping rooms in the stage and room scenes that were never placed. Exit code 1 means an error. In the editor the same checks are the dock's **Open room** (the edited scene, unsaved changes included) and **All + floors** buttons; double-click a line to jump to the node.

What it checks: base nodes present; size limits; at least one door spot; cover or props in a doorway; cover sticking into the walls; PlayerSpawn, props and placed enemies inside the walls and not in cover; fight rooms have valid spawns and spawn areas inside the walls; a nav bake per room where every door joins up and every spawn area is reachable; a warning when entering by some door leaves no spawn spot far enough away; boss rooms have a boss.

## When you change the room system
The checker mirrors runtime code: `Room` (entry point 28 px inside a door, `OBSTACLE_MARGIN`), `RoomNavigation` (bake), `FloorBuilder` (fit rule) and `Stage.build_floor()` (pools). It also runs `FloorGenerator` with `data/floors/floor_recipe.tres` 300 times and warns about door combinations that random floors run short of (most often fight rooms with 3 or 4 doors). Change `addons/room_tools/` along with them, and update this file and `PROJECT.md`.
