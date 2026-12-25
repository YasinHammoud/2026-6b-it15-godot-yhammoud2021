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
- **Boss**: the boss scene from `scenes/bosses/` placed under `Enemies`, `map_icon` = `icon_boss.png`, plus `Props/Lift` (`escapement_stair.tscn`, the gear stair, against the top wall beside the top door) and `Props/BossReward`. Copy them from `davinci_room.tscn`.
- **Stage 2 rooms** (`siege_*`): set `tileset` on `Walls` to `scenes/rooms/room_tileset_siege.tres` (pillars and walls under `Obstacles` follow). Their spawn rules may use stage 2 enemies and only the guests in `data/stages/stage_2_enemies.tres` (Ballista, Steam Mortar, Wind-up Soldier); others are skipped at runtime.
- **Stage 3 rooms** (`castle_*`): `tileset` = `scenes/rooms/room_tileset_castle.tres`. Water basins (`water_channel.tscn`, `size` in whole tiles, at least 32x32) go under `Obstacles`; they block walking but not shots, so leave crossings of 48 px or more. Basins have a rim on every side, so don't join two into an L.
- A room only shows up in runs once it is placed in its stage (`scenes/stages/stage.tscn` for stage 1, `stage_2.tscn` for stage 2) under its pool: `Rooms/Pool` (fight), `Rooms/Special` (treasure, with `Props/StoppedClock`), `Rooms/Surprise` (rest, bell, lender; set `surprise_id`), `Rooms/Secrets` (secret rooms: all four door spots, a chest with `page_chance` 1, no title), `Rooms/Shops` (shop), `Rooms/BossRooms` (boss). Rooms in a pool sit 1200 px apart along x. `Rooms/StartRoom` is the only start room.

## Clock-room hazards
- Hazards are placed instances under the room's `Hazards` node (not `Obstacles`, so the nav bake ignores them): `scenes/hazards/steam_vent.tscn` and `pendulum.tscn`. Their timing comes from the `TowerClock` autoload (0.6 s steps); it is a hidden hazard timer, **never music or BPM sync**.
- Numbers are exports on the instance: `every_n_beats`, `beat_offset`, `active_beats` (0.6 for a pendulum crossing a corridor), `player_damage`, `enemy_damage`, `danger_radius`; pendulums add `swing_degrees`, `arm_length`, `opposite`.
- Put hazards in **narrow places** (corridors 48-64 px, lanes, gaps in a divider wall) where they block the way; a hazard in open floor is just avoided. Pendulums in one room keep the **same** `every_n_beats` and `beat_offset` and differ only by `opposite` (the checker warns otherwise). Several vents in a lane fire one after another via `beat_offset`.
- Never on a door space, PlayerSpawn or spawn area, and there must always be a moment when the way through is safe. Hazards are not in the dock's build palette yet: copy the ext_resource + node pattern from `room_12.tscn` (pendulums) or `room_13.tscn` (vents).

## Designing a good room
- One screen is 640x368 of room (the camera clamps to the walls). Rooms up to 1152x784 scroll: give big rooms a shape (lanes, chambers, a divider) instead of an empty hall.
- Cover is for breaking lines of fire, not for hiding forever: 2-6 pieces, gaps of at least 48 px so the player can dash through, nothing that makes a dead-end pocket the player can be trapped in.
- Keep spawn areas away from the doors (the checker warns) and from cover edges; ranged enemies want long sightlines, chasers want a short path. Match the room's `SpawnRule`s to its shape (snipers in long rooms, hoppers in small ones).
- Each room should have one idea (bunker, lanes, pillar field, corridor of pendulums). Give it a `title` only when the idea is worth announcing.
- Door spots: a new room is most useful if it has a door combination the checker says random floors run short of (often fight rooms with 3-4 doors). See the floor-maker skill.
- **Decorations** (looks only) are `Sprite2D`s under a room's `Decor` node, from `assets/sprites/decor/<look>/`: no collision, floor pieces flat at `z_index` -8, wall pieces in the top wall at -4, never over a door spot (closed ones can show the secret crack). The checker enforces this. Which room gets which look, and which stay basic: `docs/superpowers/specs/2026-12-25-room-looks-design.md`.
- Room art (tiles, pillars, props) follows the pixel-art skill; floor details go on `Floor/Decor`, never on the repainted layers.

