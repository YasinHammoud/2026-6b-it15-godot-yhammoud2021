# Clockwork Bullet Hell: Game Design Doc (one page)

**Genre:** top-down bullet hell roguelite, room by room, boss focused.
**Engine:** Godot 4. **Art:** pixel art, clockpunk (brass, gears, steam). **Deadline:** June 2027.

## Pitch
Fight through a clockwork tower room by room. Your health is a wristwatch, and every watch you find gives a power that you pay for with your own health.

## Core loop
1. Enter a stage: a short chain of rooms (combat, then a treasure or rest room midway, and a shop paid with brass cogs from enemies right before the boss).
2. Clear rooms: doors lock until all enemies are dead.
3. Reach the boss room: one boss is picked at random from the stage roster.
4. Beat the boss, pick a reward, go to the next stage. Die and the run restarts.

## The hook: watches
- The HUD health bar is a wristwatch: 12 ticks on the face = 12 HP pips, lit when full.
- Each watch has one unique ability that **costs ticks** to use. Risk/reward: power now, less HP to survive.
- Spent HP does **not** regenerate. Restored by pickups plus a small refill after each cleared room.
- Watches are collectables / challenge rewards. Not all are time based. Examples:
  - **Stopwatch:** freeze enemy bullets for 2 s (cost 2).
  - **Pocket Bellows:** steam blast that clears nearby bullets (cost 1).
  - **Gearheart:** next 5 shots pierce and deal double damage (cost 3).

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
