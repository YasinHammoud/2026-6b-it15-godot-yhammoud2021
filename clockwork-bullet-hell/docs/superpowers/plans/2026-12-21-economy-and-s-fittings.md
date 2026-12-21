# Economy and S Fittings Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Tighter shop and watch prices, and three game-changing S fittings that can't be tuned.

**Architecture:** Prices are data (shop room pedestals, `grade_table.tres`, `data/unlocks/*.tres`) plus a random S price in `GradeTable`. The S effects extend the existing Shrapnel (ShotTricks shards), Strike Hammer (`WatchSlot._echo`) and Fusee (`stored_uses`) code paths with new `.tres` numbers.

**Tech Stack:** Godot 4.7.2, GDScript static typing, `.tres`, headless `-s` scratch tests.

**Spec:** `docs/superpowers/specs/2026-12-21-economy-and-s-fittings-design.md`

## Global Constraints

- Shop: tick refill 10, Brass Shield 20, repair kit 28 (pedestal `price` in `scenes/rooms/shop_room.tscn`; stage 2/3 shops inherit it).
- Fitting prices in `grade_table.tres`: D 15, C 20, B 28, A 40; S random integer 80..110 inclusive, rolled with the deal's rng (`s_price_min = 80`, `s_price_max = 110`).
- Watch `cog_cost`: gearheart 250; drafting_watch, mainspring_heart, runaway_gear 550; gauntlet_watch, orrery, vitruvian_gyro 600; castle_chime, floodgate 650. masters_watch unchanged.
- Grades: shrapnel_wheel, strike_hammer, fusee = S (4); ticking_lure (+ tuned) = A (3).
- The three S fittings have `tuned = null`; delete `data/fittings/tuned/{shrapnel_wheel,strike_hammer,fusee}.tres` (check nothing else references them; codex/tune panel must cope).
- Shrapnel S: `shard_on_hit = 1` (shards also on enemy hits), `wall_shards = 3`, `shard_split_chance = 0.6`, `shard_generations = 3`, `shard_cap = 60` (live shards in the group never exceed it).
- Strike Hammer S: `echo_chance = 0.5`, `echo_max = 4` (first echo always as today, each further one at 50%, at most 4 echoes per use).
- Fusee S: `stored_uses = 2`; the HUD shows the stored count as a number next to the stored gauge (no words).
- New/changed descriptions in English with natural German in `translations/de.po` (old msgids that are no longer used may stay).
- CLAUDE.md rules; commit explicit paths with GitHub Desktop's git, message ends with "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>".

## Review Focus

- Shrapnel chain in a crowd: never more than 60 shards alive, no frame freeze, shards never wind the watch.
- Strike Hammer echo chain stops when the run ends, the watch is lent or swapped (existing `_echo` guards apply to every link).
- Fusee: dropping or swapping it while 2 uses are stored clamps wind to the new max (existing `_on_fittings_changed`), HUD number updates.
- Stopped clock with an S worn: the tune panel offers only the other fittings; with only S worn it behaves like "nothing to tune".
- Shop with an S fitting: price shown on the pedestal equals the rolled price and buying charges exactly that.

---

### Task 1: Prices

**Files:** `scenes/rooms/shop_room.tscn`, `data/fittings/grade_table.tres`, `scripts/fittings/grade_table.gd`, `scripts/rooms/shop_pedestal.gd`, `data/unlocks/*.tres` (9 watches).

**Interfaces:** Produces `GradeTable.price_for(grade: int, rng: RandomNumberGenerator) -> int` (S: `rng.randi_range(s_price_min, s_price_max)`, else `price(grade)`); `@export var s_price_min: int = 80`, `@export var s_price_max: int = 110`. ShopPedestal uses `price_for` with its deal rng.

- [ ] **Step 1: Failing test** `prices_test.gd`: `price_for(0..3)` == 15, 20, 28, 40; `price_for(4)` over 500 rolls always in 80..110 with both ends seen; shop_room pedestals: tick 10, shield 20, kit 28; a shop pedestal holding a forced S fitting shows/charges a price in 80..110; each watch `.tres` cog_cost equals the Global Constraints value.
- [ ] **Step 2:** Run, see it fail.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Pass; re-run the grades tests (`...\scratchpad\sdd-fitting-grades\grade_test.gd`, `offer_test.gd`, updating their old price expectations 8/10/12/16/22 to the new ones) and smoke.
- [ ] **Step 5:** Commit `feat: higher shop and watch prices, random S price`.

### Task 2: S fittings

**Files:** `data/fittings/{shrapnel_wheel,strike_hammer,fusee,ticking_lure}.tres`, `data/fittings/tuned/ticking_lure.tres`, delete 3 tuned `.tres`, `scripts/fittings/fitting_data.gd` (fields `shard_on_hit: int`, `shard_split_chance: float`, `shard_generations: int`, `shard_cap: int`, `echo_chance: float`, `echo_max: int`), `scripts/bullets/shot_tricks.gd` + shard scene/script, `scripts/player/watch_slot.gd` (`_echo` chain), `ui/hud/hud.gd` + `ui/hud/hud.tscn` (stored count Label placed in the scene), `translations/de.po`.

**Interfaces:** Consumes Task 1 nothing. Numbers read via `FittingSlots.best()` / `owner_of()` like the other fittings.

- [ ] **Step 1: Failing test** `s_fittings_test.gd` (live-player harness from `...\scratchpad\sdd-new-fittings\gear_train_test.gd`): grades S/S/S and lure A; the 3 have `tuned == null`, `FittingSlots.tunable()` excludes them; Shrapnel: a shot hitting an enemy makes 3 shards; with split chance forced to 1.0 a shard hit makes 3 more, generation 4 makes none; 200 simultaneous shard spawns leave ≤ 60 alive; shards don't call `report_damage`. Strike Hammer: with chance 1.0 one use gives exactly 4 echoes, with 0.0 exactly 1; lending the watch mid-chain stops it. Fusee: wind reaches 3.0 (`max_wind()`), three uses in a row cost no ticks, HUD stored label shows 2 then 1 then hidden; dropping Fusee at wind 3.0 clamps to 1.0.
- [ ] **Step 2:** Run, see it fail.
- [ ] **Step 3:** Implement. Descriptions: Shrapnel "Every hit breaks your shot into 3 shards. Shards can shatter again.", Strike Hammer "Your ability strikes again 1.5 s later at half strength, and may keep striking.", Fusee "A full spring keeps winding and stores up to two more uses." German natural, not literal.
- [ ] **Step 4:** Pass; re-run `gear_train_test.gd`, `new_fittings_data_test.gd` (update expectations for the changed grades/tuned links) and smoke.
- [ ] **Step 5:** Commit `feat: Shrapnel Wheel, Strike Hammer and Fusee become S fittings`.

### Task 3: Docs

- [ ] `PROJECT.md` (prices, S fittings, `price_for`, new fields), `ROADMAP.md` (tick "Economy: cogs come in far too fast"; add `- [ ] Fitting combos: 5-6 cheap pairs, no S, after Yasin's playtest of the 12 new fittings` and `- [ ] Yasin plays the new prices and the 3 S fittings`). Commit `docs: economy and S fittings`.
