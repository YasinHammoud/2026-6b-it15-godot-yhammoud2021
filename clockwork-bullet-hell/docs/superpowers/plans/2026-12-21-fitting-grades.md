# Hidden Fitting Grades Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Every randomly offered fitting has a hidden grade D-S that sets floor odds, fair pick-of-2 offers, shop price and boss rewards.

**Architecture:** `FittingData` gets a `grade`. One `GradeTable` resource (`data/fittings/grade_table.tres`) holds all numbers and does the dealing as pure functions taking a `RandomNumberGenerator`. `FittingOffer` and `ShopPedestal` call it instead of `shuffle()` / `pick_random()`; rooms keep their placed `pool` lists.

**Tech Stack:** Godot 4.7.2, GDScript (static typing), `.tres` data, headless `-s` SceneTree test scripts in the session scratchpad (no test framework in the repo).

**Spec:** `docs/superpowers/specs/2026-12-21-fitting-grades-design.md`

## Global Constraints

- Grades: D, C, B, A, S. Never shown to the player (no letter, colour or text).
- Floor odds (D/C/B/A/S): floor 1 = 30/30/22/13/5, floor 2 = 20/25/25/20/10, floor 3 = 10/20/30/25/15. Floor = `GameState.stage_number` clamped to 1..3.
- Prices: D 8, C 10, B 12, A 16, S 22 cogs.
- Boss reward: 20% chance the boss's own fitting is one of the two; otherwise two fittings of grade B or higher.
- Pick-of-2 choices at most one grade apart. Rolled grade empty → nearest grade that has a usable fitting.
- First grades: Grasshopper Lever C, Windlass Ratchet C, Strike Hammer B, Crown Wheel B, Cannon Differential B, Fusee A. Builder's call (bell prize rolls them too, so they need one; tell Yasin): Thirteenth Bell A, Tiller Latch A, Grace Note B, Feather Vane B, Pommel Weight B, Paddle Wheel B.
- Time lender is not graded (keeps dealing his six as now).
- CLAUDE.md rules: files under ~150 lines, numbers in `.tres`, no code-built scenes; write `.tres`/`.tscn` as UTF-8 without BOM, keep CRLF; commit with explicit paths; git = GitHub Desktop's `git.exe` (not on PATH).
- No new player-facing text, so no `translations/de.po` change.

## Review Focus

- Brass watch (no Gear Train slot): `usable()` shrinks the pool; the fair window may hold nothing → second pick falls back to the nearest remaining grade, offer still shows 2 if 2 exist.
- Boss's own fitting not usable on the worn watch (Feather Vane, Tiller Latch, Pommel Weight are Gear Train) → never offered, the 20% roll is skipped.
- Bell prize with `skip_worn` when most fittings are worn → pool of 0 or 1 → offer deals what exists, no crash.
- `stage_number` 4+ or the dev test arena → clamped, uses floor 3 / floor 1 row.
- A floor row with all-zero weights in the `.tres` → uniform roll instead of crash.

---

### Task 1: GradeTable and grades on fittings

**Files:**
- Modify: `scripts/fittings/fitting_data.gd` (enum + export)
- Create: `scripts/fittings/grade_table.gd`
- Create: `data/fittings/grade_table.tres`
- Modify: the 12 `data/fittings/*.tres` named in Global Constraints (add `grade = N`)
- Test: `<scratchpad>/grade_test.gd` (run with `-s`, not committed)

**Interfaces:**
- Produces:
  - `FittingData.Grade { D, C, B, A, S }` (0..4); `@export var grade: Grade = Grade.C`
  - `class_name GradeTable extends Resource`, `const PATH := "res://data/fittings/grade_table.tres"`, `static func shared() -> GradeTable`
  - `@export var floor_odds: Array[PackedFloat32Array]` (3 rows of 5), `@export var prices: PackedInt32Array`, `@export var boss_chance: float = 0.2`
  - `func floor_row(stage: int) -> PackedFloat32Array` (clamps 1..3)
  - `func roll_grade(stage: int, lo: int, hi: int, rng: RandomNumberGenerator) -> int` — weighted roll among grades lo..hi; all-zero weights → uniform
  - `func price(grade: int) -> int`
  - `func deal(pool: Array[FittingData], count: int, stage: int, min_grade: int, rng: RandomNumberGenerator, first: FittingData = null) -> Array[FittingData]`

- [ ] **Step 1: Write the failing test** `grade_test.gd` (SceneTree `_initialize`, untyped vars, load scripts by path, fixed `rng.seed = 7`). Assertions:
  - `roll_grade(1, 0, 4, rng)` over 20000 rolls: share of each grade within ±0.02 of 0.30/0.30/0.22/0.13/0.05; same for stage 3 vs 0.10/0.20/0.30/0.25/0.15; stage 9 equals stage 3 row; stage 0 equals stage 1 row.
  - `roll_grade` with an all-zero row returns values in lo..hi without error.
  - `price(0..4)` == 8, 10, 12, 16, 22.
  - `deal` on the six pool fittings (real `.tres`), 2000 deals of count 2: always 2 distinct, `abs(a.grade - b.grade) <= 1`.
  - `deal` with min_grade B: never returns Grasshopper Lever or Windlass Ratchet.
  - `deal` on a pool of only [Grasshopper Lever (C), Fusee (A)], count 2: returns both (fallback when the window is empty).
  - `deal` on an empty pool returns `[]`; count 2 on a pool of 1 returns 1.
  - `deal(..., first = feather_vane)`: result[0] is Feather Vane, result[1] within one grade of B.
  - Each of the 12 `.tres` has the grade from Global Constraints.
  Print `PASS`/`FAIL <name>` per check, `quit(1)` on any fail.

