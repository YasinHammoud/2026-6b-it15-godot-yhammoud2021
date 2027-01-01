# Current enemies and role gaps

Scope: normal enemies on floors 1 to 3, read from code and data on Dec 25, 2026 (nothing was run or changed), measured against published design advice. Local sources are given as `file:line`, relative to `clockwork-bullet-hell/`. "(d)" = a default from `scripts/enemies/enemy_data.gd` or `attack_data.gd`, because the `.tres` leaves the value out. "Inference" marks my own reading.

## What does each of the 20 current enemies do?

### Takeaway
All 20 are bullet shooters or timed hazards that fight at their own distance; 17 of 20 extend `TimedEnemy` and have a warning, 3 (Cog Turret, Spring Hopper, Steam Mortar) use the plain `Enemy` loop and have none. Floor 1 has all the small, fast and dodging enemies; floors 2 and 3 have none.

### Cited Findings

**How to read the table**
- Size = `size_class` / drawn frame px / hitbox radius px. Player walks 120 px/s, dashes 330 (`data/player/player_stats.tres:8-9`).
- Keep = distance it tries to hold. Warn = `windup_time`. Cycle = warn + recover + cooldown (my sum; the first wait is randomised, and `ATTACK_GAP` 0.35 s can delay it, `scripts/enemies/timed_enemy.gd:12,102`).
- Max = `max_per_wave` in normal fight rooms (0 = no limit). A range means it differs per room.
- Damage is 1 tick (d, `attack_data.gd:13`) for all except Mirror Sentry (3).
- Numbers come from `data/enemies/<id>.tres`; behaviour from `scripts/enemies/<id>.gd`; hitboxes from `scenes/enemies/<id>.tscn`.

**Floor 1: The Master's Workshop (8)**

| Enemy | HP | Size | Speed / keep | Movement | Attack | Warn / cycle | Max | What it makes the player do |
|---|---|---|---|---|---|---|---|---|
| Cog Turret | 15 (d) | medium (d) / 32 / 11 | 30 (d) / 130 (d) | circles slowly at mid range | loops ring of 10, two-arm spiral of 12 steps (24 bullets), fan of 3; speed 82.5; every 2.0 s, +2.5 s after a spiral | **none** / 2.0 | 0, 1 or 2 | weave through mixed patterns |
| Spring Hopper | 6 | small / 20 / 7 | 75 / 50 | rushes in, flanks at 50 deg, circles, dodges shots (45%) | aimed fan of 3, speed 121, lead 0.3 | **none** / 1.3 | 0 (1 in rooms 12, 13) | track a fast target close by |
| Steam Mortar | 25 | medium (d) / 28 / 13 | 15 / 200 | slow, far, fires without line of sight | ring of 22, then three-arm spiral (14 steps, 42 bullets); speed 66 | **none** / 2.2 | 0, 1 or 2 | move through dense slow bullets; cover does not stop it from firing |
| Wind-up Soldier | 12 | small / 24 / 7 | 32 / 110 | flanks, circles, stands still to fire | 4 aimed shots 0.12 s apart, speed 132, lead 0.4 | 1.0 / 3.8 | 1 or 2 | punish the wind-up (takes double damage) |
| Tin Beetle | 8 | small / 22 / 7 | 80 / 70 | as Hopper, dodges (45%) | 3 aimed shots, speed 150, lead 0.3 | 0.45 / 2.55 | 2 | shoot a fast circler during its short stop (double damage) |
| Cuckoo | 7 | medium (d) / 24 / 10 | 0 | never moves; bullets pass through it while hidden | 1 aimed shot, speed 209, lead 0.5 | 0.5 / 3.2 | 1 or 2 | time shots to a 1 s window |
| Ballista | 14 | medium (d) / 24 / 10 (engine default) | 12 / 260 | backs off at 3x speed inside 143 px | aim line, then one bolt, speed 510 | 1.2 (locks last 0.35) / 3.4 | 1 | leave the line after it locks |
| Spring Mine | 5 | small / 20 / 7 | 0 | never moves | arms within 80 px, blast radius 56 px; **no bullets**; hurts other enemies for 8 | 0.8 / once | 1 or 2 | keep off a spot, or set it off near enemies |

