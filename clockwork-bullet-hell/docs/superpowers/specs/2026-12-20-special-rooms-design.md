# Special rooms, the stopped clock and tuned fittings

Status: approved by Yasin on Dec 20, 2026. Plan: `docs/superpowers/plans/2026-12-20-special-rooms.md`.

## Why
Playing a run is only a search for the boss door. Fight rooms pay almost nothing that lasts, a floor has a single special room, and rewards stop mattering once the watch's fitting slots are full. Skipping a room should feel like missing out.

**Goals**
- Every fight on a floor is worth clearing.
- Something different on every floor, without floors full of special rooms.
- Rewards change how you play, not just numbers.
- Hints about what happened to the master before the final boss.

**Not wanted**
- Nothing new fights beside the player. That belongs to the Master's Watch and its copy.
- No figure that copies the player, and no "finish his machine" rooms, for the same reason.
- No long checklist: at most one surprise room per floor.

## Approaches
1. **Stopped clock (picked by Yasin):** a clock in the treasure room counts the floor's fights and tunes a fitting. Every fight counts and progress is visible. Costs a tuned version of every fitting.
2. Unfinished prototype, parts hidden in fight rooms: too close to the Master's Watch.
3. Hidden parts with a tuned fitting as the prize: with bad luck you clear rooms and find nothing.
4. Only more rooms: fights stay skippable.

Yasin decided that the clock is **only** for tuning: no cogs, kits or fittings from it.

## A floor
| Room | Now | New |
|---|---|---|
| Fights | 5 to 7 | 5 or 6 |
| Shop | 1 | 1 |
| Treasure | treasure or rest | always 1 |
| Surprise | none | 1: bell room, time lender or rest |
| Secret | none | on about 6 of 10 floors, not on the map |
| Boss | 1 | 1 |

This is for floors I to III. The top floor stays as it is. The same surprise room never comes twice in one run.

## The stopped clock
- A tall clock without a beat, in every treasure room, including the Guarded Vault.
- Its hand moves on with every cleared fight of the floor. The boss and the bell room don't count.
- When the last fight is cleared it strikes, wherever you are. A message says so and the treasure room's map icon changes.
- `interact` then shows the fittings you wear. Pick one and it is tuned. The clock stops for good.
- It also works after the boss, until you climb the stair.
- With nothing left to tune it says so and waits: the room's pick 1 of 2 can be swapped in and tuned.

## Tuned fittings
Three fittings are only better numbers today, so they get a new basic effect first. A tuned fitting keeps its basic effect and gains the second one.

| Fitting | Basic | Tuned, on top |
|---|---|---|
| Grasshopper Lever (**new**) | using your watch makes you leap forward, untouchable, and your dash is ready again | landing pushes enemy bullets near you away |
| Strike Hammer | ability again after 1.5 s at half strength | the second strike freezes enemy bullets for half a second |
| Thirteenth Bell | 13 shots in a ring | they fly back to you and hit again |
| Fusee (**new**) | a full spring winds on and stores a second use | a stored use takes a hit for you and is lost |
| Windlass Ratchet (**new**) | a full reload winds your watch a little | using your watch fills the magazine |
| Grace Note | dashing through a bullet winds your watch | and loads a bullet |
| Crown Wheel | shots bounce once | bounced shots curve to the nearest enemy |
| Cannon Differential | every 4th shot splits in 3 | split shots burst into 3 small ones where they hit |
| Feather Vane | shots curve to enemies | a shot that misses turns round once |
| Tiller Latch | every 6th shot is a heavy bolt | it sweeps enemy bullets out of its way |

- Tuning stays with the fitting: when it is swapped out and lies on the floor, and on the next floors. It is lost when the run ends.
- Shown by a small mark on the icon in the HUD, pause menu and pickups, and by the second line of text. The codex shows the tuned effect once you have tuned that fitting.
- Extra shots from tuning never wind the watch, so no ability can pay for itself.

## Surprise rooms
**Bell room.** A big bell in an empty room. Ring it: the doors shut and a wave comes. After each wave you can ring again or leave.
1. 12 cogs
2. a harder wave: repair kit and 8 cogs
3. the hardest wave: pick 1 of 3 fittings, boss fittings included

Each prize comes as soon as its wave is beaten. The waves use the floor's own enemies.

**Time lender.** A clockwork clerk behind a counter offers 2 fittings, boss fittings included. Take one and he keeps 3 of your 12 ticks: your maximum is 9 until this floor's boss is dead. Then you get the 3 ticks of room back, but empty. The price is shown before you sign. One deal per visit, and he is closed once the boss is dead.

**Rest.** The bench that exists today.

## Secret rooms
- Behind one wall of a fight room. You hear ticking near it and see a hairline crack. Three shots open it.
- Not on the map before that, and never needed for the clock or the boss.
- Inside: the floor's next loose page, a small chest, and one thing to look at.
- **Floor I:** a clock face with a thirteenth hour scratched into it by hand.
- **Floor II:** drawings of straps for arms and chest, and cables running up through the ceiling.
- **Floor III:** an empty chair with cables hanging around it. It is the chair from the final room.
- With every page of the floor found, the chest holds more cogs instead.

## Limits
- Project rules: placed scenes only, all art as PNG, numbers in `.tres`, English and German texts, bosses never weaker mid-fight.
- The grid is 5x5 and random floors sometimes get stuck, so the room checker has to pass for all three floors with the new mix. Placed floor plans need the new rooms too.
- Players who clear everything will be stronger. Bosses are not changed up front; Yasin plays first.

## Build order
Each step can be played on its own.
1. New floor mix, stopped clock, all 10 tuned fittings and the 3 new basic effects.
2. Bell room and time lender.
3. Secret rooms.

## Left to the builder
Exact numbers (leap length, wind per reload, wave sizes), sounds, names of scenes and scripts, where the clock stands in each treasure room.

## Claude's own calls, please check
- **All** fights are needed, not "all but one".
- 5 or 6 fights instead of 5 to 7, so a full clear doesn't take longer than today.
- The three replaced basic effects (Grasshopper Lever, Fusee, Windlass Ratchet).
- The lender's price (3 ticks) and the three bell prizes.
- Secret rooms on about 6 of 10 floors.