- [ ] **Step 2: Run it to verify it fails**

Run: `& $godot --headless --path . -s "<scratchpad>\grade_test.gd"` (start via `Start-Process` with a 60 s timeout, `$env:APPDATA` pointed at the scratchpad)
Expected: fails (GradeTable missing).

- [ ] **Step 3: Implement** the enum/export, `grade_table.gd` and `grade_table.tres` with the Global Constraints values, and `grade = N` in the 12 fitting `.tres` files. `deal` algorithm:

```
candidates = pool without nulls; if any has grade >= min_grade, drop those below it
picked = [first] if first else []
while picked.size() < count and candidates (minus picked) not empty:
    lo, hi = min_grade, S
    if picked: lo = max(lo, picked[0].grade - 1); hi = picked[0].grade + 1
    g = roll_grade(stage, lo, hi, rng)
    group = remaining candidates whose grade is nearest to g (ties: either, rng picks)
    picked.append(group[rng.randi() % group.size()])
return picked
```

(Nearest-to-g naturally gives the window fallback: if nothing within one grade is left, the closest remaining grade is taken.)

- [ ] **Step 4: Run the test, all PASS.**

- [ ] **Step 5: Commit** `feat: hidden fitting grades and grade table` with explicit paths.

### Task 2: Offers, shop and boss rewards use the grades

**Files:**
- Modify: `scripts/rooms/fitting_offer.gd`, `scripts/rooms/shop_pedestal.gd`
- Modify scenes: the 10 boss rooms (`boss_room`, `davinci_room`, `loose_gears_room`, `toolmaker_room`, `siege_ornithopter_room`, `siege_crossbow_room`, `siege_knight_room`, `castle_elephant_room`, `castle_boat_room`, `castle_river_room`), `time_lender.tscn`
- Test: `<scratchpad>/offer_test.gd`

**Interfaces:**
- Consumes: `GradeTable.shared()`, `deal`, `price`, `boss_chance`, `FittingData.Grade` from Task 1.
- Produces on `FittingOffer`: `@export var min_grade: FittingData.Grade = FittingData.Grade.D`, `@export var boss_fitting: FittingData`, `@export var graded: bool = true`.

- [ ] **Step 1: Write the failing test** `offer_test.gd`: set `GameState.stage_number`, instance each scene (no tree play needed beyond `_ready`/`open()`; add to root), read the pickups' `fitting`. With the selected watch forced to a Silver watch, then a Brass watch:
  - `treasure_room.tscn` ×500: 2 fittings, distinct, ≤1 grade apart; on stage 1, Fusee (A) appears in fewer offers than on stage 3.
  - `siege_ornithopter_room.tscn` (after `open()`) ×1000, Silver: Feather Vane present in 17%-23% of offers; its partner is B or A; offers without it contain no grade below B. Brass: Feather Vane never appears.
  - `boss_room.tscn` ×300: no grade below B.
  - `time_lender.tscn`: still deals from its six, `graded == false`.
  - `shop_room.tscn` ×200: the fitting pedestal's `price == GradeTable.shared().price(fitting.grade)`.
  - `bell_room.tscn` with 11 of 12 worn: offer has 1 pickup, no error.

- [ ] **Step 2: Run, verify it fails** (no `boss_fitting` property; prices all 12).

- [ ] **Step 3: Implement.**
  - `FittingOffer._deal(picks)`: if `graded`, build one `RandomNumberGenerator` seeded with `randi()` (keeps the global run seed path); `first` = `boss_fitting` when it is usable (`FittingSlots.usable([boss_fitting])` non-empty) and `rng.randf() < table.boss_chance`; else null. `picks = table.deal(picks, _pickups().size(), clampi(GameState.stage_number,1,3), min_grade, rng, first)`. If not `graded`, keep the current `shuffle()`.
  - `ShopPedestal._ready`: `_fitting = table.deal(FittingSlots.usable(fittings), 1, stage, Grade.D, rng)` first entry (or null), then `price = table.price(_fitting.grade)` when a fitting was picked.
  - Scenes: in the 6 boss rooms with an own fitting, remove it from `pool` and set `boss_fitting = ExtResource(<same id>)`; set `min_grade = 2` in all 10 boss rooms; set `graded = false` in `time_lender.tscn`. Edit the `.tscn` text in place, keep ext_resource ids.

- [ ] **Step 4: Run `offer_test.gd` and `grade_test.gd`, all PASS. Smoke: `--headless --path . --quit-after 900`, no errors.**

- [ ] **Step 5: Commit** `feat: offers, shop and boss rewards roll by grade`.

### Task 3: Docs

**Files:** `PROJECT.md`, `ROADMAP.md`

- [ ] **Step 1:** `PROJECT.md`: add `grade_table.gd` / `grade_table.tres` to the fittings section with one line on what they decide; note `min_grade`, `boss_fitting`, `graded` on FittingOffer.
- [ ] **Step 2:** `ROADMAP.md`: tick "Hidden fitting grades"; add `- [ ] Yasin plays the grades: floor odds, prices, 20% boss fitting, the builder's grades for the boss fittings`.
- [ ] **Step 3: Commit** `docs: fitting grades in PROJECT and ROADMAP`.