**Floor 2: The Siege Loft (6)**

| Enemy | HP | Size | Speed / keep | Movement | Attack | Warn / cycle | Max | What it makes the player do |
|---|---|---|---|---|---|---|---|---|
| Aerial Screw | 14 | medium (d) / 32 / 10 | 45 / 120 | **flies** over cover and circles; hovers to fire | 3 rings of 10, speed 60, each turned half a gap | 0.7 / 3.7 | 1 or 2 | re-find the gap ring by ring, cover does not hold it back |
| Organ Gun | 26 | big / 40 / 13 | 20 / 170 | slow, stands still to fire | 3 rows of 5 parallel bullets, turning 22 deg per row, speed 105 | 0.9 (locks last 0.3) / 4.1 | 1 | sidestep a sweeping row |
| Pavise Automaton | 18 | medium (d) / 28 / 9 | 26 / 120 | walks behind a shield (110 deg arc, turns 2.2 rad/s) | 2 aimed fans of 5, speed 92; shield stops turning | 0.6 / 3.2 | 1 or 2 | walk round it while it is planted |
| Scythed Chariot | 14 | medium (d) / 32 / 10 | 40 / 120; charge 240 for 0.75 s | skirmishes, then charges straight | drops a pair of slow side bullets (speed 55) every 0.1 s, so it leaves a lane | 0.8 (locks last 0.25) / 4.1 | 1 or 2 | leave the arrow's line, then stay out of its lane |
| Mirror Sentry | 7 | medium / 28 / 9 | 20 / 200 | slow, keeps far | beam, 70 deg sweep in 2.2 s, **3 damage** once; cover blocks it, a dash goes through | 1.0 (locks last 0.3) / 5.9 | 1 | use cover or dash, or kill it first |
| Drum Major | 20 | medium / 28 / 10 | 24 / 140 | slow | ring of 10, speed 75; other timed enemies within 110 px wait 1.5x faster | 0.5 / 1.8 | 1 | kill it first (**only support enemy**) |

**Floor 3: The Castle Clock (6)**

| Enemy | HP | Size | Speed / keep | Movement | Attack | Warn / cycle | Max | What it makes the player do |
|---|---|---|---|---|---|---|---|---|
| Water Bearer | 16 | medium / 28 / 9 | 28 / 140 | slow, stands to pour | 3 streams (50 deg) of 7 drops, speed 115 | 0.7 (locks last 0.15) / 4.1 | 2 | stand between long lines |
| Hour Figure | 18 | medium / 28 / 10 | 105, only in the first 40% of each 0.6 s beat (about 42 average, my estimate) / 125 | steps on the shared clock | 12 bullets clockwise, twice round, speed 130 | 0.6 / every 7 beats = 4.2 s | 2 | move with the clock; all figures strike together |
| Lantern Keeper | 15 | medium / 28 / 9 | 38 / 115 | flanks and circles | 6 lamps fly off one by one, each aimed, speed 165 | 0.7 / 4.5 | 2 | keep moving through 6 aimed shots |
| Clock Scribe | 28 | big / 40 / 13 | 14 / 190 | very slow | writes a wall of 13 places with a 2-wide gap (11 bullets), then it flies at 175 | 0.6, plus the visible writing / 4.6 | 1 | get to the one gap |
| Candle Clock | 24 | big / 40 / 13 | 0 | never moves | aimed fan of 3, speed 120; pause shrinks 2.4 to 0.8 s over 20 s | 0.5 / 3.0 down to 1.4 | 1 | kill it before it burns down |
| Peacock Fountain | 18 | medium / 32 / 10 | 22 / 130 | slow | 2 fans of 15 places over 140 deg, two 2-wide gaps each (11 bullets), speed 100 | 0.9 / 4.3 | 2 | change gap between two fans |

