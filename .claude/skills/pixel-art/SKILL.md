---
name: pixel-art
description: Make, redraw, animate or check art PNGs for Clockwork Bullet Hell (clockwork-bullet-hell/assets/). Use for any task that draws or changes a sprite, animation sheet, tile, prop, pickup, bullet, effect, UI or HUD image, imports art Yasin drew in Pixil, or asks whether art follows the palette and size rules. Enemy and room wiring is in the enemy-maker and room-maker skills.
---

# Pixel art in Clockwork Bullet Hell

The spec is `clockwork-bullet-hell/assets/README.md` (sizes, pivots, which scene uses which file). Read only the section for the asset you touch. Never read the PNGs themselves into context: look at them through `preview()` (below) when you must see one.

## Ground rules
- All art is PNG under `assets/`, shown by `Sprite2D`s placed in scenes. **Never draw art in code** (`_draw`, `Polygon2D`). Generating a PNG offline with a Python script is fine; the script is throwaway (keep it in `/tmp`), only the PNG is committed.
- Swap by **overwriting the same file name**, so no scene changes are needed. Never overwrite Yasin's own drawings (`player/player.png`, `guns/brass_pistol.png`, `scale_test/`, anything he sends): put a new version next to it (e.g. `player_sheet.png`) and point the scene there.
- Viewport 640x360, shown at scale 1, nearest filter. Sizes from the README size table: tiles 16, player 32 canvas (figure ~16x26), small enemy 20-24, medium 24-32, big 32-48, boss 64-128, enemy bullet 8-12, player bullet 6-10, pickups 12-16, props 24-32. Hitboxes are separate and smaller.
- Every new or changed file gets its row in `assets/README.md` (size, frames, pivot, used by) in the same commit.

## Palette (Yasin's rule, 12-17)
- About **90% of every image uses the palette** in `assets/palette/` (`palette.hex`, `palette.gpl`, `palette_swatch.png`), or colours very close to it. Use the keys in `pixel.py` (`PALETTE`).
- If a colour is truly missing (a new material, a needed mid-tone), **extend the palette** instead of sprinkling one-off colours: add it to the matching row in `palette.gpl` and `palette.hex` (each row has free slots), to `PALETTE` in `pixel.py`, and regenerate `palette_swatch.png`. Mention it to Yasin.
- **Reserved:** the red/orange row and the blue rows are only for bullets (and bullet-like watch effects), so bullets always pop. Never on characters, floors, walls or props.

## Style
- **Theme:** clockwork + Renaissance mechanical inventions (Da Vinci): brass, oiled wood, iron rivets, leather, cloth, ivory clock faces, parchment, gear teeth, springs, keys, bellows. Not pure steampunk (no top hats, goggles, Victorian pipes everywhere).
- **Readable at 1x:** silhouette first; a 1 px dark exterior outline (`O` 000000, or `u`/`K` on brown things); 3 tones per material (shadow, base, light) plus a rare `W` shine pixel; light from the top-left. No pillow shading, no anti-aliasing, no dithering at small sizes, no half-transparent pixels except shadows and effects.
- **Warm lighting:** highlights lean warm (brass light, ivory), shadows lean to umber/velvet, not grey. Enemies need a body colour that stands out from the brown floor (steel, ivory, velvet, olive accents).
- **Juice comes from animation:** anticipation frames before attacks, squash and stretch, a 1-2 px bob in idle, a flash or recoil on hit, smoke/sparks/cog debris as effect PNGs.
- **Originality:** references Yasin sends are for mood, shading and lighting only. Never copy designs from Enter the Gungeon or any other game (no living bullets or shells, no copied tiles, characters or layouts).

## Animation sheets
- **One sheet per entity**, rows = animations, columns = frames, no padding, each frame the full canvas from the size table. Row 0 `idle`, row 1 `walk`, then `shoot`, `hurt`, `death` as needed; 4 frames per row for now. The sheet keeps the entity's existing file name (`enemies/<id>.png`); only the player uses `player/player_sheet.png`.
- In the scene, `Body` stays a `Sprite2D` with `hframes`/`vframes` = columns/rows, and an `AnimationPlayer` named `Anim` on the root with an embedded `AnimationLibrary`: a discrete value track on `Body:frame` per animation, `idle` on autoplay. Timing: idle 0.3 s per frame, walk 0.12-0.14 s. `enemy.gd` plays `walk`/`idle` itself when `Anim` exists. Details per enemy: enemy-maker skill.
- Shadow under characters: a `Shadow` `Sprite2D` before `Body` at the feet, `assets/sprites/effects/shadow_small.png`, `self_modulate` alpha 0.4.
- Static things (tiles, props, pickups, UI) are single images unless the README says otherwise.

## Making art (Claude)
Make visuals look better: go for a polished, finished sprite rather than the simplest one that passes the check, within the palette, size and style rules above.

1. Read the README row and, if the asset exists, `preview()` the current one.
2. Write a throwaway script in `/tmp` using `pixel.py` (text grid to PNG, palette keys, `outline()`, `shift()` to make frames, `save_sheet()` which refuses reserved colours, `preview()`):
   ```python
   import sys; sys.path.insert(0, ".claude/skills/pixel-art")
   from pixel import *
   ```
   Draw frame 0 by hand as a grid, make the other frames by shifting parts (bob, legs, key), never by redrawing randomly. Bullets use reserved colours, so save them with `.save()` instead of `save_sheet()`.
3. Look at it: `preview(png, "/tmp/x.png")` and Read `/tmp/x.png` (8x on floor brown). Fix what doesn't read at 1x.
4. Check it (from the repo root):
   ```bash
   python .claude/skills/pixel-art/art_check.py check clockwork-bullet-hell/assets/sprites/enemies/<id>.png --frame 24x24
   ```
   It reports the palette share (error under 90%, close colours count), reserved colours outside `bullets/`, half-transparent pixels outside effects/shadows, and sheet columns/rows (= `hframes`/`vframes`) and empty frames.
5. Wire the scene if the frame count changed (enemy-maker / room-maker skills), update the README row, smoke check, commit.

## Art Yasin draws in Pixil
Pixil exports plain PNGs, so no plugin is needed. Ask him to draw at the size-table canvas, using the palette (import `palette.hex`), and export each animation as a horizontal spritesheet (frames left to right). Then stack the strips into one sheet, check it and put it in place:
```bash
python .claude/skills/pixel-art/art_check.py combine clockwork-bullet-hell/assets/sprites/enemies/<id>.png idle.png walk.png
```
His file wins over a generated one; only fix size or palette problems he agrees to.
