# Clockwork Bullet Hell: project map

Top-down bullet hell roguelite in Godot 4.7. Your health is a wristwatch and watch abilities cost HP ticks.
The design is in `docs/GDD.md` and the art spec is in `assets/README.md`.
What is still to do, by milestone up to the June 2027 hand-in, is the checklist in `ROADMAP.md`: tick a task there when it is done.

## Basics
- Viewport is 640x360, pixel-perfect (integer scaling, nearest filter). The window opens at 1280x720.
- Every room and every entity is its own scene. Rooms are built in the editor, not in code.
- Gameplay numbers live in `.tres` files under `data/`, not in scripts.
- All art is PNGs in `assets/` (see `assets/README.md`). Nothing is drawn in code.
- Collision layers: 1 world, 2 player, 3 enemies, 4 player bullets, 5 enemy bullets.
- Input: WASD/arrows move, mouse aims, LMB shoots, R reloads, Space/RMB dashes, Q uses the active watch, 1-3 switch watches, Esc/P pauses, R restarts and M goes to the menu (both only when paused or after a run).

## Game state
`ui/menu/main_menu.tscn` is the Main Scene: title, Play, Settings, Collectibles and Quit. Play opens the watch-select screen; picking a watch loads `scenes/main.tscn`, which holds the stage; its `main.gd` calls `GameState.start_game()`.
`scripts/game_state.gd` is the autoload `GameState`: `State` (MENU, PLAYING, PAUSED, GAME_OVER, WON), score, and health (`START_HEALTH` = the 12 wristwatch ticks). It emits `state_changed`, `score_changed` and `health_changed`, and handles the pause, restart and menu keys (it runs while paused). `play()` and `go_to_menu()` switch scenes; the menu calls `enter_menu()`.
- The player's `Health` reports every change to `GameState.set_health()` and follows `health_changed` back, so `damage_player()` moves the wristwatch too. 0 ticks calls `game_over()`.
- Every kill adds its `score` from `EnemyData`/`BossData` (rooms emit `enemy_killed`). Killing a boss calls `win()`.
- The HUD shows the score and a PAUSED label. Winning or dying opens `ui/hud/run_end_panel.tscn` (`RunEndPanel`, placed hidden in the HUD) after a short delay: title, score, rooms cleared, run time (`GameState.run_time`, `rooms_cleared`, `rooms_total`) and Retry / Main menu. R and M still work there.
- Clearing the last combat room shows "STAGE CLEAR" and that the boss is next; entering the boss room flashes the boss's name.

## Watch unlocks
`scripts/unlocks/unlocks.gd` is the autoload `Unlocks`: unlocked watches, lifetime stats (runs, wins, best score, bosses beaten, abilities used, fastest room) and the watch picked for the next run, saved to `user://save.cfg` (delete it to reset).
- Every watch has a `WatchUnlock` `.tres` in `data/unlocks/` (id, watch, `condition`, `amount`, cryptic `hint`), listed in `data/unlocks/unlock_list.tres`. Conditions: START (Pocket Bellows), FAST_ROOM_CLEAR (Tempo Regulator: a combat room in 20 s or less, hint "Outrun the second hand."), BOSS_NO_HIT (Gearheart: no hit from entering the boss room to the kill, shield blocks count as hits, hint "Every bolt in place."), ABILITY_USES (per run, unused yet) and SEALED_CASE.
- Events: `GameState` calls `begin_run()`/`end_run()`; the Stage reports hits (`Player.hit`), ability uses, pool-room clear times and boss start/kill. A met challenge unlocks at once and `Unlocks.unlocked` shows `ui/hud/unlock_toast.tscn` (placed in the HUD).
- Sealed case: `scenes/pickups/sealed_case.tscn`, placed in a room with an `unlock` and a `chance` (only while that watch is locked). Picking it up and then winning the run unlocks the watch. One is placed in `room_07` (Gearheart, 10%).
- Screens: `ui/menu/watch_panel.gd` (`WatchPanel`) drives `watch_select_panel.tscn` (`picking`: locked cards disabled, a press starts the run) and `collectibles_panel.tscn` (all watches, locked ones as a dark silhouette with "???" and the hint, plus stats). Each has one `ui/menu/watch_card.tscn` per watch placed under `Grid`. The run's `WatchSlot` keeps only unlocked watches and starts with the picked one.