**Behaviour facts worth checking against**
- The Spring Mine's data has a ring of 8, but its script never fires it: `_on_attack` only calls `_explode()` (`scripts/enemies/spring_mine.gd:50-79`).
- Normal enemies have no contact damage; that is reserved for bosses (`../.claude/skills/enemy-maker/SKILL.md`, rules section). The Chariot says the same (`scythed_chariot.gd:7`).
- Only Hopper and Beetle have a `dodge_chance` (`spring_hopper.tres:34`, `tin_beetle.tres:35`); all others have 0 (d, `enemy_data.gd:43`).
- The Drum Major hurries only `TimedEnemy` types and not other drums (`drum_major.gd:39-42`), and only their waiting time, never the warning (`timed_enemy.gd:68-70`). The Hour Figure strikes on the clock, so the drum could not make it strike more often.
- The project's own rule asks for a warning of at least 0.35 s on every *dangerous* attack (`SKILL.md`, "Designing a good enemy"). The three plain shooters have no such code: `enemy.gd` and `bullet_emitter.gd` fire on a timer.

### Inferences
- No enemy on floor 2 or 3 is in the small size class. The lowest health is 7 on floor 2 (Mirror Sentry) and 15 on floor 3 (Lantern Keeper).
- Apart from the Chariot's charge, nothing on floors 2 and 3 can catch or crowd a walking player.

### Gaps
- Feel (what players really do) is inferred from code. No playtest data was used.

## Which boss mechanics should new enemies not repeat?

### Takeaway
Bouncing bodies, bombs with rings, building helpers, floor currents, sword swings, hanging-then-released bullets and falling objects already belong to bosses.

### Cited Findings
Source: header comments of `scripts/bosses/<id>.gd`; health from `data/bosses/<id>.tres`.

| Floor | Boss (HP) | Own mechanics |
|---|---|---|
| 1 | The Mainspring (180) | sways and spins; rings and spirals |
| 1 | The Loose Gears (210) | three gears bounce off walls on one health bar; two lock, burst apart and throw a ring; later they charge |
| 1 | The Toolmaker (200) | marked hammer slam with gapped ring; thrown gear that sticks in the wall and flies back; **builds Beetles and Hoppers** unless the half-built one is shot |
| 2 | The Da Vinci Tank (330) | turning cannon volleys; telegraphed ram, stunned by walls; ring from the crash |
| 2 | The Ornithopter (300) | flies out of reach, **drops bombs that burst into rings**, marked landing, wind that bends player shots |
| 2 | The Giant Crossbow (360) | slides on a track, slow-turning bow, 1 to 3 heavy bolts of 2 damage, arm-tip fire |
| 2 | The Mechanical Knight (390) | front shield, sword swings and thrusts, rides lanes past the player |
| 3 | The Elephant Clock (450) | chime rings; **rolling, bouncing balls** that ring until shot |
| 3 | The Musical Boat (450) | instruments with own patterns; notes that move and rest on the beat, then all turn at the player |
| 3 | The Water Wheel (480) | current that carries the player; sweeping bucket streams; gapped waves; splash on dry floor |
| Top | The Master Mechanism (600) | hour strikes, pin rows, falling numerals, moving hands, copy of the player (`PROJECT.md`, Dec 19 status line on the final boss) |

- Design direction: "bullet-hell shooters first (patterns, rings, rows); keep charging and melee rare so the bosses stay unique" (`docs/GDD.md:74`).

### Inferences
- Overlap is a matter of degree: floor 2 already has a small shield bearer and a small charger next to the Knight and the Tank. A simpler version of a boss idea has been accepted before, ideally on the same floor as a preview.
- A summoner on floor 1 would sit closest to the Toolmaker; a bomb-dropping flyer on floor 2 closest to the Ornithopter; a bouncing roller on floors 1 and 3 closest to the Gears and the Elephant Clock.

### Gaps
- None that matter for enemy design; exact boss numbers per phase were not copied.

## Which enemies on a floor feel alike, and which roles are missing?

