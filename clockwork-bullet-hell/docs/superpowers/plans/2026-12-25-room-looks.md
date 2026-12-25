# Room looks, step 1 (gear room) Implementation Plan

> **For agentic workers:** built natively in one session (Yasin said "start"). Steps use checkbox syntax.

**Goal:** Room 03 becomes the gear room, looks only, for Yasin to play before the other rooms.

**Architecture:** Decoration PNGs as placed `Sprite2D`s under a new `Decor` node in the room scene, like the workshop. The room checker guards the rules.

**Spec:** docs/superpowers/specs/2026-12-25-room-looks-design.md

## Global Constraints
- No collision, no scripts, no change to walls, cover, doors, spawns or hazards.
- Palette colours only, never the reserved bullet colours.
- Floor pieces `z_index` -8, wall pieces -4 (floor -10, water -6, hazards and wall tiles -5).

## Review Focus
- A closed top door spot may show the secret crack: no decoration within the gap.
- Bullets, pickups and enemies stay readable on the grates.

### Task 1: Decoration rules in the room checker
**Files:** `addons/room_tools/room_checker.gd` (`_check_decor() -> void`, called from `check`)
- [x] Throwaway test on room 03 with bad `Decor` children: expects one ERROR each for a body, a sprite over the top door spot, one outside the room, and one with `z_index` 0 or more; none for a good sprite
- [x] Fails first, then implement, then passes; all other rooms report the same as before

### Task 2: Gear room art
**Files:** `assets/sprites/decor/gear_room/*.png`, `assets/README.md`
- [x] `floor_grate` 288x160, `floor_grate_small` 96x80, `tower_movement` 144x46, `wall_wheels` 80x44, `loose_dial` 40x40, `weights` 32x46, `oil_stain` 40x20, `chain` 56x14
- [x] Every pixel in the palette, none reserved

### Task 3: Place them in room 03
**Files:** `scenes/rooms/room_03.tscn`, `PROJECT.md`, `ROADMAP.md`
- [x] The three pillars rise through the three grates like shafts; wall pieces left and right of the top door
- [x] Room checker, smoke run, screenshots of the room and of a fight
