# Special rooms, stopped clock and tuned fittings: implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** every fight on a floor pays off, through a clock that tunes fittings, one surprise room per floor and hidden rooms.

**Architecture:** a new room role `SURPRISE` with its own pool in each stage. A tuned fitting is a second `.tres` with the same `id`, so swapping, carrying and "already fitted" keep working. Bell room, lender and clock are placed scenes that talk to the Stage through signals.

**Tech stack:** Godot 4.7.2, GDScript with static typing.

**Spec:** `docs/superpowers/specs/2026-12-20-special-rooms-design.md`

## Global constraints
- Placed scenes only. Code never builds rooms or UI. All art is PNG with a row in `assets/README.md`.
- Numbers in `.tres` under `data/`. Files around 150 lines.
- Every new text gets natural German in `translations/de.po`, then a look at the screen.
- Bosses are not changed. Nothing new fights beside the player.
- 5 or 6 fights per floor. The clock only tunes. Lender: 3 ticks until the floor's boss is dead. Secret chance 0.6.
- Extra shots from tuning have `winds_watch = false`.
- One commit per task on local `main`; never `project.godot` in the repo root. Smoke check before each.

Tests are throwaway `-s` scripts in the scratchpad, as for every feature so far. `T:` below means a check in `rooms_test.gd`. Write it first, see it fail, then build.

## Review focus
1. **Boss killed before the last fight:** the clock still strikes afterwards and tunes until the stair is climbed (Task 3).
2. **All fittings tuned, or none worn:** the clock says so and stays usable (Task 3).
3. **Dying, restarting or leaving during a lender deal:** the next run starts with 12 max ticks (Task 6).
4. **Tuned fitting swapped out, picked up again, or carried to the next floor:** still tuned, never fitted twice (Task 1).
5. **Full clear of a floor with a found secret room:** the map keeps what was explored and the clock count doesn't change (Task 7).

---

# Step 1: the clock and the fittings

### Task 1: tuned fittings as data
**Files:** modify `scripts/fittings/fitting_data.gd`, `scripts/player/fitting_slots.gd`, `scripts/unlocks/codex_info.gd`, `scripts/unlocks/unlocks.gd` (dev unlock also reads `fittings/tuned`), `ui/hud/fitting_icons.gd` + scene, `ui/hud/pause_fittings.gd` + scene, `scripts/pickups/fitting_pickup.gd` + scene. Create `data/fittings/tuned/<id>.tres` for all 10, `assets/ui/fittings/tuned_mark.png`.

**Produces:**
- `FittingData.tuned: FittingData` (the tuned version; null on a tuned one), `is_tuned: bool`, `tuned_text: String`
- `FittingSlots.tunable() -> Array[FittingData]`, `FittingSlots.tune(f: FittingData) -> void` (swaps in place, emits `fitted` and `changed`)

- [ ] T: after `fit(grace_note)` and `tune(grace_note)`: `all()[0].is_tuned`, `tunable()` is empty, `has(grace_note)` is true
- [ ] T: a tuned fitting swapped out by a third one comes back from `fit()` still tuned; `restore([tuned])` keeps it tuned
- [ ] T: every `.tres` in `data/fittings` with an `id` has a `tuned` with the same `id`, `slot` and `icon`
- [ ] Build it. The mark is a placed `TextureRect`/`Sprite2D`, shown when `is_tuned`. The codex adds `tuned_text` once the tuned version was seen (`CodexLog` key `fittings/tuned/<id>`)
- [ ] Run, smoke, commit `feat: fittings can be tuned`

### Task 2: the effects
**Files:** modify `fitting_data.gd`, `fitting_slots.gd`, `watch_slot.gd`, `player.gd`, `gun.gd`, `bullet.gd`, `time_warp.gd`, `health.gd`, HUD wind gauge, the 10 + 10 `.tres`.

Remove `strength_multiplier`, `wind_multiplier`, `wind_kept` and their functions; `_fire(1.0)` replaces `strength()`.

