# 12 New Fittings Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add the 12 fittings of the spec (data, pools, German, effects, tuned versions), found like the existing ones and graded.

**Architecture:** Each effect is a number on `FittingData`, read with `FittingSlots.best(&"name")` (0 = off), exactly like the current fittings. New behaviour lives in new small scripts, not in the already long `watch_slot.gd` / `gun.gd` / `bullet.gd` (only thin hooks there). Effect objects (bomb, lure, chain, shard) are `.tscn` scenes with PNG sprites, spawned from `PackedScene`.

**Tech Stack:** Godot 4.7.2, GDScript static typing, `.tres`, headless `-s` test scripts in the scratchpad.

**Spec:** `docs/superpowers/specs/2026-12-21-new-fittings-design.md` (the table there holds names, effects, tuned effects and grades verbatim).

## Global Constraints

- Ids / files: `petard`, `rewind_spring`, `ticking_lure`, `coin_escapement`, `remontoire`, `mantlet`, `brass_hoard`, `close_gear`, `fletched_rounds`, `chain_drive`, `shrapnel_wheel`, `orbit_cam`. Base `data/fittings/<id>.tres`, tuned `data/fittings/tuned/<id>.tres`, icon `assets/ui/fittings/<id>_icon.png` (drawn by a separate art job).
- `min_stage = 2` on petard, mantlet, fletched_rounds (and their tuned); others 1.
- Grades per the spec table. Tuned versions carry the same grade.
- Field names and starting values (all in `.tres`; tuned value in brackets):
  - Balance: `petard_damage` 6, `petard_fuse` 1.0, `petard_radius` 56.0, `petard_clears` 0 [1]; `rewind_rate` 2.0 (fire-rate multiplier for the refilled magazine), `rewind_pierce` 0 [1]; `lure_time` 2.0 [3.0]; `coin_radius` 80.0 [120.0], `coin_max` 5.
  - Barrel: `idle_wind` 0.08 per s, `idle_delay` 2.0, `idle_still_mult` 1.0 [2.0]; `cover_wind` 0.05, `cover_radius` 48.0, `cover_ammo` 0 [1]; `cog_wind_bonus` 0.01 per cog, `cog_wind_cap` 0.5, `cog_pickup_wind` 0.0 [0.02]; `close_kill_wind` 0.25, `close_range` 64.0, `close_kill_ammo` 0 [2].
  - Gear Train: `kill_hops` 1 [2]; `chain_damage` 1, `chain_window` 0.3, `chain_blocks` 0 [1]; `wall_shards` 3 [5]; `orbit_laps` 1 [2].
