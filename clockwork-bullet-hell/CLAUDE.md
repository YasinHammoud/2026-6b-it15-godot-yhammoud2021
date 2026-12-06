# Clockwork Bullet Hell: conventions

Godot 4.7 project. Design lives in `docs/GDD.md`; read it before adding features. Keep replies and diffs small.

## Layout
- `scenes/` one `.tscn` per entity (player, enemy, bullet, room, boss). Subfolders by type.
- `scripts/` GDScript, mirrors `scenes/` (e.g. `scenes/player/player.tscn` ↔ `scripts/player/player.gd`).
- `data/` custom `Resource` files (`.tres`): bosses, watches, guns, enemies. Gameplay numbers live here, not in code.
- `ui/` HUD (wristwatch health) and menus.
- `assets/` sprites, audio, fonts. Pixel art, nearest filter, 640x360 base resolution.

## Art
- Yasin draws all final art. Every visual must be a `Sprite2D` / `AnimatedSprite2D` / `TextureRect` showing a PNG from `assets/`, so art is swapped by overwriting a file.
- Never draw game art in code (`_draw`, `Polygon2D`). One predictable path per entity, e.g. `assets/sprites/enemies/<enemy>.png`.
- When adding or changing an art file, update the table in `assets/README.md` (size, pivot, which way it should face).

## Code rules
- Scene per entity, composed in the editor; avoid building whole levels in code.
- Data driven: a new boss or watch should mostly be a new `.tres` plus a small script, not edits to core code.
- Small files (aim < 150 lines). Static typing (`var hp: int`). snake_case files, PascalCase `class_name`.
- Communicate with signals; no deep `get_parent()` chains. Use autoloads sparingly (e.g. `RunState`).
- Collision layers: 1 world, 2 player, 3 enemies, 4 player bullets, 5 enemy bullets.

## Git
- Conventional commits: `feat:`, `fix:`, `refactor:`, `docs:`, `chore:`. One topic per commit.
- Do not touch other top-level folders (school tasks, old prototype).