### Takeaway
Floor 1 is the most varied. Floor 3 is the most alike: all six stand still (or stop) at 115 to 190 px and ask the player to read a pattern. Missing on both upper floors: small and fast, swarm, lasting area denial by a normal enemy, ambusher, splitter, linked pair, healer/protector.

### Cited Findings

**Role coverage** (yes = a type exists; sources are the tables above)

| Role | Floor 1 | Floor 2 | Floor 3 |
|---|---|---|---|
| Fast and small | yes (Hopper, Beetle) | **no** | **no** |
| Weak filler / swarm (comes in groups) | partly (Hopper has no cap in most rooms) | **no** | **no** |
| Flying over cover and water | **no** | yes (Aerial Screw) | **no** |
| Support (makes others stronger) | **no** | yes (Drum Major) | **no** |
| Healer / protector of others | **no** | **no** | **no** |
| Summoner | **no** (boss only) | **no** | **no** |
| Area denial | yes (Spring Mine, once) | partly (Chariot's lane, Mirror beam) | **no** lasting one (Water Bearer's lines pass) |
| Trail | **no** | yes (Chariot, only while charging) | **no** |
| Splitter / effect on death | partly (Mine explodes when shot) | **no** | **no** |
| Ambusher (hidden, appears) | partly (Cuckoo hides, but in plain sight) | **no** | **no** |
| Linked pair | **no** | **no** | **no** (Hour Figures share a clock only) |
| Shield / flank | **no** | yes (Pavise) | **no** |
| Sniper / single big threat | yes (Ballista) | yes (Mirror Sentry) | **no** |
| Charger | **no** | yes (Chariot) | **no** |
| Heavy anchor | yes (Mortar) | yes (Organ Gun) | yes (Scribe, Candle Clock) |
| Kill-first timer | **no** | yes (Drum Major) | yes (Candle Clock) |
| Reacts to the player's shots | dodge only | shield only | **no** |

**Water**
- All 11 castle fight rooms contain water (`water_channel` in each `scenes/rooms/castle_01..11.tscn`). Walkers cannot cross it, flyers and bullets can (`PROJECT.md:161`). Floor 3 has no flyer, so nothing uses that today.

### Inferences
**Pairs that feel alike**
- Floor 1: Spring Hopper and Tin Beetle. Same flank angle, strafe, dodge and acceleration; speed 75 vs 80. The real difference is the Beetle's stop with double damage. Wind-up Soldier is a slower version of the same burst script (`tin_beetle.tscn:3` uses `windup_soldier.gd`). Cog Turret and Steam Mortar are both slow ring-and-spiral loops.
- Floor 2: the most distinct set. Closest pair: Aerial Screw and Drum Major (both slow rings of 10 at 60 and 75 px/s), separated by flying and the boost.
- Floor 3: Water Bearer, Clock Scribe and Peacock Fountain all ask "find the gap in a formation"; Lantern Keeper and Candle Clock both ask "sidestep aimed shots". Hour Figure moves differently but still ends in a radial pattern.

**Priority of gaps**
1. Floor 3: one fast, small, low-health type that comes in twos or threes. It breaks up the stand-and-read rhythm.
2. Floor 3: a flyer or water user. It is the only floor where the room itself (water) gives such an enemy a reason to exist.
3. Floor 2: a small filler enemy, which also gives the Drum Major something worth boosting. If it extends plain `Enemy` the drum will not affect it.
4. Any floor: linked pair, splitter, and support other than the drum. None exists, and no boss owns the linked pair (the Loose Gears share health, not a line between them).
5. Floor 1 has 8 types and needs the least. Missing there: support, flyer, shield.

### Gaps
- "Feels alike" is a judgement from data, not from players.

## How do room mixes work, and how different are the rooms?

### Takeaway
Each room rolls single enemies by weight, with a cap per type. There are no fixed groups. On floors 2 and 3 every room lists all six types, so rooms differ only by small weight shifts, and a normal wave shows only about 2 to 3 types.