## Settings
`scripts/settings.gd` is the autoload `Settings`: master/music/effects volume and mute, fullscreen, window size (x1-x4 of 640x360, limited to the screen), VSync, show FPS (`ui/fps_counter.tscn`), screenshake strength, reduce flashes, and key bindings (`REBINDABLE`; rebinding replaces an action's first input, the rest stay). Saved to `user://settings.cfg` and applied on startup. The screen is `ui/menu/settings_panel.tscn` (tabs Audio, Video, Accessibility, Controls with reset), placed hidden in the main menu and in the HUD; the HUD's pause menu (Resume, Settings, Main menu) opens it. Esc or Back saves and closes. The HUD's controls hint follows the bindings. When the game runs embedded in the editor's Game tab (`Engine.is_embedded_in_editor()`), the editor ignores fullscreen and window size, so those two are greyed out with a note; untick "Embed Game on Next Play" in the Game tab to test them.

## Game feel
- `AudioManager` autoload (`scripts/audio/audio_manager.gd`): `AudioManager.play(&"name")` plays `assets/audio/sfx/<name>` on the `Sfx` bus (12 voices, small pitch jitter, the same sound at most every 35 ms); `music/theme` loops on the `Music` bus. Win and game over sounds come from `GameState.state_changed`.
- `ShakeCamera` (the stage's Camera2D): `Fx.shake(self, &"player_hit")` shakes by a named strength exported on the camera (player_hit, enemy_death, boss_hit, boss_phase, boss_death, ram_stun, volley, watch_ability). `ShakeCamera.shake_scale` (set by Settings) scales every shake.
- Flashes: enemies and bosses flash white when hit, the player flashes red, and `Fx.spawn()` adds the death puff and pickup flash scenes from `scenes/effects/` (`burst.gd`: grow and fade).

## How a stage plays
Everything is a real scene placed in the editor, so you can see the whole stage in the 2D view.
`scenes/stages/stage.tscn` is placed in `main.tscn`, and every room is placed in it as an instance:
- `Rooms/StartRoom` is where every run begins.
- `Rooms/Pool` holds all the combat rooms. Each run picks `rooms_per_run` (3) of them at random and plays them in shuffled order.
- `Rooms/BossRooms` holds one room per boss: `MainspringRoom` and `DaVinciRoom`. Each run picks one of them at random (seeded by `run_seed`).
- Enemies are rolled when you enter a room. Each combat room has `SpawnArea` nodes (Area2D rectangles you can see and resize in the editor) under `SpawnAreas`, and a `spawns` resource (`data/rooms/room_XX_spawns.tres`, a `RoomSpawns`): enemies per wave (`min_enemies`..`max_enemies`), `waves`, `wave_delay`, `min_player_distance`, and one `SpawnRule` per enemy type with its `weight` and `max_per_wave` for that room. Spots are random inside the areas, never inside or next to obstacles, never near the player's entry, and not on top of each other. Rooms with several waves show "WAVE n / m". Enemies placed directly under `Enemies` (like the boss) always appear.
- Room rules now: 01 small (1-2, rare mine), 02 hopper den (hoppers x3, 1 mortar max, mines), 03 2 waves (soldiers, 1 cuckoo), 04 turret-heavy (1 ballista), 05 lanes with 2 waves (ballista, soldiers), 06 arena swarm (3-5 per wave, 2 waves, hoppers x4, mines, 1 soldier), 07 mortars and cuckoos behind pillars, 08 bunker with 2 waves (1 cuckoo, 1 ballista), 09 three waves (every type).
- Pickups: each enemy has a `drop_chance` in its `EnemyData`; what drops is picked from `data/pickups/drop_table.tres` (set on the Stage). Pickups: Tick Refill (+1 tick, stays on the floor at full health), Power Spring (x2 bullet damage for 8 s) and Brass Shield (blocks the next hit). They vanish after 12 s and when you leave the room.
- Set `run_seed` on the Stage node to replay the same rooms and enemies. 0 means a new random run every time.

Rooms can be bigger than the screen. A room's size and its door are set on its `Walls` node (`RoomWalls`, a tool script): `size`, `door_side` (top, bottom, left, right) and `door_at` (0-1 along that wall). The eight wall pieces (two per side, so the door fits a gap on any side), the Floor and the Door follow live in the editor. Move `PlayerSpawn` by hand. In the stage, rooms sit 1200 px apart so big rooms don't overlap.
Only the current room runs. The stage camera (`FollowCamera`, extends `ShakeCamera`) follows the player with smoothing, leans toward the mouse (`lead_strength`, `max_lead`) and is clamped to the room's walls. The player and HUD belong to the stage, so HP carries over between rooms. Each room has a locked exit door. It opens when every enemy of every wave has died, and walking through it fades to the next room. Clearing a room refills 1 tick and has a 50% chance (`clear_drop_chance`) to drop a pickup in its centre. Beating the boss wins the run.

## Where things are
| Path | What |
|---|---|
| `ui/menu/` | Main menu (Main Scene), the settings panel, the watch-select and Collectibles panels and `watch_card`. `ui/fps_counter.tscn` is the FPS overlay. |
| `scripts/unlocks/`, `data/unlocks/` | `Unlocks` autoload (save file, stats, challenges), `WatchUnlock` and `UnlockList`, one unlock `.tres` per watch. |
| `scenes/main.tscn`, `scripts/main.gd`, `scripts/game_state.gd` | Game scene and the `GameState` autoload (state, score, health, scene switching). |
| `scenes/stages/`, `scripts/stages/` | `Stage`: all rooms placed in it, `build_run()` picks the order, plus fades and refills. |
| `scenes/rooms/` | `room_base.tscn` (floor, `Walls` with `RoomWalls`, `Door`, `PlayerSpawn`, `Obstacles`, `Enemies`, `SpawnAreas`), `start_room`, `room_01..09` (05 lanes, 06 open arena, 07 pillar field, 08 bunker, 09 cross), `boss_room`, plus `door.tscn`, `pillar.tscn` and the `low_wall_h`/`low_wall_v` cover walls (96x16). |
| `scripts/rooms/` | `Room` (spawns its waves, counts enemies, opens the door), `RoomWalls` (room size and door side), `RoomSpawns` + `SpawnRule` (the rules), `SpawnArea`, and `Door`. |
| `scenes/bosses/`, `scripts/bosses/` | `Boss` (multi-phase; a `Turret` child spins instead of the body if present), `BossData` and `BossPhase`. Bosses: The Mainspring (sways and spins, rings and spirals) and The Da Vinci Tank (`DaVinciTank`: rolls towards you, its cannon turret fires `CANNON_VOLLEY` and aimed `SALVO`s, and every `ram_interval` s it stops, shows a red arrow and rams; hitting a wall stuns it. Phase 3 turns the turret the other way with longer volleys). |
| `scenes/enemies/`, `scripts/enemies/` | `Enemy`, used by the Cog Turret (turret), Spring Hopper (fast chaser) and Steam Mortar (slow and tanky), plus `EnemyData`, `AttackData`, and `BulletEmitter` (ring, spiral, fan, cannon volley, salvo). Movement comes from `EnemyBrain` (`enemy_brain.gd`, made by every `Enemy`), tuned by EnemyData's "AI" group: flanking approach (`flank_angle_degrees`), keeping distance and circling at it (`strafe`, flips on a timer or a wall), spreading out from other enemies (`separation_radius`), smooth `acceleration`, sidestepping player bullets (`dodge_chance`), and holding fire while cover blocks the line to the player and walking around it (`needs_line_of_sight`; the mortar and mine ignore cover). `AttackData.lead_target` makes aimed shots lead a moving player (hopper, cuckoo, soldier). `TimedEnemy` (extends `Enemy`) runs a telegraphed cycle WAIT, WINDUP, attack, RECOVER with the numbers in EnemyData's "Timed attack" group; a wind-up only starts with a clear shot, at least `min_attack_distance` away, and never within 0.35 s of another enemy's wind-up, so attacks come one after another; it is used by the Cuckoo (clock house, the bird pops out and fires one fast aimed shot, bullets pass through it while hidden), Spring Mine (stationary, winds up when you are or are about to be within `trigger_range` and shows its `blast_radius`, then explodes, hurting you inside the radius, and destroys itself; effect `scenes/effects/mine_blast.tscn`), Ballista (keeps far away and backs off fast if you get close, aim line follows you, locks and blinks, then one very fast bolt from `scenes/bullets/ballista_bolt.tscn`) and Wind-up Soldier (flanks and circles, backs off before winding if you are close, stops to wind its key while taking double damage, then a 4-shot burst). |
| `scenes/player/`, `scripts/player/` | Player (move, aim, dash), `PlayerStats`, `WatchSlot` (holds the watches list and spends ticks on the active one). |
| `scenes/guns/`, `scripts/guns/` | `Gun` node and `GunData` resource. Ammo: `magazine_size` and `reload_time` in `data/guns/brass_pistol.tres` (0 = no reloading); the gun reloads on the `reload` action or by itself when empty, and the HUD's `AmmoLabel` shows it. |
| `scenes/bullets/`, `scripts/bullets/` | `Bullet`. Bullets are in group `enemy_bullets` or `player_bullets`. Walls and pillars are found with a ray along each frame's motion, because the Area2D does not report static bodies. |
| `scenes/watches/`, `scripts/watches/` | `WatchData`, the `WatchAbility` base, and the 3 watches: Pocket Bellows (1 tick, clears nearby bullets), Tempo Regulator (2 ticks, slows enemies and their bullets to 35% for 4 s), and Gearheart (3 ticks, the next 5 shots pierce and deal double damage). |
| `scenes/pickups/`, `scripts/pickups/` | `Pickup` base scene (inherited per pickup), `PickupData` (kind, amount, multiplier, duration) and `DropTable`. The player applies them in `apply_pickup()`. |
| `scenes/effects/`, `scripts/effects/`, `scripts/audio/` | One-shot effect scenes and the `AudioManager` autoload. |
| `scripts/components/` | `Health` (HP in ticks, i-frames, `shield` hits, and `spend()`, which never takes the last tick) `RngUtil` (seeded shuffle), `ShakeCamera`, `FollowCamera`, `Fx` (shake and effect helpers), and `TimeWarp` (the enemy time scale used by slow-time watches: enemies, bosses, emitters and enemy bullets multiply their delta by `TimeWarp.enemy_scale()`, and the player never does). |
| `ui/hud/` | HUD: `RunEndPanel` (win and death screen), wristwatch health (its art follows the equipped watch: `WatchData` "Wristwatch art" points to `assets/ui/wristwatch/<watch>/`), room counter, score, boss bar, messages, state label (scenes and scripts together). |
| `ROADMAP.md` | Checklist of what is left to do, grouped by month up to the June 2027 hand-in. Tick tasks off when done. |
| `docs/` | `GDD.md` (design) and `PLAYTEST.md` (playtest notes for task 15.11). |
| `data/` | `.tres` files: `player/`, `guns/`, `enemies/`, `pickups/`, `rooms/` (spawn rules), `bosses/`, `watches/`. |
| `assets/` | Placeholder PNGs and sounds plus `README.md` (sizes, pivots, sound names). |

## Adding things
- **Room:** in the editor, create a New Inherited Scene from `scenes/rooms/room_base.tscn`. Add pillars or cover walls under `Obstacles`. Under `SpawnAreas`, add `Area2D`s with the `spawn_area.gd` script and a `RectangleShape2D` where enemies may appear. Make a `RoomSpawns` `.tres` in `data/rooms/` (count, waves, one `SpawnRule` per enemy type) and set it as the room's `spawns`. Then drag the room scene into `stage.tscn` under `Rooms/Pool` and place it next to the others. A new boss room goes under `Rooms/BossRooms` with the boss placed under `Enemies`.
- **Enemy:** a new `EnemyData` `.tres` with its `AttackData`, a scene in `scenes/enemies/`, and art at `assets/sprites/enemies/<name>.png`.
- **Boss:** a new `BossData` `.tres` with one `BossPhase` per phase. Each phase has its own `AttackData` and a `start_fraction` saying at what share of HP it begins. Also add a scene in `scenes/bosses/` and art at `assets/sprites/bosses/<name>.png`.
- **Pickup:** a new `PickupData` `.tres` in `data/pickups/`, a scene inherited from `scenes/pickups/pickup.tscn` with its PNG, then add it to `drop_table.tres`. A new kind also needs a case in `Player.apply_pickup()`.
- **Watch:** a new `WatchData` `.tres` in `data/watches/`, an ability scene whose root extends `WatchAbility` (`activate(data, user)`), and an icon in `assets/ui/watches/`. Then add the `.tres` to `watches` on the Player's `WatchSlot`, make a `WatchUnlock` `.tres` in `data/unlocks/` and add it to `unlock_list.tres`, and place a `watch_card.tscn` with that unlock under `Grid` in both `watch_select_panel.tscn` and `collectibles_panel.tscn`.
- **Challenge:** a new `Condition` in `WatchUnlock` (and its rule in `met_by()`), a `note_*` function in `Unlocks` that calls `_check()`, and the event that calls it.

## Status (Dec 2026)
- Done: player movement, shooting and dash, the wristwatch HP bar, 3 watches (Pocket Bellows, Tempo Regulator, Gearheart), 7 enemy types (Cog Turret, Spring Hopper, Steam Mortar, Cuckoo, Spring Mine, Ballista, Wind-up Soldier), room flow with locked doors (start room, 3 random rooms out of 9, then a boss room), random enemies per room, and the first boss, The Mainspring, with 3 phases that get faster. Game loop (task 15.11): GameState with score, pause, game over, win and restart.
- Pickups (tick refill, damage boost, shield) and 9 combat room layouts.
- Also done: main menu, random enemy spawns with per-room rules and waves, second boss The Da Vinci Tank, polish (screenshake, hit flashes, placeholder sounds and music), settings screen with saved options and key rebinding.
- Watch unlocks: save file, 2 challenges, sealed case, watch-select and Collectibles screens, unlock toast.
- In progress (bigger rooms + run flow): bigger rooms and the follow camera are on trial in `start_room` (832x480), `room_06` (1120x640, door right) and `room_07` (960x560, door left). Win and death screens and the stage-clear step are done. Still to do: resize the other 7 combat rooms and the boss rooms once the feel is approved (`resize` by setting `Walls.size`/`door_side`, scaling pillars and spawn areas, and moving `PlayerSpawn` opposite the door).
- Smarter enemy AI (Dec 2026): flanking, keeping distance, strafing, separation, line of sight, bullet dodging (hopper), staggered wind-ups and leading shots, all tuned in `data/enemies/`.
- Next: more watches and challenges, the clockwork/Renaissance theme pass for the other enemies, more bosses, then finding or choosing watches during a run instead of switching with 1-3.
