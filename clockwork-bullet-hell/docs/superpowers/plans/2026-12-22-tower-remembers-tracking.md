# The Tower Remembers, part 1: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A second save file (new game plus) in which the tower records the player's real choices, recognises habits and personal patterns, and explains them in a workshop report.

**Architecture:** `Unlocks` gets an active save file. A placed `HabitTracker` node in the stage watches the player and hands readable `MomentNote`s to the new autoload `TowerMemory`, which stores them per climb. When a climb closes, `TowerMemory` lets `HabitJudge` and `PatternSearch` (plain data, no nodes, background thread) turn the notes into a ranked list of `TowerFinding`s, which the workshop's barrel panel shows.

**Tech Stack:** Godot 4.7.2, GDScript with static typing, headless `SceneTree` test scripts.

**Spec:** `docs/superpowers/specs/2026-12-22-tower-remembers-tracking-design.md`

## Global Constraints

- All paths are relative to `clockwork-bullet-hell/`. Read `CLAUDE.md` there first; its rules bind every task.
- Static typing, files under about 150 lines, snake_case files, PascalCase `class_name`, a short `##` doc comment on top of each script like the existing ones.
- UI and rooms are placed scenes (`.tscn`), never built in code. No art drawn in code. No new art: stand-ins only.
- Every tuning number is in a `.tres` under `data/tower/`, not in a script.
- Player-facing text: the English text is the key, and natural German (`du`, never literal) goes into `translations/de.po` (LF line ends). It must be right after switching the language while the text is on screen. Debug-only text stays English.
- 120 physics steps per second: always count time with `delta`.
- The normal save `user://save.cfg` is never written while the tower save is active. Practice games write no runs, unlocks or notes.
- The clone and the Master's Watch copy (`BulletSense`, `scripts/bosses/clone/`) must behave exactly as before.
- No enemy, boss, room or price changes.
- What the tower knows never changes because of the climb being played.
- Test scripts live in `scripts/dev/tower/`, extend `SceneTree`, print one line per check, end with `ALL PASSED` and exit code 0, or exit code 1. A `SceneTree` script run with `-s` must not use project class names as types (use `load()`), and must start its work from `_process` or a deferred call. A script error can hang Godot, so run everything with a time limit.
- Every Godot run uses its own scratch `$env:APPDATA`; never the real one. At most 4 Godot processes at once; run `--import` alone first.
- Commit on local `main`, only your own files by explicit path (`git commit -m "..." -- <paths>`), with conventional prefixes and the line `Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>` at the end. Never push. Do a headless smoke run (`--quit-after 300`) before every commit.

## Review Focus

1. The player starts and quits many climbs on purpose: old habits must not be flushed out by empty or tiny climbs (Task 2).
2. A notes file is cut off or edited: the tower forgets only that climb, the save still loads (Task 2).
3. The game is closed while the tower is thinking: no crash or hang, and the next start thinks again (Task 6).
4. The language is switched while the report is open: every sentence changes, including personal patterns (Task 7).
5. The player stands still or walks back and forth without any danger: no danger notes at all (Task 3).

## Names used by several tasks

Questions and answers (all `StringName`):

| Question | Answers |
|---|---|
| `danger` | `through`, `away`, `walk`, `watch`, `none` |
| `watch` | `need`, `once`, `saved`, `between` |
| `early` | `ticks` |
| `distance` | `close`, `middle`, `far` |
| `cover` | `behind`, `open` |
| `spot` | `corner`, `wall`, `floor` |

Situation pieces: `health` (`low`, `fine`), `enemies` (`one`, `few`, `many`), `fight` (`start`, `running`), `against` (`room`, `boss`), `bullets` (`few`, `many`), `wound` (`yes`, `no`), `gun` and `worn` (the `.tres` file name without extension).

## File map

| File | Job |
|---|---|
| `scripts/unlocks/tower_save.gd` (`TowerSave`) | paths, copy, delete, "beaten once" |
| `ui/menu/tower_panel.gd/.tscn` | explain, start, start over |
| `scripts/tower/moment_note.gd` (`MomentNote`) | one note, to and from saved data |
| `scripts/tower/climb_store.gd` (`ClimbStore`) | climb files on disk |
| `scripts/tower/tower_memory.gd` (autoload `TowerMemory`) | current climb, closing, thinking, knowledge |
| `scripts/tower/tracking_rules.gd`, `data/tower/tracking_rules.tres` (`TrackingRules`) | numbers for the tracker |
| `scripts/tower/habit_tracker.gd`, `scenes/tower/habit_tracker.tscn` (`HabitTracker`) | knows when to record, gives notes their situation |
| `scripts/tower/danger_watcher.gd`, `danger_forecast.gd`, `watch_watcher.gd`, `place_watcher.gd` | the three kinds of moment |
| `scripts/tower/habit_data.gd`, `data/tower/habits/*.tres`, `data/tower/habit_list.tres` | known habits |
| `scripts/tower/proof_rules.gd`, `data/tower/proof_rules.tres` (`ProofRules`) | numbers for judging and searching |
| `scripts/tower/habit_judge.gd`, `pattern_search.gd`, `tower_finding.gd`, `tower_words.gd` | from notes to sentences |
| `ui/workshop/barrel_panel.gd/.tscn` | the report |