- Siege fittings never dealt when `stage < min_stage`: filter in `GradeTable.deal` candidates.
- Every new text (name, description, lore, tuned_text) has a natural German line in `translations/de.po` (not literal; see the file's style). English descriptions = the spec table's Effect / Tuned column. Lore lines: Remontoire "Winds itself a little, always.", Fletched Rounds "Feathered to fly through." (GDD); write the other 10 in the same short clockwork voice.
- Bosses ignore the Ticking Lure. Nothing may fight beside the player.
- Coin Escapement turns at most `coin_max` bullets into cogs per use.
- CLAUDE.md: files ~150 lines, no code-drawn art (`_draw`, `Polygon2D`, `Line2D` with no texture are not allowed: use sprites), scenes placed, numbers in `.tres`. UTF-8 no BOM. Commit explicit paths with GitHub Desktop's git. Smoke check before each commit.

## Review Focus

- Fitting dropped or swapped mid-fight: lingering timers (Remontoire idle, lure, petard, chain) must not crash or keep the effect.
- Watch lent to the Master's Watch copy (`WatchSlot.is_lent()`): winding fittings must not wind.
- Ticking Lure freed while enemies target it → `Enemy.foe()` falls back to the player, no null errors; boss scripts untouched.
- Orbit Cam / Shrapnel shards / hops must not wind the watch or recurse (a shard never makes shards, an orbiting shot never re-orbits).
- Paused game (`get_tree().paused`) / room change: petard and lure timers pause with the game.

---

### Task 1: Data, pools and texts

**Files:** `scripts/fittings/fitting_data.gd` (fields + `min_stage`), `scripts/fittings/grade_table.gd` (min_stage filter), 24 new `.tres`, the pool lists in `scenes/rooms/treasure_room.tscn`, `treasure_gauntlet.tscn`, `shop_room.tscn` (`fittings`), `bell_room.tscn`, and the 10 boss rooms (`boss_room`, `davinci_room`, `loose_gears_room`, `toolmaker_room`, `siege_*` ×3, `castle_*` ×3), `translations/de.po`.

**Interfaces:** Produces every field of Global Constraints on `FittingData` (export groups by slot), `@export var min_stage: int = 1`. Icons: point `icon` at `assets/ui/fittings/<id>_icon.png` (they exist once the art job commits; if not yet, leave `icon` empty and note it).

- [ ] **Step 1: Failing test** `new_fittings_data_test.gd`: each of the 24 `.tres` loads, has the slot/grade/min_stage/tuned link and non-empty texts; every new text key exists in `de.po` with a non-empty msgstr; `GradeTable.deal` on a pool of only the 3 siege fittings at stage 1 returns `[]`, at stage 2 returns 2; treasure_room / shop / bell / each boss room pool contains all 12.
- [ ] **Step 2:** Run, see it fail.
- [ ] **Step 3:** Implement (effects stay unwired; numbers only).
- [ ] **Step 4:** Test passes; re-run `grade_test.gd` (Task 1 of the grades plan) and smoke.
- [ ] **Step 5:** Commit `feat: data, pools and texts for 12 new fittings`.

### Task 2: Barrel effects (Remontoire, Mantlet, Brass Hoard, Close Gear)

**Files:** Create `scripts/fittings/wind_fittings.gd` (Node, child of the player's WatchSlot, placed in `scenes/player/player.tscn`). Modify `watch_slot.gd` (public `wind_share(amount: float) -> void` wrapping `_wind_by`; Brass Hoard multiplier inside `_wind_by`), `bullet.gd` (enemy bullet hitting world → `get_tree().call_group(&"cover_watch", &"enemy_bullet_hit_wall", hit.position)`, same pattern as SecretCrack), gun (a `fired` signal if none exists).

**Interfaces:** Consumes Task 1 fields. `WindFittings` joins group `cover_watch`, listens to gun fired, Room/enemy death (with position), cog pickups.

- [ ] **Step 1: Failing test** `barrel_test.gd` (arena or a stage scene with the player, fit each fitting via `player.fittings.fit()`): Remontoire: no shot for 2.5 s in a fight → wind rose by ≈0.04 (±0.01); shooting resets; tuned standing still ≈ double. Mantlet: emit wall hit 30 px away → +0.05, 100 px away → +0; tuned +1 ammo. Brass Hoard: 30 cogs → a 0.1 wind gain becomes 0.13; 100 cogs → 0.15 (cap). Close Gear: kill at 40 px → +0.25, at 120 px → 0; tuned +2 ammo. Lent watch: none of these wind.
- [ ] **Step 2-4:** Fail, implement, pass + smoke.
- [ ] **Step 5:** Commit `feat: barrel effects for the new fittings`.

### Task 3: Gear Train effects (Fletched Rounds, Chain Drive, Shrapnel Wheel, Orbit Cam)

**Files:** Extend `scripts/bullets/bullet_tricks.gd` or create `scripts/bullets/shot_tricks.gd` if it would pass ~150 lines; `gun.gd` (copy the numbers onto shots in `_update_gun` / shot setup); create `scenes/bullets/chain_link.tscn` + `scripts/bullets/chain_link.gd` (sprite segment between two shots, Area2D hurting enemies `chain_damage` every 0.2 s, tuned frees enemy bullets it touches), `scenes/bullets/shard.tscn` (small player bullet, half damage, never makes shards, doesn't wind). Sprites from the art job: `assets/sprites/effects/chain_link.png`, `assets/sprites/bullets/shard.png`.

- [ ] **Step 1: Failing test** `gear_train_test.gd`: Fletched: a shot killing enemy A turns toward enemy B (velocity points at B within 10°) and hits it; tuned reaches C; never hops when no enemy within 160 px. Shrapnel: wall hit → 3 shards (tuned 5), shards hitting a wall make none. Orbit Cam: a shot that expires or hits a wall circles the player (distance 20-40 px) for one lap, frees itself after blocking one enemy bullet; tuned 2 laps. Chain: two shots within 0.3 s → one chain node between them that damages an enemy placed on the line; tuned chain removes an enemy bullet on the line. Shards / orbits / chain damage don't call `GameState.report_damage`.
- [ ] **Step 2-4:** Fail, implement, pass + smoke.
- [ ] **Step 5:** Commit `feat: gear train effects for the new fittings`.

### Task 4: Balance effects (Petard, Rewind Spring, Ticking Lure, Coin Escapement)

**Files:** Create `scripts/fittings/use_fittings.gd` (static helpers called from `WatchSlot._use_fittings`, keeps watch_slot short); `scenes/fittings/petard.tscn` + script (fuse timer paused with game, blast damages enemies in radius, Fx burst + existing explosion sound, tuned frees enemy bullets in radius); `scenes/fittings/ticking_lure.tscn` + script (group `lures`, ticking sound, frees after `lure_time`); `Enemy.foe()` returns the nearest live lure before the player (not in boss scripts); gun: `add_ammo()` full + fire-rate multiplier until that magazine is empty, tuned pierce. Coin Escapement: up to `coin_max` enemy bullets within `coin_radius` freed, each spawns the existing cog pickup scene. Sprites from the art job: `assets/sprites/effects/petard.png`, `assets/sprites/effects/ticking_lure.png`.

- [ ] **Step 1: Failing test** `balance_test.gd`: Petard: use → bomb at player position, after 1.0 s an enemy 40 px away loses 6 HP, one 80 px away none; tuned removes an enemy bullet 40 px away. Rewind: magazine full after use, shot interval halved until empty, then normal; tuned shots pierce. Lure: an Enemy's `foe()` is the lure for 2 s (tuned 3 s), then the player; a Boss still targets the player. Coin: 8 enemy bullets within 80 px → 5 freed, 5 cogs spawned.
- [ ] **Step 2-4:** Fail, implement, pass + smoke.
- [ ] **Step 5:** Commit `feat: balance effects for the new fittings`.

### Task 5: Docs

- [ ] `PROJECT.md` (new scripts/scenes, fields), `ROADMAP.md` (tick the 12-fittings item and the old "Stage 2 fittings" line; add `- [ ] Yasin plays the 12 new fittings: tuned effects, grades, numbers`), `assets/README.md` (effect sprites if the art job hasn't). Commit `docs: 12 new fittings`.