## Finding Godot
In a cloud container Godot can be downloaded (github.com is allowed): `curl -sL -o g.zip https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_linux.x86_64.zip`, unzip, run `--headless --import` once. Scripts run with `-s` can't use autoloads by name; test gameplay through a temporary scene instead. School PC: `$godot = 'C:\Program Files\Godot\Godot_console.exe'` (4.7.2; git push works there). Home PC: `Godot_v4.7.2-stable_win64_console.exe`; find it with `Get-ChildItem -Path $HOME -Recurse -Filter "Godot_v4*_console.exe" -ErrorAction SilentlyContinue | Select -First 1` and set `$godot` to its path. In a cloud session, edit the `.tscn`/`.tres` files carefully by hand (copy patterns from existing rooms) and ask Yasin to run the checker, or run it through a Remote Control session on his PC.

## Making a room
In the editor (what Yasin uses): the **Rooms** dock (top right). Fill in name, kind, width, height, door spots (and the spawns template, boss or title), keep "Place in stage.tscn" ticked, press **Create room**. It writes the scene (and a copy of the spawns `.tres` for fight rooms), places it in the stage pool, opens it and checks it. Then add cover with the dock's **Build in open room** part (pick a piece, click the live map; it lands under `Obstacles` and the room is re-checked) and move the spawn area by hand.

Headless (what Claude uses), from `clockwork-bullet-hell/`:
```powershell
& $godot --headless --path . -s res://addons/room_tools/cli_new_room.gd -- --name room_11 --kind fight --size 896x512 --doors top,left,right --spawns room_03_spawns.tres
& $godot --headless --path . --import
```
`--kind` is fight, treasure, rest, special, shop or boss (`--boss mainspring.tscn`); `--title "TEXT"` for non-fight rooms; `--stage 2` for a stage 2 room (placed in `stage_2.tscn`, siege tiles); `--no-stage` to skip placing it. Then edit the new `.tscn` in place to add cover under `Obstacles` (copy the ext_resource + node pattern from another room) and tune the new `data/rooms/<name>_spawns.tres`. `$godot` is the Godot console exe (see "Finding Godot"). Files written from PowerShell must be UTF-8 **without BOM**, or Godot can't parse them.

## Checking
Run the check after every room change and before committing:
```powershell
& $godot --headless --path . -s res://addons/room_tools/cli_check_rooms.gd
```
It prints every room scene with its errors and warnings, then whether each floor plan in the stage can be filled (the same backtracking rule as `FloorBuilder`), overlapping rooms in the stage and room scenes that were never placed. Exit code 1 means an error. In the editor the same checks are the dock's **Open room** (the edited scene, unsaved changes included) and **All + floors** buttons; double-click a line to jump to the node.

What it checks: base nodes present; size limits; at least one door spot; cover or props in a doorway; cover sticking into the walls; PlayerSpawn, props and placed enemies inside the walls and not in cover (a boss whose collision mask leaves out water, like the Musical Boat, may sit on a `WaterChannel`); fight rooms have valid spawns and spawn areas inside the walls; a nav bake per room where every door joins up and every spawn area is reachable; a warning when entering by some door leaves no spawn spot far enough away; boss rooms have a boss.

## When you change the room system
The checker mirrors runtime code: `Room` (entry point 28 px inside a door, `OBSTACLE_MARGIN`), `RoomNavigation` (bake), `FloorBuilder` (fit rule) and `Stage.build_floor()` (pools). It also runs `FloorGenerator` with `data/floors/floor_recipe.tres` 300 times and warns about door combinations that random floors run short of (most often fight rooms with 3 or 4 doors). Change `addons/room_tools/` along with them, and update this file and `PROJECT.md`.
