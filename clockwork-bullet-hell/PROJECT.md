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

## Where things are
| Path | What |
|---|---|
| `scenes/rooms/test_room.tscn` | Main scene: the test arena (walls, player, 2 enemies, HUD). |
| `scenes/player/`, `scripts/player/` | Player (move, aim, dash), `PlayerStats`, `WatchSlot` (spends ticks on the watch). |
| `scenes/guns/`, `scripts/guns/` | `Gun` node and `GunData` resource. |
| `scenes/enemies/`, `scripts/enemies/` | `Enemy` (Cog Turret), `EnemyData`, `BulletEmitter` (ring, spiral, fan). |
| `scenes/bullets/`, `scripts/bullets/` | `Bullet`. Enemy bullets are in group `enemy_bullets`. |
| `scenes/watches/`, `scripts/watches/` | `WatchData`, `WatchAbility` base, Pocket Bellows blast. |
| `scripts/components/health.gd` | `Health`: HP in ticks, i-frames, `spend()` never takes the last tick. |
| `scripts/rooms/` | Room logic: counts enemies, refills 1 tick on clear. |
| `ui/hud/` | HUD and wristwatch health bar (scenes and scripts together). |
| `data/` | `.tres` files: `player/`, `guns/`, `enemies/`, `watches/`. |
| `assets/` | Placeholder PNGs plus `README.md` (sizes, pivots). |

## Adding things
- **Watch:** a new `WatchData` `.tres` in `data/watches/`, plus an ability scene whose root extends `WatchAbility`.
- **Enemy:** a new `EnemyData` `.tres` and a scene in `scenes/enemies/`, with art at `assets/sprites/enemies/<name>.png`.
- **Room:** a new scene in `scenes/rooms/`. Put enemies under its `Enemies` node.

## Status (Dec 2026)
- Done: the January milestone base. That is player movement, shooting and dash, the wristwatch HP bar, one test room, the Cog Turret enemy and the Pocket Bellows watch.
- Next (Feb): a chain of rooms with door locking, a second enemy type, more watches.