### Cited Findings
- `RoomSpawns.roll_wave()` draws a count between min and max, then picks each enemy by weight among types below their cap (`scripts/rooms/room_spawns.gd:20-57`). Nothing links one pick to another. Defaults: 2 to 4 enemies, 1 wave (`room_spawns.gd:7-10`); weight 1, no cap (`spawn_rule.gd:7-9`).
- Floors 2 and 3 only allow their own six types (`data/stages/stage_2_enemies.tres`, `stage_3_enemies.tres`, `natives`). `guest_share` is 0.25 but there are no guests, so it does nothing. Floor 1 has no pool.
- Floor 1: 15 rooms, each lists 4 to 8 of the 8 types, so rooms really differ (e.g. room 04 has 4 types, rooms 09 and 15 have all 8). Weights are nearly all 1.

| | Floor 2 (11 rooms) | Floor 3 (11 rooms) |
|---|---|---|
| Types listed per room | 6 of 6, always | 6 of 6, always |
| Weights used | 1, 2 or 3 | 1, 2 or 3 |
| Enemies per wave | 2-3 (6 rooms), 2-4 (2), 3-4 (3) | 2-3 (3), 2-4 (5), 3-4 (1), 3-5 (2) |
| Waves | 1 (4 rooms) or 2 (7) | 1 (2 rooms) or 2 (9) |
| Caps | Organ Gun, Mirror Sentry, Drum Major always 1; Screw, Pavise, Chariot 1 or 2 | Scribe and Candle Clock always 1; the rest always 2 |
| Bell rooms | 3, then 4-5, then 6 enemies, one wave each | same |

**Share of picks per room** (my calculation: 20,000 simulated waves per room from the `.tres` values, not run in the game)

| Type | Lowest to highest share |
|---|---|
| Aerial Screw | 9 to 31% |
| Organ Gun | 10 to 17% |
| Pavise Automaton | 10 to 32% |
| Scythed Chariot | 10 to 30% |
| Mirror Sentry | 9 to 18% |
| Drum Major | 9 to 18% |
| Water Bearer | 9 to 26% |
| Hour Figure | 17 to 25% |
| Lantern Keeper | 9 to 27% |
| Clock Scribe | 8 to 15% |
| Candle Clock | 8 to 15% |
| Peacock Fountain | 16 to 28% |

- Average number of different types in one wave (same calculation): floor 1 1.4 to 3.4, floor 2 2.3 to 3.2, floor 3 2.2 to 3.3. The last bell round reaches 4.7 (floor 2) and 4.3 (floor 3).
- Some rooms have identical spawn rules: siege 07 = siege 10; castle 07 = castle 10; castle 01 = castle 11 (same weights, caps, counts and waves).

### Inferences
- A room's identity on floors 2 and 3 comes from its layout, not its enemies. Leaving 2 or 3 types out per room would make rooms differ more than new weights would.
- Adding a 7th and 8th type to every room would thin all shares and make rooms even more alike. New types fit better in chosen rooms, with some old ones removed there.
- A swarm cannot be expressed today: a rule spawns one enemy per pick, and each uses up one place of the 2 to 4. It needs a group size on `SpawnRule`. The same holds for a linked pair and for "always with" groups.
- A Drum Major can roll with nobody near to boost, for the same reason.

### Gaps
- Real frequency in play also depends on which rooms a floor picks; that was not simulated.

## Which behaviours are cheap to build, and which need new systems?

### Takeaway
Anything that is "move with EnemyBrain, warn, fire a new formation" is one short script on `TimedEnemy`. Splitters and summoners need one small addition to `Room`; swarms and pairs need a group rule in the spawn data; ambush, lasting floor areas and homing enemy bullets need new parts.