| Fitting | New fields and values | Where |
|---|---|---|
| Grasshopper Lever | `leap = 90.0` px; tuned `leap_clear = 48.0` px | `Player.leap(distance, clear)`: along the movement, else the aim; i-frames as in a dash; dash cooldown 0 |
| Strike Hammer | tuned `echo_freeze = 0.5` s | `TimeWarp.freeze_bullets(seconds)` and `bullet_scale()`, used by `Bullet` instead of `enemy_scale()` |
| Thirteenth Bell | tuned `bell_returns = true` | `Bullet.return_after: float`: turns back to the player after 0.45 s, pierces, can hit again, frees itself at the player |
| Fusee | `stored_uses = 1`; tuned `stored_blocks = true` | `WatchSlot.wind` runs from 0 to `1 + stored_uses`; a use takes 1, early use still costs ticks |
| Windlass Ratchet | `reload_wind = 0.12`; tuned `use_reloads = true` | `Gun.reloaded` signal at the end of a full reload; `Gun.fill()` |
| Grace Note | tuned `dodge_ammo = 1` | `Gun.add_ammo(1)`, never above the magazine |
| Crown Wheel | tuned `bounce_homing = 240.0` | set as `homing` after a bounce, aimed at the nearest enemy in clear sight |
| Cannon Differential | tuned `burst_count = 3` | split shots only; a burst shot never bursts; damage 1 |
| Feather Vane | tuned `turns_back = true` | no enemy hit after 0.6 s: one turn towards the nearest enemy |
| Tiller Latch | tuned `heavy_sweeps = 10.0` px | frees enemy bullets within that distance of the heavy bolt's path |

`stored_blocks`: `Player.take_hit` asks `WatchSlot.spend_stored()` first, but only when the hit would land. It starts the normal invulnerable time.

- [ ] T: one check per basic and tuned effect, 13 in all, each measuring the effect itself (position, count, wind, ammo)
- [ ] T: bursts, returning shots and turned shots never change `wind`
- [ ] T: the spring of a Fusee watch never goes above 2.0, two uses in a row cost 0 ticks, and the third costs the normal price
- [ ] T: reloading a full magazine never winds the watch
- [ ] T: leaping at a wall ends in front of it, never inside cover
- [ ] T: all 10 tuned fittings with each gun and watch for 20 s in the test arena, 0 errors
- [ ] Test arena: one more item in the `Fitting` list, "All, tuned"
- [ ] New German and English descriptions; run the language tests
- [ ] Run, smoke, commit `feat: fittings change how you play`

### Task 3: the stopped clock
**Files:** create `scripts/rooms/stopped_clock.gd`, `scenes/rooms/stopped_clock.tscn`, `ui/hud/tune_panel.gd/.tscn` (placed in `hud.tscn`), art `stopped_clock.png`, `stopped_clock_hand.png`, `icon_clock.png`, sound for the strike. Modify `treasure_room.tscn` (its two reskins inherit it), `treasure_gauntlet.tscn`, `stage.gd`, `hud.gd`.

**Produces:** `StoppedClock.set_progress(done: int, total: int)`, `signal tune_asked(clock: StoppedClock)`, `stop() -> void`, `state` (`WAITING`, `STRUCK`, `USED`); `Hud.open_tuning(slots: FittingSlots, clock: StoppedClock)`

- [ ] T: with n fights the hand stands at `done / total`; only rooms under `Rooms/Pool` count
- [ ] T: last fight cleared: state `STRUCK`, message shown, treasure icon on the map changed. Also when the boss died first
- [ ] T: prompt before that: "%d of %d fights cleared"; no fitting worn or all tuned: says so, the clock stays `STRUCK`
- [ ] T: picking a fitting tunes exactly that one, clock is `USED`; Back changes nothing
- [ ] The panel pauses the game, works with keyboard and controller, shows up to 4 fittings with the tuned text
- [ ] Screenshots of clock and panel in both languages
- [ ] Run, smoke, commit `feat: the stopped clock tunes a fitting`

### Task 4: the new floor mix
**Files:** modify `floor_slot.gd` (`SURPRISE` added last, so saved numbers stay), `floor_recipe.gd` (`surprises: int = 1`), `floor_generator.gd`, `stage.gd`, `run_carry.gd` (`surprises: Array[StringName]`), `room.gd` (`surprise_id: StringName`), the 3 recipes (`min_fights = 5`, `max_fights = 6`), `stage.tscn`, `stage_2.tscn`, `stage_3.tscn` (`Rooms/Surprise`, the rest room moves there), floor plans 01-04 and 06-08 (a surprise slot each, at most 6 fights), `addons/room_tools/stage_registry.gd`, `cli_new_room.gd`.

