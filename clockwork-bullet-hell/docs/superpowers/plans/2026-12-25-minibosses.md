# Minibosses and overwound enemies: build plan

> **For agentic workers:** built natively in one session with superpowers:executing-plans. Steps use checkbox (`- [ ]`) syntax.

**Goal:** Minibosses that take over a fight room by surprise, and rare overwound versions of six enemies.

**Architecture:** `MiniBoss` extends `Boss`, so phases, governor and health bar are reused; everything that treats a boss as the floor's boss excludes `MiniBoss`. Each stage owns one `FloorSurprises`, which decides, just before a fight room starts, whether a miniboss takes it or one of its enemies is overwound. Rooms roll all their waves when they start, so that decision knows what will really appear.

**Tech Stack:** Godot 4.7, typed GDScript, PNG sprites, headless `-s` test scripts in the scratch folder.

**Spec:** `docs/superpowers/specs/2026-12-25-minibosses-design.md` (all numbers are there)

## Global constraints
- The project's `CLAUDE.md`: placed scenes, sprites only, numbers in `.tres`, small typed files, a headless check before every commit, no push.
- Every miniboss attack warns for at least 0.5 s. An overwound enemy never warns shorter or shoots faster bullets than the normal one.
- A miniboss is never the floor's boss: no gear stair, part, boss statistic or end of a loan.
- All texts in English and natural German, also after switching language mid-game.

## Review focus
1. The player leaves the reward and comes back later: fitting choice and Repair Kit are still there.
2. The player dies or restarts during the entrance or the fight: nothing is left behind, no error.
3. The miniboss dies while helpers, bullets or a volley are still coming: all of it goes, the room clears once.
4. Slowed time during the entrance, a warning or the open lid: everything slows together.
5. Every C and B fitting is already worn or unusable: cogs instead of an empty choice, never a better grade.

## Task 1: Surprise, entrance, reward, Ball Tower
**Files:** create `scripts/stages/floor_surprises.gd`, `scripts/stages/surprise_data.gd`, `data/stages/surprises_1..3.tres`, `scripts/bosses/mini_boss.gd`, `scripts/bosses/ball_tower.gd`, `scenes/bosses/ball_tower.tscn`, `data/bosses/ball_tower.tres`, `scripts/rooms/mini_boss_reward.gd`, `scenes/rooms/mini_boss_reward.tscn`, `ui/hud/mini_boss_card.gd/.tscn`, art. Modify `room.gd`, `stage.gd`, `fitting_offer.gd`, `boss_phase.gd`, `hud`, `habit_tracker.gd`, the stage scenes, the fight rooms (marker `MiniBossSpot`), test arena, codex, `de.po`.

**Interfaces it produces**
- `FloorSurprises.new(data: SurpriseData, rng: RandomNumberGenerator)`; `prepare(room: Room) -> void`, called before a fight room starts for the first time.
- `Room.has_started() -> bool`, `Room.planned() -> Array[PackedScene]`, `Room.mini_boss_spot() -> Marker2D`, `Room.take_over(scene: PackedScene) -> void`, `Room.overwind(scene: PackedScene) -> void`.
- `MiniBoss`: `woke` signal, `is_waking() -> bool`, virtual `_fight(delta: float, player: Node2D)` with slowed time already in `delta`.
- `FittingOffer.lowest_grade`, `highest_grade`, signal `nothing_left`.

- [ ] Test `t_roll`: 3000 floors per stage; share with a miniboss, never the first fight, only marked rooms, same seed gives the same result.
- [ ] Test `t_reward`: 1000 deals, all grade C or B and none boss-only; with everything worn, `nothing_left` fires.
- [ ] Test `t_tower`: 1.2 s entrance without fire or damage; 4 turns; shots leave the ball outwards; lift without fire; bell 0.5 s before; phase 2 has two balls opposite each other; nothing left after the kill.
- [ ] Test `t_stage`: in a real floor, a kill opens no stair, gives no part, keeps the loan, counts the room once, and the reward survives leaving the room.
- [ ] Build it, draw it, look at it in a real room, run the checkers, commit.

## Task 2: Siege Tower
**Files:** `scripts/bosses/siege_tower.gd`, scene, data, art, codex, arena row, rooms' second floor data.
**Consumes:** `MiniBoss`, `RocketHare` scene. Helpers are added beside the tower, outside the room's count, as `BuildYard` does.

- [ ] Test `t_siege`: shut 4.5 s with shots blocked, rattle 0.6 s, open 4 s and vulnerable; two Hares per opening, never more than 4; phase 2 fires while open; Hares pay nothing and go with it.
- [ ] Build, draw, look, check, commit.

## Task 3: Combination Chest
**Files:** `scripts/bosses/combination_chest.gd`, scene, data, art, codex, arena row.

- [ ] Test `t_chest`: dials 6 s with a bullet per dial every 0.4 s at the notch's angle; 0.7 s warning; block of 4 x 5; lid open 2.5 s with double damage; phase 2 dials 1.5 times as fast and a second volley aimed again after 0.5 s.
- [ ] Build, draw, look, check, commit.

## Task 4: Overwound enemies
**Files:** `scripts/enemies/overwind_data.gd`, `data/enemies/overwound.tres`, `scenes/enemies/overwound_spring.tscn` with its script, the six enemy scripts, `data/codex/overwound.tres`, arena switch.
**Interfaces:** `Enemy.overwound: bool` (set before it enters the tree), `Enemy.cogs() -> int`, `OverwindData.shared()`.

- [ ] Extend `t_roll`: the overwound share over all fights is 10 / 12.5 / 15 %, at most one per room, never the first fight, never with a miniboss.
- [ ] Test `t_over`: twice the health, three times the cogs, and each of the six rules with its warning.
- [ ] Build, draw, look, check, commit.

## Task 5: Finish
- [ ] All checkers, all tests again, both languages with a switch mid-fight, pictures of everything in game.
- [ ] `PROJECT.md`, `ROADMAP.md`, `assets/README.md`; one review of the whole change; fix; commit.