### Cited Findings
- `TimedEnemy` gives the wait, warning, attack and recovery cycle, with hooks `_on_wait/_on_windup/_on_attack/_update/_move` (`timed_enemy.gd:3-6,108-125`). Existing subclasses are 25 to 113 lines.
- `BulletEmitter.fire(angle, from, speed_scale)` fires one bullet from any point and returns it (`bullet_emitter.gd:75`). The Clock Scribe already uses this to hang bullets and launch them later (`clock_scribe.gd:60,72-76`).
- Flying = collision mask 2 plus clamping to the room (`aerial_screw.tscn:57`, `aerial_screw.gd:28-31`).
- Room clearing counts enemies through the private `Room._track()` (`room.gd:234-240`). An enemy added later is not counted. The Toolmaker's helpers use this on purpose (`build_yard.gd`, header and `_on_finished`).
- On death, `died` is emitted and the count drops at once; at 0 the next wave starts or the doors open (`enemy.gd:83-89`, `room.gd:243-252`).
- `Bullet` has `bounces` for walls, usable by any bullet (`bullet.gd:27,121-135`). Its `homing` turns only toward the group `enemies` (`bullet.gd:90-104`), so enemy bullets cannot home on the player yet.
- Hazards run on the shared clock and are placed in rooms, not made by enemies (`scripts/hazards/hazard.gd:4-9`). Enemies already step away from anything in the group `hazards` (`enemy_brain.gd:175-181`).

**Build cost per missing role** (inference from the code above)

| Behaviour | Cost | What it needs |
|---|---|---|
| Small fast filler | data only | `cli_new_enemy` with the chaser preset; no script |
| New formation or rhythm shooter | low | one `TimedEnemy` script |
| Second flyer | low | copy the Aerial Screw's movement; different attack |
| Bouncing shot | low | set `bounces` on bullets returned by `fire()` |
| Bullet trail while moving | low | the Chariot's timer, without the charge |
| Death burst | low | override `_on_died()`, fire a ring before the parent call; needs a visible sign that it will happen |
| Support (heal, shield, speed) | low to medium | the drum's group-and-radius loop; healing needs a method on `Health` checked |
| Splitter | medium | a public "add enemy" method on `Room`, called **before** the parent's `died`, or the room may clear too early |
| Summoner | medium | the same method, a limit on living helpers, and no reward for them (else farming) |
| Swarm | medium | a group size on `SpawnRule`, in `roll_wave()` and both editor tools |
| Linked pair (line between two) | medium | spawn as a group, plus a line-touch check; the Mirror Sentry's `_touches()` is a model |
| Ambusher | medium | hidden state: `take_hit` refused as in the Cuckoo, a sign on the floor, and fair handling by aim assist, homing and the last-enemy arrow |
| Lasting floor area (oil, steam) | medium to high | a new scene that hurts or slows, is cleared with the room, and that `EnemyBrain` avoids |
| Homing enemy bullet | medium | a second target in `Bullet._steer()`, plus a clear look for it |
| Mimic (looks like a room object) | high | new state, art per floor and codex handling |

- Every new enemy also needs: scene, `.tres`, spawn rules, test arena row, codex slot, lore in English and German, and art (`SKILL.md`; `docs/superpowers/specs/2026-12-20-floor-enemies-design.md:66-69`).
- Ideas already written down but not built: Pendulum Warden and Music Box Dancer (floor 1), Clockwork Pigeon flying in a V and dropping bullets in a line (floor 2) (`docs/GDD.md`, "Recommended new enemies", from line 282).

### Inferences
- One `SpawnRule` group size plus one public `Room` method would unlock five missing roles: swarm, pair, V formation, splitter, summoner.

### Gaps
- Costs are estimates from reading; nothing was prototyped.

## What do design sources say about building enemy sets?

### Takeaway
Sources agree on three points: every type should demand a different response, simple enemies should fill out harder ones, and attacks must be readable. None of the sources read gives a fixed number of types per fight.

