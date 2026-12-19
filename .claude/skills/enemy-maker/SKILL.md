---
name: enemy-maker
description: Make, change or check an enemy in Clockwork Bullet Hell (clockwork-bullet-hell/). Use for any task that adds an enemy type, changes an enemy's stats, movement, attack, bullet pattern, sprite or hitbox, puts an enemy into rooms or the test arena, or asks whether the enemies are still valid. Covers the enemy rules, the Enemy Tools dock and the headless create/check commands.
---

# Enemies in Clockwork Bullet Hell

The game is in `clockwork-bullet-hell/` (Godot 4.7). Read its `PROJECT.md` first as usual; this skill is only about normal enemies (bosses are `scenes/bosses/` + `BossData`, not covered here).
The tools live in `clockwork-bullet-hell/addons/enemy_tools/` (editor plugin "Enemy Tools", enabled in `project.godot`).

## The rules an enemy must follow
- An enemy is **two files**: `scenes/enemies/<id>.tscn` (a placed scene, visible in the 2D editor) and `data/enemies/<id>.tres` (its `EnemyData` with an `AttackData` sub-resource). All numbers live in the `.tres`, never in scripts.
- The scene root is a `CharacterBody2D` in group `enemies`, collision layer value 4 (enemies), mask 35 (world + player + water; flyers 2), `motion_mode` floating, with an existing enemy script and `data` set. Children: `CollisionShape2D` (a `CircleShape2D`, the hitbox, smaller than the art), `Body` (`Sprite2D` with the PNG), `Health`, `BulletEmitter`, plus the nodes its script needs (below).
- **No new AI.** Movement is EnemyBrain tuned by EnemyData's "Movement"/"AI" numbers; the dock's presets copy them from an existing enemy: `chaser` (Spring Hopper), `skirmisher` (Wind-up Soldier), `holder` (Cog Turret), `heavy` (Steam Mortar, ignores cover), `sniper` (Ballista), `stationary`.
- **Attack** = one of the existing scripts: `shooter` (`enemy.gd`: fires its pattern list in a loop while it sees the player), `burst` (`windup_soldier.gd`: stops, winds a `Key`, double damage, then `salvo_shots` aimed shots), `popout` (`cuckoo.gd`: needs a `Bird`, never moves, one aimed fan), `sniper` (`ballista.gd`: needs an `AimLine`, one fast bolt), `mine` (`spring_mine.gd`: needs `BlastRadius` and `wound_texture`, never moves, explodes). Something truly new needs a new script that extends `Enemy` or `TimedEnemy`; add it to `enemy_kinds.gd` then.
- Patterns (`BulletEmitter.Pattern`): ring, spiral, fan, cannon_volley, salvo. Bullets are `scenes/bullets/enemy_bullet.tscn` (or `ballista_bolt.tscn`).
- **Size class** (`EnemyData.size_class`, from `assets/README.md`): small 20-24 px, medium 24-32, big 32-48. Art is a PNG at `assets/sprites/enemies/<id>.png`; until it exists the scene shows a class placeholder (`spring_mine`, `steam_mortar` or `cog_turret`.png). Never draw art in code. Add a row for a new PNG to `assets/README.md`.
- An enemy only shows up in runs once a room's `data/rooms/<room>_spawns.tres` has a `SpawnRule` for it (weight, `max_per_wave`), and in the test arena once a `DevPickRow` for it is placed under `EnemyList/Enemies` in `ui/menu/dev_panel.tscn`.
- There is no contact damage for normal enemies (only bosses have it, in `BossPhase`).

## Art and animation
Art follows the **pixel-art** skill (palette, outline, shading, size class). Enemy art is one sheet per enemy at `assets/sprites/enemies/<id>.png`: rows = animations (row 0 `idle`, row 1 `walk`, later `shoot`, `hurt`, `death`), columns = frames (4 for now), no padding, each frame the enemy's canvas size.
- `Body` stays a `Sprite2D` (code and the checker expect it) with `hframes`/`vframes` set to the sheet's columns/rows. The checker divides the texture by them for the size check.
- An `AnimationPlayer` named `Anim` on the root, its `AnimationLibrary` embedded in the scene: one animation per row with a discrete value track on `Body:frame`, `idle` on autoplay. Timing: idle 0.3 s per frame, walk about 0.12-0.14 s. `enemy.gd` plays `walk`/`idle` by itself when `Anim` exists (speed follows `TimeWarp`, flips by `velocity.x`), so no new code per enemy.
- A `Shadow` `Sprite2D` before `Body`, at the feet: `assets/sprites/effects/shadow_small.png`, `self_modulate` alpha 0.4.
- Extra parts (`Key`, `Bird`, `AimLine`, `BlastRadius`) stay separate sprites. Add or update the enemy's row in `assets/README.md` (size, frames, rows).

