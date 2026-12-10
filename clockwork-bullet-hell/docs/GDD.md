# Clockwork Bullet Hell: Game Design Doc (one page)

**Genre:** top-down bullet hell roguelite, room by room, boss focused.
**Engine:** Godot 4. **Art:** pixel art, clockpunk (brass, gears, steam). **Deadline:** June 2027.

## Pitch
Fight through a clockwork tower room by room. Your health is a wristwatch, and every watch you find gives a power that you pay for with your own health.

## Core loop
1. Enter a stage: a short chain of rooms (combat, then a treasure or rest room midway, and a shop paid with brass cogs from enemies right before the boss).
2. Clear rooms: doors lock until all enemies are dead.
3. Reach the boss room: one boss is picked at random from the stage roster.
4. Beat the boss, pick a reward, go to the next stage. Die and you are back in the workshop.

## The hook: watches
- The HUD health bar is a wristwatch: 12 ticks on the face = 12 HP pips, lit when full.
- **One watch per run**, picked at the workshop rack before the run (variety later also comes from guns).
- **Winding:** each watch's spring winds up as you deal damage. Fully wound, the ability is free. Used early, you **overwind** it and pay ticks for the missing part (up to the watch's tick cost when the spring is empty). Health for power stays the emergency option, and defensive watches don't cost the hit they save you from.
- Spent HP does **not** regenerate. Restored by pickups plus a small refill after each cleared room.
- Not all watches are time based. Examples: **Stopwatch** (freeze enemy bullets for 2 s), **Pocket Bellows** (steam blast clears nearby bullets), **Gearheart** (next 5 shots pierce, double damage).

## Unlocking watches
Stronger watches need more pieces. Hints are cryptic and clockwork-flavoured, never grind counters.
| Tier | Recipe | Where |
|---|---|---|
| 1 (brass) | one challenge **or** one codex folio | unlocks at once |
| 2 (silver) | folio + challenge + banked cogs | crafted at the workshop bench |
| 3 (gold) | boss part + folio + hard challenge + banked cogs | crafted at the workshop bench |
- **Codex folios** (Da Vinci-style blueprints) come from sealed cases in rooms and from treasure chests. A folio for a tier 3 watch only shows up once you own its boss part.
- **Boss parts** drop when a boss dies (The Mainspring: Coiled Mainspring).
- **The watchmaker's workshop** is the hub between runs: a room you walk around with the bench (craft), the watch rack (loadout), the codex lectern (all watches and stats) and the tower door (start a run).
- **Kept between runs** (save file): unlocked watches, done challenges, folios, boss parts, banked cogs, the picked watch, stats. A run banks its cogs: all of them on a win, half on a death. Folios and parts are kept when picked up, even if you die.
- Current watches: Pocket Bellows (start), Tempo Regulator (tier 1: clear a room in 20 s), Gearheart (tier 2: folio + boss without a hit + 40 cogs), Mainspring Heart (tier 3: ring of 24 bullets; Coiled Mainspring + folio + 3 rooms in a row without a hit + 80 cogs). Later ideas: Stopwatch, Pendulum (blink), Orrery (orbiting shields), Vitruvian Gyro (ornithopter drone, part from the Da Vinci Tank).

## Player
Move (WASD), aim (mouse), shoot, dodge roll with brief invincibility, use watch ability. One starting gun, a few gun pickups per run.

## Scope (realistic)
| Item | Target |
|---|---|
| Stages | 2 (stretch: 3) |
| Bosses | 2 per stage |
| Normal enemy types | 3 to 4 |
| Watches | 4 to 6 |
| Guns | 3 to 4 |

Cut order if behind schedule: stage 3, then gun variety, then extra watches. Bosses are never cut.

## Story (light)
A clockmaker's tower has started running on its own. You climb it to stop the master mechanism. No time-travel "kill your past" plot.

## Milestones
- **Jan:** player movement, shooting, dodge, watch HP bar, one room.
- **Feb:** room chain + door locking, 2 enemy types, first watch ability.
- **Mar:** stage 1 bosses.
- **Apr:** stage 2 + bosses, more watches.
- **May:** art pass, audio, menus, balance.
- **June:** polish, bug fixing, hand-in.