### Cited Findings
**Distinct roles**
- Enemies that differ only in speed, damage and health do not ask for different decisions; a few distinct traits and an obvious or learnable function do (Harvey Smith, 1999) — [Game Developer](https://www.gamedeveloper.com/design/designing-enemies-with-distinct-functions)
- His examples include a slow, almost harmless enemy that leaves hazards behind (Defender's bomber) and one that heals others (Quake 2's medic) — [Game Developer](https://www.gamedeveloper.com/design/designing-enemies-with-distinct-functions)
- More than one enemy with the same function is redundant; a recolour is not a new enemy (Alexander Brazie) — [Game Design Skills](https://gamedesignskills.com/game-design/enemy-design/)
- Four roles by Mike Birkhead: Emphasizers (reward one mechanic; most of the cast), Enforcers (require one mechanic; rare and obvious), Challengers (tough, complex), Smashers (simple, weak, used often). One learnable trick per enemy — [Birkhead](https://icewyrmgames.github.io/research/designing-enemies-how-i-learned-to-stop-worrying-and-love-the-mvc)

**Mixing**
- Bullet-hell levels usually combine pressure enemies (keep you moving), area denial (block space) and direct challenge (test precision) — [Boghog's shmup 101](https://shmups.wiki/library/Boghog's_bullet_hell_shmup_101)
- Start with a core of high-priority enemies and add weak "popcorn" ones on top. Avoid several high-health enemies at once, because the player no longer knows which to shoot first — [Boghog's shmup 101](https://shmups.wiki/library/Boghog's_bullet_hell_shmup_101)
- Aimed shots force movement, fixed patterns make that movement harder; mixing both works well — [Boghog's shmup 101](https://shmups.wiki/library/Boghog's_bullet_hell_shmup_101)
- Monolith, the closest game here (bullet-hell roguelite): as many clearly different behaviours as possible; groups mix light filler with enemies that make you stop and think; dense patterns are mostly kept for bosses, regular enemies are about predicting behaviour — [Game Developer](https://www.gamedeveloper.com/design/mixing-bullet-hell-shmup-with-roguelike-in-team-d-13-s-i-monolith-i-)
- Birkhead: Smashers often accompany others and add volume without much complexity — [Birkhead](https://icewyrmgames.github.io/research/designing-enemies-how-i-learned-to-stop-worrying-and-love-the-mvc)

**Readability**
- An attack's look should reliably predict its result, and damage should match how dangerous it looks. Learning two patterns at once is hard, so combine enemies the player has already met alone (Alex Kubodera, about action RPGs) — [Game Developer](https://www.gamedeveloper.com/game-platforms/designing-for-difficulty-readability-in-arpgs)
- Every attack has a tell, and stronger attacks have clearer ones. In the melee games studied, enemies attack about every 2 to 3 s and not all at once (Bart Vossen) — [Game Developer](https://gamedeveloper.com/design/enemy-design-and-enemy-ai-for-melee-combat-systems)
- Group bullets in lines or clear shapes; stray single bullets feel unfair. Area denial should not close off large parts of the screen — [Boghog's shmup 101](https://shmups.wiki/library/Boghog's_bullet_hell_shmup_101)

### Inferences
**The current set against this advice**
- By Birkhead's roles, floors 2 and 3 have many Emphasizers and Challengers but no Smasher. This is the clearest gap that several sources point to independently (Birkhead, Boghog, Monolith).
- By Boghog's three jobs, floor 3 is heavy on direct challenge, has some pressure (Lantern Keeper, Candle Clock), and almost no area denial.
- `ATTACK_GAP` already staggers attacks as Vossen describes, but not for the three plain shooters on floor 1 or the Hour Figure.
- A wave of 2 to 4 enemies with 2 to 3 types is small enough to stay readable. Adding weak filler is safer than adding another pattern shooter.
- A new type could first appear in a room where it is alone or with one known type. The spawn system cannot do this today.

### Gaps
- No source read gives a number of enemy types per fight; any such number in the report would be our own judgement.
- No Enter the Gungeon developer statement on enemy mixes was found; the [Game Developer Q&A](https://gamedeveloper.com/design/q-a-the-guns-and-dungeons-of-i-enter-the-gungeon-i-) covers bosses, rooms and bullets, not combinations.
- The GDC talk [Embracing Push Forward Combat in DOOM](https://gdcvault.com/play/1024940/Embracing-Push-Forward-Combat-in) was found but not read, so nothing is claimed from it.
- Web pages were read through a summarising tool; check the wording before quoting. Vossen and Kubodera write about melee and action RPGs, so their points carry over only in general.