---

### Task 1: The second save file and its menu button

**Files:**
- Create: `scripts/unlocks/tower_save.gd`, `ui/menu/tower_panel.gd`, `ui/menu/tower_panel.tscn`
- Modify: `scripts/unlocks/unlocks.gd`, `ui/menu/main_menu.gd`, `ui/menu/main_menu.tscn`, `translations/de.po`
- Test: `scripts/dev/tower/save_test.gd`

**Interfaces:**
- Produces on `Unlocks`: `signal save_switched`, `var save_path: String` (starts as `SAVE_PATH`), `func is_tower_save() -> bool`, `func use_normal_save() -> void`, `func use_tower_save() -> void`, `func start_tower_save() -> bool` (copies, then switches; false if it can't)
- Produces `TowerSave`: `const PATH := "user://tower_save.cfg"`, `const NOTES_DIR := "user://tower_notes"`, `static func exists() -> bool`, `static func copy_from(normal_path: String) -> Error`, `static func remove() -> void` (the save and everything in `NOTES_DIR`), `static func is_unlocked() -> bool`

Decisions:
- `use_*` switches do nothing if already there; otherwise `_forget()`, set the path, `_load()`, `save_switched`. They never call `save()`. `save()` and `_load()` use `save_path`.
- `is_unlocked()` reads the kill of `res://data/bosses/` Master Mechanism from the codex in `user://save.cfg` on disk (through `CodexLog`), so it is right whichever save is active.
- `copy_from` loads the file on disk and writes a new `ConfigFile`: section `unlocks` with `banked_cogs = 0`, the codex as it is, every `stats` key 0. Refused while `dev_unlocked`.
- `start_tower_save()` over an existing one removes it and its notes first ("start over").
- `main_menu.gd` `_ready` calls `Unlocks.use_normal_save()` right after `GameState.enter_menu()` and before anything reads the collection. Nowhere else switches back: the workshop also calls `enter_menu()`.
- Buttons in the main menu, both placed: `Buttons/Tower` ("The Tower Remembers") directly under Play, and `StartOver` ("Start over") to the right of it. `Buttons` becomes `offset_top = 145`, `offset_bottom = 333`. Tower is only there when `OS.is_debug_build() and TowerSave.is_unlocked()`; StartOver only when `TowerSave.exists()` too. Both are disabled while `Unlocks.dev_unlocked`, also after it is switched in the DevPanel. Keyboard and controller can reach both.
- Tower without a save opens `TowerPanel` with the explanation, Start and Back; with a save it calls `use_tower_save()` and `GameState.go_to_workshop()`. StartOver opens the same panel asking for confirmation, with the focus on Back.
- Panel text, explanation: "Climb again with everything you own: your watches, guns and codex come along, your cogs start at 0. The tower watches how you fight and remembers it. Your normal save stays as it is." Confirmation: "Start over? This deletes your Tower Remembers save and what the tower knows about you. Your normal save stays as it is."

- [ ] **Step 1: Write the failing test** `save_test.gd`. It writes its own `user://save.cfg` with known values in every field (2 watches, 1 feat, 1 folio, 2 parts, crossbow picked, 123 cogs, story parts, codex with a Master Mechanism kill, all stats non-zero) and checks:
  - after `start_tower_save()`: watches, feats, folios, parts, picked watch and gun, story parts and codex kills equal the normal save; `banked == 0`; every stat is 0; `is_tower_save()`
  - then `unlock()` of a new watch, `begin_run()`, `end_run(true, 500, 40)`, `mark_seen(&"x")`: the bytes of `save.cfg` are the same as before (`FileAccess.get_file_as_bytes`)
  - `use_normal_save()`: 123 cogs again and the new watch is not unlocked
  - `use_tower_save()`: the new watch and 40 cogs are there
  - loading `main_menu.tscn` while the tower save is active switches to the normal one
  - `start_tower_save()` again gives a fresh copy, and a file put into `NOTES_DIR` is gone
  - `is_unlocked()` is false with `stats.wins = 3` but no Master Mechanism kill
  - with `dev_unlocked` true, `start_tower_save()` returns false and writes nothing
  - a normal save from before this feature loads with the same values as before
- [ ] **Step 2: Run it, expect FAIL** (`start_tower_save` missing): `godot --headless --path . -s res://scripts/dev/tower/save_test.gd`
- [ ] **Step 3: Implement** `TowerSave` and the `Unlocks` changes, then the menu.
- [ ] **Step 4: Run it, expect `ALL PASSED`**
- [ ] **Step 5: Look at the menu**: render a screenshot of it (not headless) in English and German, with and without a tower save, and with the panel open. Nothing overlaps or is cut off.
- [ ] **Step 6: Smoke run and commit** `feat: second save file for The Tower Remembers`

---

### Task 2: Notes, climbs and the tower's memory

**Files:**
- Create: `scripts/tower/moment_note.gd`, `scripts/tower/climb_store.gd`, `scripts/tower/tower_memory.gd`, `scripts/tower/proof_rules.gd`, `data/tower/proof_rules.tres`
- Modify: `project.godot` (the one in `clockwork-bullet-hell/`: autoload `TowerMemory` after `Unlocks`), `scripts/game_state.gd`
- Test: `scripts/dev/tower/memory_test.gd`

**Interfaces:**
- Consumes from Task 1: `Unlocks.is_tower_save()`, `Unlocks.save_switched`, `TowerSave.NOTES_DIR`
- Produces:
  - `MomentNote` (RefCounted): `question: StringName`, `answer: StringName`, `possible: Array[StringName]`, `situation: Dictionary[StringName, StringName]`, `fight: int`; `func to_data() -> Dictionary`, `static func from_data(data: Variant) -> MomentNote` (null if unreadable), `func is_choice_for(answers: Array[StringName]) -> bool` (at least one of `answers` was possible and at least one answer outside them was too)
  - A climb is a Dictionary `{"number": int, "closed": bool, "fights": int, "notes": Array[MomentNote]}`
  - `ClimbStore` (RefCounted): `load_all() -> Array[Dictionary]` (oldest first), `save_climb(climb: Dictionary) -> void`, `drop(number: int) -> void`
  - `TowerMemory`: `signal thought`, `var climbs: Array[Dictionary]`, `var findings: Array` (filled from Task 5 on), `func is_recording() -> bool`, `func begin_climb() -> void`, `func end_climb() -> void`, `func add_note(note: MomentNote) -> void`, `func finish_fight() -> void`, `func age_of(climb: Dictionary) -> int`
  - `ProofRules` (Resource): `climbs_kept = 8`, `files_kept = 24`, `age_weight = 0.7`, `short_climb_fights = 3`, plus the numbers Tasks 5 and 6 add

Decisions:
- One JSON file per climb, `user://tower_notes/climb_<number>.json`, so saving after a fight rewrites only the running climb and a broken file costs one climb. Write to a `.tmp` file first, then rename. Unknown keys, questions, answers or pieces are kept as text when they are readable; a note without question or answer is skipped.
- `is_recording()`: `Unlocks.is_tower_save() and GameState.practice == null and not Unlocks.dev_unlocked`. Every other call does nothing when it is false.
- `GameState` calls `begin_climb()` next to `Unlocks.begin_run()`, and `end_climb()` next to each `Unlocks.end_run(...)`. A later stage (`continue_run`) is the same climb.
- `begin_climb()` first closes a climb that is still open. `end_climb()` finishes the running fight, closes the climb and thinks. A climb without notes is not kept and its number is reused.
- `finish_fight()` saves, and raises the fight number only if the fight had notes. `add_note` sets `note.fight`.
- **Age:** the number of newer climbs with at least `short_climb_fights` fights. Shorter climbs still count as proof but don't push older ones out. Dropped: climbs with an age of 8 or more, and the oldest beyond 24 files.
- `save_switched` reloads the climbs (normal save: none).
- Thinking is a stub here: `func _think() -> void` emits `thought`.

- [ ] **Step 1: Write the failing test** `memory_test.gd`:
  - a note survives `to_data` → JSON text → `from_data` with every field equal
  - `is_choice_for([&"through"])`: true for possible `[through, walk]`, false for `[through]` and for `[walk, watch]`; `is_choice_for([&"wall", &"corner"])` is false when only those two were possible
  - normal save active or `GameState.practice` set: `add_note`, `finish_fight` and `end_climb` create no file
  - tower save: 2 fights of 3 notes, then reload from disk: 1 open climb, 2 fights, 6 notes; `begin_climb()` closes it and opens the next
  - `end_climb()` with an unfinished fight keeps that fight's notes
  - 10 climbs of 4 fights: 8 are left, ages 0 to 7
  - 1 climb of 4 fights, then 20 climbs without notes and 10 with 1 fight: the first climb is still there with age 0
  - cutting one climb file in half: the other climbs load, `Unlocks` still loads, no crash
  - a note with an extra key and an unknown situation piece loads
  - `finish_fight()` takes under 10 ms with 1500 notes in the climb
- [ ] **Step 2: Run it, expect FAIL**: `godot --headless --path . -s res://scripts/dev/tower/memory_test.gd`
- [ ] **Step 3: Implement**
- [ ] **Step 4: Run it, expect `ALL PASSED`**; run `save_test.gd` again too
- [ ] **Step 5: Smoke run and commit** `feat: the tower's memory keeps notes per climb`

---

### Task 3: Recognising danger

**Files:**
- Create: `scripts/tower/tracking_rules.gd`, `data/tower/tracking_rules.tres`, `scripts/tower/habit_tracker.gd`, `scenes/tower/habit_tracker.tscn`, `scripts/tower/danger_forecast.gd`, `scripts/tower/danger_watcher.gd`
- Modify: `scripts/watches/watch_data.gd` and `data/watches/*.tres`, `scripts/fittings/fitting_data.gd`, `scripts/player/player.gd`, `scripts/stages/stage.gd` and the stage scenes, `scenes/dev/test_arena.tscn`, `scripts/dev/test_arena.gd`
- Test: `scripts/dev/tower/danger_test.gd`, `scripts/dev/tower/speed_test.gd`

**Interfaces:**
- Consumes: `MomentNote`, `TowerMemory.add_note`, `TowerMemory.finish_fight`, `TowerMemory.is_recording`
- Produces:
  - `HabitTracker` (Node, placed): `@export var player: Player`, `@export var rules: TrackingRules`, `@export var live: bool = false` (the arena: record without saving), `signal noted(note: MomentNote)`, `func enter_room(room: Room) -> void`, `func in_fight() -> bool`, `func situation() -> Dictionary[StringName, StringName]`, `func note(question: StringName, answer: StringName, possible: Array[StringName], at: Dictionary[StringName, StringName]) -> void`, `var discarded: Dictionary[StringName, int]` (`forced`, `false_alarm`)
  - `DangerWatcher` (child node `Danger`): `func in_danger() -> bool` (a moment is open)
  - `DangerForecast` (RefCounted): `hits_within(velocity: Vector2, seconds: float) -> Array[Bullet]`, `safe_walk_exists() -> bool`
  - `Player`: `signal own_dash(direction: Vector2)`, only for a dash the player pressed (not a leap or lunge)
  - `WatchData`: `@export var protects: bool = false`; `FittingData`: `func protects_on_use() -> bool`

Decisions:
- `protects = true` for Pocket Bellows, Tempo Regulator, Castle Chime, Orrery, Drafting Watch, Runaway Gear, Gauntlet Watch, Floodgate. False for Gearheart, Mainspring Heart, Vitruvian Gyro, Master's Watch. `protects_on_use()` is true when `leap`, `use_safe` or `coin_radius` is above 0. Fuses, lures and echoes come too late to be a reaction.
- `TrackingRules` start values: `look_ahead = 0.6`, `seen_time = 0.2`, `check_every = 0.05`, `join_time = 0.25`, `rest_time = 0.3`, `walk_directions = 16`, `turn_degrees = 35`, `low_health = 3`, `start_seconds = 5`, `many_bullets = 12` within `bullet_radius = 120`.
- **Recording** needs all of: a living enemy in the current room, `GameState.state == PLAYING` and not `ending`, the player processing and not held, no boss intro or duel entrance, the player not invulnerable. If any fails while a moment is open, drop the moment silently. A running dash that answers the moment is no reason to drop it.
- **Fight:** from the first living enemy after `enter_room` until the room is cleared (or the bell round is won), the player dies or leaves. Pauses between waves belong to the fight but record nothing. Its end calls `TowerMemory.finish_fight()`.
- **A moment starts** when a bullet from `enemy_bullets`, on the player's current velocity and the bullet's own current one, comes within its hit distance inside `look_ahead`, and the bullet has existed on screen for at least `seen_time`. Use `TimeWarp.bullet_scale()` where the bullet is affected; a hanging `NoteBullet` (`flow` 0) doesn't fly; predict with its average flow, not the peak of a beat. Bullets that a wall or cover stops first are no danger.
- Store at the start: the situation, the player's velocity, and which answers are possible: `walk` if one of 16 directions (or standing still) at walking speed avoids every seen bullet for `look_ahead` and isn't blocked by a wall; `through` and `away` if a dash is ready; `watch` if a use would work now (not lent, no cooldown, ticks affordable) and protects. `none` is never in `possible`, so it can never make something a choice.
- Bullets arriving within `join_time` join the open moment. After it ends, the next one starts at the earliest after `rest_time`.
- **It ends at the first of:** own dash → `through` if a bullet was dodged during this dash, or the dash went against the bullet (within 60 degrees) and the player ended behind it; otherwise `away`. A protecting use → `watch`. All its bullets have hit, passed or vanished → `walk` if the velocity changed by at least `turn_degrees`, or between standing and walking, and that change is what made the bullets miss; `none` if it hit; otherwise a false alarm, thrown away and counted.
- An attack-watch use, a leap from one, a lunge or an echo doesn't end the moment. A leap or lunge from a protecting use is `watch`.
- With fewer than two answers possible, the moment is thrown away and counted as `forced`. If the player still did something believed impossible, add it to the possible answers first.
- Speed: forecasts run every `check_every` seconds and first sort out bullets that are too far away; don't look at all bullets in every frame.
- `HabitTracker` is placed in the stages and the arena. `stage.gd` calls `enter_room`. If nothing records (`not TowerMemory.is_recording() and not live`), it switches its processing off.

- [ ] **Step 1: Write the failing test** `danger_test.gd`. It builds a real room with a player, one enemy that doesn't act and bullets it places itself, drives the player through input actions, and collects `noted`. Run it with `--fixed-fps 120`. One check per line, each expecting exactly the named note or none:
  - dash into the bullet → `through`; dash sideways well before it → `away`; walk aside → `walk`; Pocket Bellows → `watch`; stand still and get hit → `none`
  - 20 bullets of one volley → one note
  - bullet flying past, player stands still → none, `discarded` stays 0
  - bullet on course that a pillar stops → none
  - player walks back and forth with no bullets for 10 s → none
  - ring of bullets with no safe walking direction: dash → `through` or `away`, and `walk` is not in `possible`
  - the same ring with the dash recharging and no usable watch → none, `forced` is 1
  - dash recharging, player walks → `walk`, and `through` is not in `possible`
  - Gearheart used, then dash → `through` or `away`, and `watch` is not in `possible`
  - Gearheart with the Grasshopper Lever → `watch`
  - Gauntlet Watch lunge → `watch`, not a dash
  - Strike Hammer echo during a moment → doesn't end it
  - bullets slowed by the Tempo Regulator that arrive later than `look_ahead` → none
  - hanging note of the Musical Boat beside the player → none
  - right after a hit (invulnerable), during `hold()`, during a boss intro, with the watch lent (`watch` not possible), with a cleared room → as the spec says
  - low health and `enemies`, `against`, `bullets`, `wound`, `gun`, `worn` in the situation are right in one check each
- [ ] **Step 2: Run it, expect FAIL**: `godot --headless --fixed-fps 120 --path . -s res://scripts/dev/tower/danger_test.gd`
- [ ] **Step 3: Implement**
- [ ] **Step 4: Run it, expect `ALL PASSED`**
- [ ] **Step 5: Write and run** `speed_test.gd`: 1000 flying bullets around the player for 20 s, time spent in the tracker measured with `Time.get_ticks_usec()`: at most 0.3 ms per 60th of a second on average, and no single call above 2 ms
- [ ] **Step 6: Check the clone is untouched**: `git diff` shows no change in `bullet_sense.gd` or `scripts/bosses/clone/`, or only a move of shared code with the same results
- [ ] **Step 7: Smoke run of `main.tscn` and `test_arena.tscn`, and commit** `feat: the tower sees how you answer danger`

---

### Task 4: The watch, the place and the live readout

**Files:**
- Create: `scripts/tower/watch_watcher.gd`, `scripts/tower/place_watcher.gd`
- Modify: `scenes/tower/habit_tracker.tscn`, `scripts/tower/tracking_rules.gd` and its `.tres`, `scenes/dev/test_arena.tscn`, `scripts/dev/test_arena.gd`
- Test: `scripts/dev/tower/watch_place_test.gd`

**Interfaces:**
- Consumes: everything `HabitTracker` and `DangerWatcher` produce in Task 3
- Produces: child nodes `Watch` and `Place` of the tracker; notes for `watch`, `early`, `distance`, `cover`, `spot`

Decisions:
- `TrackingRules` start values: `once_time = 2.0`, `saved_time = 8.0`, `stretch_time = 4.0`, `distance_band = 40`, `still_close = 90`, `still_far = 190`, `cover_reach = 160`, `cover_near = 30`, `wall_near = 36`.
- **Watch:** the clock starts when `wind` reaches 1 in a fight, or when a fight starts with a wound watch, and only runs while recording. A stored use (Fusee) that leaves the spring wound starts a new clock. Order: used in danger or at low health → `need`; within `once_time` → `once`; at `saved_time` unused → `saved`, noted at that moment, and nothing more for this spring; used in between → `between`. The fight ends earlier → no note. All four are possible; `wound` is left out of the situation. Nothing is noted while the watch is lent.
- **Danger at the moment of use** must be asked before the danger watcher closes its moment with the same use. Fix the order explicitly, not by luck of signal connections.
- A use with `wind` below 1 → `early` / `ticks`. `watch_slot` empties the spring before it emits `used`, so remember the wind from before.
- **Place:** sample while recording, one note per `stretch_time` of samples, the most frequent value wins, a tie gives no note. A stretch counts only if the player walked in it, or could have (not held, no river). Samples while the river drifts or soaks the player are skipped.
- **Distance** to the nearest living enemy, against its `keep_distance`: `far` if more than `distance_band` farther, `close` if more than `distance_band` closer, else `middle`. Enemies that don't move, and bosses without that number: `close` below `still_close`, `far` above `still_far`. A charging enemy gives no sample. If `keep_distance` is so small that closer isn't possible (`keep_distance <= distance_band`), `close` means within `distance_band` of the enemy.
- **Cover:** only if a cover piece lies within `cover_reach` of the player; `behind` if the player is within `cover_near` of one and it blocks the line to the nearest enemy.
- **Spot:** near two walls that meet → `corner`, one → `wall`, else `floor`, from `Room.floor_rect()`.
- **Arena:** F4 shows a placed label with the last five notes as English text ("danger: through, could: through away walk, health fine..."), off at first. The tracker there has `live = true` and never writes files. Add F4 to the arena's key help.

- [ ] **Step 1: Write the failing test** `watch_place_test.gd`, same set-up as Task 3, each line expecting exactly these notes:
  - wound, used after 1 s → `once`; after 5 s → `between`; unused for 9 s → `saved` once, and a use at 10 s adds nothing
  - wound, used after 1 s at 2 ticks health → `need`; used after 1 s while a bullet is about to hit → `need`, and the danger note says `watch`
  - fight over after 5 s without a use → none
  - used at half wind → `early`, no `watch` note
  - Strike Hammer echo → no second note; lent watch → none
  - with a Fusee, two uses 1 s apart → two notes
  - Windup Soldier at its `keep_distance` → `middle`; 60 px farther → `far`; a Cog Turret 60 px away → `close`, 220 px → `far`
  - a charging chariot → no distance sample
  - behind a pillar → `behind`; beside it with a free line → `open`; room without cover → no cover note
  - corner, wall and middle of the room → `corner`, `wall`, `floor`
  - river pushing the player for a whole stretch → no place notes
  - standing still for 4 s although free to walk → place notes are made
  - arena with `live = true`: notes arrive, `user://tower_notes` doesn't exist
- [ ] **Step 2: Run it, expect FAIL**: `godot --headless --fixed-fps 120 --path . -s res://scripts/dev/tower/watch_place_test.gd`
- [ ] **Step 3: Implement**
- [ ] **Step 4: Run it, expect `ALL PASSED`**; run `danger_test.gd` and `speed_test.gd` again (the limit counts for the whole tracker)
- [ ] **Step 5: Smoke run and commit** `feat: the tower sees your watch and where you stand`

---

### Task 5: Known habits

**Files:**
- Create: `scripts/tower/habit_data.gd`, `scripts/tower/habit_list.gd`, `data/tower/habit_list.tres`, nine files in `data/tower/habits/`, `scripts/tower/habit_judge.gd`, `scripts/tower/tower_finding.gd`, `scripts/tower/tower_words.gd`
- Modify: `scripts/tower/proof_rules.gd` and its `.tres`, `scripts/tower/tower_memory.gd`, `translations/de.po`
- Test: `scripts/dev/tower/habit_test.gd`

**Interfaces:**
- Consumes: `TowerMemory.climbs`, `TowerMemory.age_of`, `MomentNote`
- Produces:
  - `HabitData` (Resource): `id: StringName`, `question: StringName`, `answers: Array[StringName]`, `needs: Array[StringName]` (answers that must have been possible), `sentence: String`, `clause: String` (for "With the Crossbow ..."), `gear: StringName` (`gun` or `worn`, checked first), `begin: float`, `full: float`
  - `TowerFinding` (RefCounted): `id`, `kind: StringName` (`habit`, `pattern`), `strength: float` (0 to 1), `share: float`, `other_share: float` (patterns), `notes: int`, `fights: int`, `climbs: int`, `proven: bool`, `reason: String` (debug: why not), `data: Dictionary` (what `TowerWords` needs), `to_data()/from_data()`
  - `HabitJudge` (RefCounted): `static func judge(climbs: Array[Dictionary], ages: Array[int], list: HabitList, rules: ProofRules) -> Array[TowerFinding]` (all nine, proven or not, strongest first); `static func fight_shares(...)`, which Task 6 reuses
  - `TowerWords` (RefCounted): `static func sentence(finding: TowerFinding) -> String`, `static func proof(finding: TowerFinding) -> String`, in the current language, built anew at every call

Decisions:
- `ProofRules` adds `min_notes = 12`, `min_fights = 6`, `full_fight_notes = 4`.
- **Share:** for each fight, matching notes / counted notes. Counted: `is_choice_for(answers)`, every `needs` answer possible, answer not `none`. The fight's weight is `0.7 ^ age * min(counted / 4, 1)`. The habit's share is the weighted average over fights. Notes and fights for the proof are plain counts.
- Strength is `clamp((share - begin) / (full - begin), 0, 1)`; proven if the counts are met and the strength is above 0.

| id | question | answers | needs | begin | full | sentence |
|---|---|---|---|---|---|---|
| `dashes_through` | danger | through | walk | 0.45 | 0.8 | You dashed through about %d of 10 shots you could have walked away from. |
| `walks_out` | danger | walk | | 0.6 | 0.9 | You walked out of about %d of 10 shots. |
| `saved_by_watch` | danger | watch | | 0.25 | 0.6 | In danger you reach for your watch. |
| `watch_once` | watch | once | | 0.45 | 0.8 | You use your watch as soon as it is wound. |
| `saves_watch` | watch | saved | | 0.45 | 0.8 | You keep your watch wound and wait. |
| `keeps_far` | distance | far | | 0.5 | 0.8 | You fight from far away. |
| `keeps_close` | distance | close | | 0.5 | 0.75 | You fight up close. |
| `behind_cover` | cover | behind | | 0.45 | 0.75 | You stay behind cover. |
| `along_walls` | spot | wall, corner | | 0.55 | 0.85 | You fight with your back to the wall. |

- **Gear:** if every counted note has the same gun (or worn watch, `gear` first), the sentence is `"%s %s."` from a gear phrase and the `clause`: "With the Crossbow you fight from far away." The German phrase needs no article: `Mit der Waffe „Armbrust“` / `Mit der Uhr „...“`, told apart with a translation context.
- Proof line: "About %d of 10, from %d fights." The number is the deciding share, rounded to tenths.
- `TowerMemory._think()` fills `findings` with the proven ones, strongest first, saves them to `user://tower_notes/knowledge.json` (loaded with the climbs) and keeps the full list in `last_judged: Array[TowerFinding]` for the debug view.

- [ ] **Step 1: Write the failing test** `habit_test.gd` with made-up notes:
  - 6 fights with 8 of 10 `through` where walking was possible → `dashes_through` proven, share 0.8, "about 8 of 10"
  - the same with walking impossible → not proven, 0 notes
  - one fight of 200 `through` notes and seven fights of 4 `walk` notes → share below 0.2
  - 5 fights or 11 notes → not proven, with the reason
  - `none` notes change nothing
  - 4 old climbs all `far`, then 4 new ones all `middle` → share under 0.25 and `keeps_far` not proven
  - every note with the crossbow → the sentence starts with "With the Crossbow"; with two guns it doesn't
  - every habit has a German sentence that differs from the English one, and `sentence()` follows a language switch
  - `keeps_far` and `keeps_close` are never proven together from any of 200 random note sets
  - findings survive saving and loading
- [ ] **Step 2: Run it, expect FAIL**: `godot --headless --path . -s res://scripts/dev/tower/habit_test.gd`
- [ ] **Step 3: Implement**
- [ ] **Step 4: Run it, expect `ALL PASSED`**; run `memory_test.gd` again
- [ ] **Step 5: Smoke run and commit** `feat: the tower names nine habits`

---

### Task 6: Personal patterns

**Files:**
- Create: `scripts/tower/pattern_search.gd`, `scripts/tower/note_table.gd` (notes as packed arrays for speed)
- Modify: `scripts/tower/proof_rules.gd` and its `.tres`, `scripts/tower/tower_words.gd`, `scripts/tower/tower_memory.gd`, `translations/de.po`
- Test: `scripts/dev/tower/pattern_test.gd`

**Interfaces:**
- Consumes: `HabitJudge`'s weights, `TowerFinding`, `TowerWords`
- Produces: `PatternSearch` (RefCounted): `static func search(climbs: Array[Dictionary], ages: Array[int], habits: Array[TowerFinding], rules: ProofRules, seed: int) -> Array[TowerFinding]` (accepted and rejected, with `reason`); `TowerMemory.is_thinking() -> bool`

Decisions:
- `ProofRules` adds `pattern_notes = 15`, `pattern_fights = 5`, `pattern_climbs = 2`, `pattern_difference = 0.3`, `shuffles = 100`, `beats = 95`.
- **Candidates:** every answer of `danger`, `watch`, `distance`, `cover`, `spot` (not `none`) with every situation of one or two pieces, without `gun` and `worn`, compared with the same answer in all other situations of the same question. Both sides need the proof counts. Shares use the same fight weights as habits. Low shares ("almost never") are found through the other answers, so only a higher share is a pattern.
- **Beating luck:** the strength used for comparing is the difference divided by its uncertainty across fights, not the raw difference, or tiny groups win. A shuffled copy keeps each fight's answers in their order and gives it the situations of another random fight, turned by a random offset and repeated to fit, so notes from one fight stay alike on both sides. For each copy take the best strength over all candidates; a pattern must beat at least 95 of the 100. Then the difference must be at least 0.3, and it must point the same way with at least half the size in both halves (odd and even fights).
- The builder may change this method if the test shows a better one. The test's limits are fixed.
- **Dropped as repeats:** a pattern whose answer is already a proven habit, unless its share in the situation is at least 0.2 above the habit's; and a two-piece pattern when one of its pieces alone gives at least 80 percent of its difference (keep the one-piece one), or the other way round.
- **Sentence:** "[situation], you [answer] about 9 of 10 times (otherwise 3 of 10)." Every piece value has a phrase ("At low health", "against a boss", "right after a fight starts", ...), and every answer a clause ("use your watch in danger", ...). Both languages must read naturally for one and for two pieces; write the German with its own word order.
- Runs through `WorkerThreadPool` on copied plain data. `TowerMemory` waits for a running task in `_exit_tree`, with an early stop flag so closing takes under 0.2 s. A climb closed without finished thinking (compare its number with the one in `knowledge.json`) is thought about again at the next load. A new climb may start while the tower still thinks; the result then only holds climbs from before.

- [ ] **Step 1: Write the failing test** `pattern_test.gd` with made-up climbs (each: 3 climbs of 12 fights of 6 to 14 notes, every fight with its own leaning and situations that stick within a fight):
  - hidden "low health → watch, 90 percent, otherwise 30": found in at least 45 of 50 sets
  - hidden two-piece pattern "low health and against a boss → watch": found in at least 9 of 10 sets with 8 climbs
  - no pattern, but alike fights: a false one in at most 10 of 200 sets. Split over up to 4 processes with `-- --part n`
  - a strong habit in every situation → no pattern repeats it
  - the pattern in one climb only → rejected with the reason
  - only the gun differs → no pattern
  - every piece value and answer has words in both languages, and all one-piece sentences are printed for reading
  - quitting while thinking: exit within 0.5 s, no error; the next load thinks again
  - 8 climbs of 1500 notes: done within 10 s in the background, and the main thread never blocks longer than 4 ms
- [ ] **Step 2: Run it, expect FAIL**: `godot --headless --path . -s res://scripts/dev/tower/pattern_test.gd`
- [ ] **Step 3: Implement**
- [ ] **Step 4: Run all parts, expect `ALL PASSED`**; run `habit_test.gd` and `memory_test.gd` again
- [ ] **Step 5: Smoke run and commit** `feat: the tower finds personal patterns`

---

### Task 7: The report in the workshop

**Files:**
- Create: `ui/workshop/barrel_panel.gd`, `ui/workshop/barrel_panel.tscn`, `ui/workshop/finding_row.gd`, `ui/workshop/finding_row.tscn`
- Modify: `scenes/hub/workshop.tscn`, `scripts/hub/workshop.gd`, `scripts/tower/tower_memory.gd`, `translations/de.po`
- Test: `scripts/dev/tower/report_test.gd`

**Interfaces:**
- Consumes: `TowerMemory.findings`, `last_judged`, `is_thinking()`, `thought`, `TowerWords`, `HabitTracker.discarded`
- Produces: `TowerMemory.mark(id: StringName, is_me: bool) -> void`, `TowerMemory.marks: Dictionary`, saved to `user://tower_notes/marks.json`; `TowerMemory.add_discarded(kind: StringName) -> void`, kept per climb

Decisions:
- `Props/Barrel` is a placed `WorkshopStation` with the prompt "Pin barrel" and `mechanism_barrel.png` as stand-in, in a free spot that blocks no path. In the normal save the workshop removes it, so neither it nor its prompt or collision is there.
- The panel follows the look and `open`/`closed` of the other workshop panels and joins `_panels`. Five placed `FindingRow`s, unused ones hidden: sentence, then the proof line. No findings: "The tower doesn't know you yet." While thinking: "The tower is still thinking..." and it fills in by itself on `thought`.
- Debug builds have a button "Details" (placed; removed in release builds) with a scrolling English text: every habit with share, notes, fights, strength and reason; the ten strongest rejected patterns with reasons; forced and false alarms per climb. Each row has "That's me" and "That's not me", saved with the finding's id, share, climb number and sentence.
- On `NOTIFICATION_TRANSLATION_CHANGED` everything is built again.

- [ ] **Step 1: Write the failing test** `report_test.gd`: normal save → no `Barrel` in the workshop; tower save without notes → the "doesn't know you yet" text; 7 findings → the 5 strongest in order; a language switch with the panel open changes all sentences, also a pattern's; a mark is in the file after a reload; start over deletes marks and knowledge; the panel closes with Esc and with the controller, and the player can walk again
- [ ] **Step 2: Run it, expect FAIL**: `godot --headless --path . -s res://scripts/dev/tower/report_test.gd`
- [ ] **Step 3: Implement**
- [ ] **Step 4: Run it, expect `ALL PASSED`**
- [ ] **Step 5: Look at it**: screenshots of the workshop with the barrel, and of the panel with 0, 2 and 5 long sentences in both languages. Nothing is cut off or overlaps.
- [ ] **Step 6: Smoke run and commit** `feat: the pin barrel tells what the tower knows`

---

### Task 8: Scripted players, tuning and docs

**Files:**
- Create: `scripts/dev/tower/bot_player.gd`, `scripts/dev/tower/bot_test.gd`
- Modify: `data/tower/*.tres` (only if the test shows a number is wrong), `PROJECT.md`, `ROADMAP.md`
- Test: `scripts/dev/tower/bot_test.gd`

**Interfaces:**
- Consumes: the whole chain, through the real `HabitTracker` in real fight rooms

Decisions:
- The bot plays through input actions like a person and never writes notes itself. It sees the same bullets and has a reaction time of 0.2 to 0.35 s. Styles: `dashes_through`, `walks_out`, `saved_by_watch`, `watch_once`, `saves_watch`, `keeps_far`, `keeps_close`, `behind_cover`, `along_walls`, and `random`. A style decides only its own question and leaves the others random, with 15 percent slips. Bots have god mode or are refilled, so fights last.
- One try is 2 climbs of 6 fights in different rooms from all three floors, with a different seed, gun and watch each. Fast with `--fixed-fps 120`. `TimeWarp` uses the real clock, so for these runs the slow-time watch is either left out or its clock made to follow the game; don't change how it feels in play.
- **Opposites:** `dashes_through`/`walks_out`, `watch_once`/`saves_watch`, `keeps_far`/`keeps_close`.
- When a limit is missed, find out whether the bot, the tracker or a number is wrong, and fix that. Never loosen the test or the proof rules to pass.

- [ ] **Step 1: Write** `bot_player.gd` and `bot_test.gd` (`-- --style <id> --tries 10`). Pass: the style's habit is proven in at least 9 of 10 tries, its opposite in none; `random`: no habit with a strength above 0.5 in at least 9 of 10 tries
- [ ] **Step 2: Run every style**, at most 4 processes at once, and note the table of results in the report
- [ ] **Step 3: Fix what the results show**, in the task's own file that is wrong, with a check added to that file's test
- [ ] **Step 4: Run all styles and all tests of Tasks 1 to 7 again, expect every one to pass**
- [ ] **Step 5: Update docs**: `PROJECT.md` (files, autoload, saves, status), `ROADMAP.md` (part 1 built; open lines "Yasin plays three climbs in The Tower Remembers and marks the report" and "Design the enemies' reactions (part 2)")
- [ ] **Step 6: Smoke run and commit** `test: scripted players prove the tower's judgement` and `docs: The Tower Remembers, part 1`
