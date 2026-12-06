# Clockwork Bullet Hell: project map

Top-down bullet hell roguelite in Godot 4.7. Your health is a wristwatch and watch abilities cost HP ticks.
The design is in `docs/GDD.md` and the art spec is in `assets/README.md`.

## Basics
- Viewport is 640x360, pixel-perfect (integer scaling, nearest filter). The window opens at 1280x720.
- Every room and every entity is its own scene. Rooms are built in the editor, not in code.
- Gameplay numbers live in `.tres` files under `data/`, not in scripts.
- All art is PNGs in `assets/` (see `assets/README.md`). Nothing is drawn in code.
- Collision layers: 1 world, 2 player, 3 enemies, 4 player bullets, 5 enemy bullets.
- Input: WASD/arrows move, mouse aims, LMB shoots, Space/RMB dashes, Q uses the watch, R restarts.

## How a stage plays
`scenes/stages/stage.tscn` is the main scene. It plays `data/stages/stage_1.tres` in this order: the start room, then the combat rooms in order, then the boss room.
The player and HUD belong to the stage, so HP carries over between rooms. Each room has a locked exit door in the top wall. It opens when every node under `Enemies` has died, and walking through it fades to the next room. Clearing a room refills 1 tick. Beating the boss room shows "Stage clear".

## Where things are
| Path | What |
|---|---|
| `scenes/stages/`, `scripts/stages/` | `Stage` (loads rooms, fades, refills) and `StageData` (room list). |
| `scenes/rooms/` | `room_base.tscn` (floor, walls, `Door`, `PlayerSpawn`, `Obstacles`, `Enemies`), `start_room`, `room_01..03`, `boss_room`, plus `door.tscn` and `pillar.tscn`. |
| `scripts/rooms/` | `Room` (counts enemies, opens the door) and `Door`. |
| `scenes/bosses/`, `scripts/bosses/` | `Boss` (multi-phase), `BossData` and `BossPhase`. First boss: The Mainspring. |
| `scenes/enemies/`, `scripts/enemies/` | `Enemy` (Cog Turret), `EnemyData`, `AttackData`, and `BulletEmitter` (ring, spiral, fan). |
| `scenes/player/`, `scripts/player/` | Player (move, aim, dash), `PlayerStats`, `WatchSlot` (spends ticks on the watch). |
| `scenes/guns/`, `scripts/guns/` | `Gun` node and `GunData` resource. |
| `scenes/bullets/`, `scripts/bullets/` | `Bullet`. Bullets are in group `enemy_bullets` or `player_bullets`. |
| `scenes/watches/`, `scripts/watches/` | `WatchData`, the `WatchAbility` base, and the Pocket Bellows blast. |
| `scripts/components/health.gd` | `Health`: HP in ticks, i-frames, and `spend()`, which never takes the last tick. |
| `ui/hud/` | HUD: wristwatch health, room counter, boss bar, messages (scenes and scripts together). |
| `data/` | `.tres` files: `player/`, `guns/`, `enemies/`, `bosses/`, `watches/`, `stages/`. |
| `assets/` | Placeholder PNGs plus `README.md` (sizes, pivots). |

## Adding things
- **Room:** in the editor, create a New Inherited Scene from `scenes/rooms/room_base.tscn`. Add enemies under `Enemies` and pillars under `Obstacles`, then add the room to `rooms` in `data/stages/stage_1.tres`.
- **Enemy:** a new `EnemyData` `.tres` with its `AttackData`, a scene in `scenes/enemies/`, and art at `assets/sprites/enemies/<name>.png`.
- **Boss:** a new `BossData` `.tres` with one `BossPhase` per phase. Each phase has its own `AttackData` and a `start_fraction` saying at what share of HP it begins. Also add a scene in `scenes/bosses/` and art at `assets/sprites/bosses/<name>.png`.
- **Watch:** a new `WatchData` `.tres` in `data/watches/`, plus an ability scene whose root extends `WatchAbility`.

## Status (Dec 2026)
- Done: player movement, shooting and dash, the wristwatch HP bar, the Pocket Bellows watch, the Cog Turret enemy, room flow with locked doors (start room, 3 combat rooms, boss room), and the first boss, The Mainspring, with 3 phases that get faster.
- Next: the second and third watches, then the run loop (death screen, boss picked at random from a roster), then a second enemy type.
