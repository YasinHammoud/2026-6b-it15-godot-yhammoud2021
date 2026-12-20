# The Toolmaker (floor 1 boss): design

Dec 20, 2026. Concept picked by Yasin: a workbench with two arms that still builds. Approved and built the same day, with up to 4 helpers in phase 3.

## Why
Floor 1 should only have the master's own clockwork (Da Vinci bosses belong on floor 2), and one more boss makes runs differ more.

## Goals
- A boss that builds machines during the fight, which no other boss does. You choose: hit the boss, or break what it builds.
- Short warnings (Yasin), but every dangerous move has one.
- As hard as the other floor 1 bosses. Every phase is harder than the last, nothing is lost.

## Not part of this
- The Loose Gears, and moving the Da Vinci Tank to floor 2. Both come after this one.
- A watch made from its boss part (see Rewards).

## Approaches
| What it builds | For | Against |
|---|---|---|
| **Floor 1 enemies (Claude's pick)** | you already know them, no new art, fits the story: this is where they come from | needs a limit, or the room fills up |
| Its own small machines | unique | you learn them and the boss at the same time |
| Turrets that stay | simple | the fight turns into shooting turrets |

**Changed from the concept:** the thrown gears don't bounce round the room. The Elephant Clock's balls already do that, and the Loose Gears will. Here a gear flies to the wall, sticks, and comes back the same way.

## The fight
Health 135 (Mainspring 120, Tank 150). It stands in the upper middle of the room and shuffles slowly from side to side. One arm has a hammer, the other a pair of tongs. A plate on the floor on each side is where it builds.

All numbers are starting values in `data/bosses/toolmaker.tres`.

### Phase 1 (100 to 60%)
- **Hammer**, every 2.6 s: a mark shows where it lands (near the player, within the arm's reach), 0.6 s warning. It costs 1 tick to stand there. A ring of slow bullets with 3 gaps spreads from that spot.
- **Gear**, every 4 s: the tongs hold up a gear and point it at the player, 0.5 s warning. It flies straight to the wall, sticks for 1 s, shakes, and flies back to the bench. 1 tick per touch. Shooting it does nothing.

### Phase 2 (60 to 25%)
- Both attacks go on, the hammer every 2.3 s.
- **Building:** a half-built machine appears on one of the two plates. It has 10 health and is finished after 5 s; you see it grow in 3 steps. Break it and it is gone. Finish it and a Tin Beetle or Spring Hopper joins in.
- One at a time, and at most 2 finished helpers alive.

### Phase 3 (below 25%)
- Both arms at once: the hammer strikes twice in a row, the second time where the player is then, and two gears fly out 25 degrees apart, one straight at the player and one to the side they run to.
- It builds on both plates, 4 s each, and up to 4 helpers (finished or not) at once (Yasin: 3 or 4).

### Rules
- Helpers and half-built machines break when the boss dies. They give no cogs, pickups or points, so waiting never pays.
- The room only waits for the boss.
- Slowed time slows the arms, gears and building. Watches that clear bullets clear the hammer's ring, but not a gear.

## Entrance
The lamp on the bench goes on, the arms unfold, the hammer strikes the anvil twice, and the name slams in. About 3.5 s, can be skipped like the others.

- Name: **THE TOOLMAKER** / **DER WERKZEUGMACHER**
- Line: "It still finishes what he started. Nobody checks the plans."
- German: "Es baut noch immer fertig, was er angefangen hat. Die Pläne prüft keiner mehr."

## Rewards
- Boss part: **Master Calipers** / **Messzange des Meisters**. "Measures to a hair. Argues about the hair." / "Misst aufs Haar genau. Und streitet dann über das Haar."
- No watch uses it yet. It waits in the parts drawer until there is an idea good enough for a watch of its own.
- The usual pick of 1 of 2 fittings.

## Also needed
- Its own boss room with the two plates, a codex slot, and a place in the test arena.
- **Music:** a song with the same instruments as the others: anvil and wood for the beat, with the louder layer in the last phase.
- **Sounds:** hammer, gear and building get a few versions on a listening page first. Nothing goes in before Yasin has picked by ear.
- **Art:** Claude draws the bench, arms, gear and half-built machine in the style of the other placeholders, with animations. Yasin's own drawings replace them later.

## Done when
- A script test shows: every attack warns first; the gear comes back; a broken build gives nothing; a finished one joins in; never more than 2 helpers (4 in phase 3); nothing is left after the kill.
- The room checker reports no errors, and both languages work, also after switching mid-game.
- Yasin has fought it in the test arena and in a run.

## Left to the builder
How the scripts are split, the exact size of the art, and the order of attacks, as long as at most two of them start at the same time.