- [ ] T: 300 layouts per stage: one treasure, one surprise, one shop, one boss, 5 or 6 fights
- [ ] T: a surprise already seen this run is not picked again while another one is left
- [ ] `cli_check_rooms`: 0 errors for all stages and plans; if random layouts run short, lower `max_junctions` or raise `attempts`, don't drop rooms
- [ ] Run, smoke, commit `feat: every floor has a treasure room and a surprise room`

**Yasin plays step 1 here.**

---

# Step 2: bell room and time lender

### Task 5: bell room
**Files:** create `scripts/rooms/bell_room.gd` (`class_name BellRoom extends Room`), `scripts/rooms/wave_bell.gd`, `scenes/rooms/bell_room.tscn` and its siege and castle versions, `data/rooms/bell_<stage>_<round>.tres` (9 files), bell art and sound. Modify `door.gd` (`close()`), `stage.gd`, the 3 stages.

**Produces:** `BellRoom.ring() -> void`, `rounds: Array[RoomSpawns]`, `signal round_won(number: int)`

- [ ] T: ringing shuts every door; they open again when the round is won
- [ ] T: round 1 gives 12 cogs, round 2 a repair kit and 8 cogs, round 3 a pick 1 of 3; a fourth ring isn't possible
- [ ] T: the room is never counted: `rooms_cleared`, `rooms_total` and the clock stay the same, no clear tick
- [ ] T: leaving after round 1 and coming back lets you ring round 2
- [ ] `cli_check_rooms` and screenshots, then commit `feat: bell room`

### Task 6: time lender
**Files:** create `scripts/rooms/time_lender.gd`, `scenes/rooms/lender_room.tscn` and two reskins, lender art. Modify `player.gd`, `health.gd`, `wristwatch.gd` (lent ticks look locked), `stage.gd`.

**Produces:** `Player.lend_ticks(count: int) -> void` (0 = all back), `TimeLender.close() -> void`

- [ ] T: deal: the fitting is worn, `max_hp` 9, `hp` at most 9; a player with 5 ticks keeps 5
- [ ] T: only one deal; the second fitting disappears
- [ ] T: boss dead: `max_hp` 12, `hp` unchanged; the lender is closed
- [ ] T: dead, restarted, or back in the workshop: 12 again
- [ ] T: repair kits, clears and the rest bench never heal above 9 during a deal
- [ ] The prompt names the price before signing. Screenshots in both languages
- [ ] Run, smoke, commit `feat: time lender`

**Yasin plays step 2 here.**

---

# Step 3: secret rooms

### Task 7: the ticking wall
**Files:** create `scripts/rooms/secret_crack.gd` + `scenes/rooms/secret_crack.tscn`, placed under each door of `room_base.tscn`; crack art, ticking and breaking sounds. Modify `stage.gd`, `floor_recipe.gd` (`secret_chance: float = 0.6`), `minimap.gd`.

**Produces:** `SecretCrack.arm() -> void`, `signal broken`, `Minimap.add_room(cell: Vector2i, room: Room)`

The crack is a `StaticBody2D` on the enemies layer that stands 4 px out of the wall, so player bullets reach it through `take_hit`. It is not in the group `enemies` (no homing, no aim assist). The Stage picks a fight room with an unused door spot whose free neighbour cell touches no other room.

- [ ] T: silent, hidden and unbreakable until its room is cleared; then 3 shots open it
- [ ] T: not on the map before; afterwards the map shows it and keeps every visited room
- [ ] T: 200 floors: never the same cell as another room, always inside 5x5; no free spot means no secret and no error
- [ ] T: the clock's total stays the same
- [ ] Run, smoke, commit `feat: hidden rooms behind a ticking wall`

### Task 8: the three rooms
**Files:** create `scenes/rooms/secret_1.tscn`, `secret_2.tscn`, `secret_3.tscn` under a new `Rooms/Secrets` pool, art: scratched thirteenth hour, strap drawings with cables, the chair from `dial_back_room`. Modify `treasure_chest.gd` (`cogs_without_page: int = 0`).

- [ ] T: the chest always holds the floor's next loose page; with all found it gives `cogs_without_page` more cogs
- [ ] T: every secret room can be left again
- [ ] Screenshots, then commit `feat: secret rooms hint at what happened to the master`

### Task 9: docs and full check
- [ ] `PROJECT.md`, `ROADMAP.md`, `assets/README.md`, and the room-maker and floor-maker skills (new role, pools, kinds)
- [ ] All older throwaway tests plus the room, floor and enemy checkers
- [ ] Commit `docs: special rooms`

**Yasin plays step 3 here.**