## Designing a good enemy
- **One readable idea per enemy**: how it moves + one attack the player learns in a room or two. A new enemy must differ from the existing 8 in role (what it forces the player to do), not just in numbers.
- **Telegraph every dangerous attack**: wind-up of at least 0.35 s (squash, key spin, aim line, blink), longer for big bursts. Bullets never appear off-screen or point-blank without warning.
- **Bullets read first**: enemy bullets use only the reserved bullet colours (reds/oranges) and 8-12 px; keep those colours off enemy bodies. Prefer fewer, slower, patterned bullets over many fast ones; bullet speed about 80-210 for normal shots (turret 82, hopper 121, cuckoo 209); only a telegraphed sniper shot goes faster (ballista 510).
- **Budget**: a room's danger is roughly enemies x shots per second. When adding a tough enemy, give it `max_per_wave` 1 in the room spawns, or lower `max_enemies`.
- Theme: clockwork and Renaissance mechanical inventions (Da Vinci) with springs, gears, keys, bellows. Never copy Enter the Gungeon enemies (no living bullets or shells, no gun-people).

## Making an enemy
In the editor (what Yasin uses): the **Enemies** dock (top right, next to Rooms). Fill in name, size, hitbox, movement, speed, keep distance, attack, pattern(s), count, spread, bullet speed, fire rate, damage, lead, wind-up/cooldown, HP, score, cogs, drop chance and optionally a PNG. The **live preview** shows the sprite at 3x with the hitbox circle, the size class range, where the first pattern's bullets go and the keep distance. Select the rooms it should spawn in (Ctrl+click), set weight and max per wave, keep "Add to the test arena list" ticked and press **Create enemy**. It writes both files, registers it, opens the scene and checks it.

Headless (what Claude uses), from `clockwork-bullet-hell/`. The commands are scenes (not `-s` scripts) so the game's autoloads exist:
```powershell
& $godot --headless --path . res://addons/enemy_tools/cli_new_enemy.tscn -- --name "Tin Beetle" --size small --move chaser --attack burst --hp 8 --speed 80 --keep 70 --count 3 --bullet-speed 150 --lead 0.3 --windup 0.45 --cooldown 1.6 --rooms room_03,room_06 --max 2
& $godot --headless --path . --import
```
Other flags: `--id`, `--sprite res://...png`, `--hitbox`, `--score`, `--cogs`, `--drop`, `--patterns ring,spiral` (shooters only), `--spread`, `--interval`, `--damage`, `--bullet ballista_bolt`, `--spin`, `--rooms all`, `--weight`, `--no-arena`. Then tune the new `.tres` in place. `$godot` is the Godot console exe (see "Finding Godot" in the room-maker skill). Cloud sessions have no Godot: write the two files by hand from an existing enemy and ask Yasin to run the check, or use a Remote Control session on his PC. Files written from PowerShell must be UTF-8 **without BOM**.

## Checking
Run after every enemy change and before committing:
```powershell
& $godot --headless --path . res://addons/enemy_tools/cli_check_enemies.tscn
```
Exit code 1 means an error. In the editor: the dock's **Open enemy** (the edited scene, unsaved changes included) and **All enemies**; double-click a line to jump to the node.

What it checks: the scene loads and its root is an `Enemy`; `EnemyData` in `data/enemies/` with an `AttackData`, bullet scene, damage and speed; group and collision layers; a circle hitbox no bigger than the sprite; `Health`, `BulletEmitter` and the nodes its attack script needs; sprite size against the size class (or that it is still a placeholder); HP, speed, strafe and keep distance; timed numbers (wind-up, cooldown, lock time, mine radius); a burst enemy's `min_attack_distance` must stay below `keep_distance - 20` or it never fires; shooters' pattern counts; that some room spawns it and the test arena lists it; `.tres` files no scene uses.

## When you change the enemy system
The tool mirrors runtime code: `Enemy`, `TimedEnemy` and its subclasses (child node names), `EnemyBrain` (`DISTANCE_BAND`), `BulletEmitter.Pattern`, `RoomSpawns`/`SpawnRule` (file format) and `DevPanel` (rows under `EnemyList/Enemies`). Change `addons/enemy_tools/` along with them, and update this file and `PROJECT.md`.
