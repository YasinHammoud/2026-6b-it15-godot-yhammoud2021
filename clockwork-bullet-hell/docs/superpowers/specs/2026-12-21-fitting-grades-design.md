# Hidden fitting grades (D to S): design

Approved by Yasin, Dec 21, 2026. Short design (small change).

## Why
Yasin wants 12 new fittings (4 per slot, 3 of them siege fittings found from floor 2 on). Before they are made, every random fitting should carry a hidden strength grade, so that runs climb in strength, offers are fair choices and the shop prices match. Yasin tests it with the current fittings and says what feels off.

## Goals
- Every fitting a treasure room, shop, bell prize or boss reward can roll has a grade: D, C, B, A or S. The player never sees it.
- The grade decides:
  1. **Floor odds.** The game rolls a grade by the floor's odds, then a fitting of that grade. No grade is ever locked out.

     | Floor | D | C | B | A | S |
     |---|---|---|---|---|---|
     | 1 | 30% | 30% | 22% | 13% | 5% |
     | 2 | 20% | 25% | 25% | 20% | 10% |
     | 3 | 10% | 20% | 30% | 25% | 15% |

     If no usable fitting has the rolled grade, take the nearest grade that has one.
  2. **Fair picks.** The two choices of a "pick 1 of 2" are at most one grade apart.
  3. **Shop price.** D 8, C 10, B 12, A 16, S 22 cogs.
  4. **Boss reward.** 20% chance the boss's own fitting is one of the two choices; otherwise both are B or higher, using that floor's odds for B, A and S.
- First grades: Grasshopper Lever C, Windlass Ratchet C, Strike Hammer B, Crown Wheel B, Cannon Differential B, Fusee A.
- All numbers (odds, prices, boss chance, minimum boss grade) in one `.tres` under `data/fittings/`, tweakable after Yasin's playtest.

## Non-goals
- The 12 new fittings (next, after this playtest; drafts exist in the chat of Dec 21).
- Grades for the time lender (keeps his own six) and for drops (tick refills, Power Spring, Brass Shield).
- The cog economy. Yasin: cogs are far too plentiful; later raise prices or lower cog income (ROADMAP item).

## Anti-goals
- A visible grade, rarity colour or letter anywhere in the game.
- A floor where a grade can never show up.

## Approaches
- **Picked: grade on each fitting + one grade table file.** `FittingData` gets a `grade` field; one resource holds odds, prices and the boss chance. Offers, shop and boss rewards ask it. One place per number, and a new fitting carries its own grade.
- Separate grade list mapping fittings to grades: rejected, gets out of step when fittings are added.
- Odds set per room: rejected, about 30 room scenes to keep in sync.

## Left to the builder
- How the floor number reaches the roll (the stage the run is on).
- Tuned fittings keep the grade of their base fitting.
- Rooms keep their placed `pool` lists; the grade roll picks within them.
- The boss's own fitting: how a boss room names it (today it sits in the room's pool next to the six).
