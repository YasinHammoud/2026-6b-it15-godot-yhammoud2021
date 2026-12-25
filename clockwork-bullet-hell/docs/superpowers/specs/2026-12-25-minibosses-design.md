# Minibosses and overwound enemies (design, Dec 25, 2026)

Status: approved by Yasin on Dec 25 ("Build everything"). Points marked **(Claude)** were proposals of Claude's and are part of what was approved.

## Why
Fight rooms should not feel solved. Yasin wants the two kinds Enter the Gungeon has: real minibosses, and really strong versions of normal enemies.

## Goals
- A real miniboss sometimes takes over a normal fight room, as a surprise you have to win (Yasin).
- It pays back at once with healing and a fitting, but clearly less than a boss (Yasin).
- One miniboss per floor: Ball Tower, Siege Tower, Combination Chest (Yasin).
- Rarely, a normal enemy is overwound: tougher, with one changed rule. About 1 in 8 fights, a little more often on higher floors (Yasin).

## Not part of this
- New fittings, watch parts or watches as miniboss rewards.
- A second miniboss per floor, and overwound versions of all enemies. Both can follow.
- New enemies or a new stage.

**It would be a failure if** a miniboss felt like an unfair death on a weak run, or if its reward made the boss reward feel small.

## Approaches

**How you meet a miniboss**

| Way | For | Against |
|---|---|---|
| **Surprise in a fight room (picked by Yasin)** | normal rooms stay exciting | has to be beatable on a weak run |
| Side room you choose to enter | fair, a real choice | easy to skip |
| Always one on the way | everybody sees them | long, no surprise |

**Where it fights**

| Way | For | Against |
|---|---|---|
| **In the existing fight room (Claude)** | a true surprise, uses the finished room looks, no new rooms | only rooms with enough open floor can be used |
| Own arena swapped into the floor | perfect space | three new rooms, and the unusual room gives it away |

**What an overwound enemy is**

| Way | For | Against |
|---|---|---|
| **A known enemy with one changed rule (Yasin saw and kept this)** | you know the enemy and have to relearn one thing; little art | each needs its own small behaviour |
| Only more health and damage | cheapest | a longer fight, not a different one |
| Completely new strong enemies | most variety | most art, and five new enemies have just been added |

---

# Part 1: Minibosses

## When it appears
- Each floor rolls once, from the run's seed: **1 in 3** that it has a miniboss. That is one per full run on average; about 7 in 10 full runs meet at least one, if every fight room is visited.
- It never takes the first fight room you enter on a floor. The floor also rolls whether to wait for the 2nd, 3rd or 4th fight room, and the miniboss takes the first suitable room from then on. If you reach the boss earlier, you don't meet it.
- **Suitable rooms** have a placed marker where the miniboss stands: about 160 px of open floor around it, no cover or water in it, and at least 160 px from every door. At least 6 rooms per floor should get one. A room without a marker is never used.
- It replaces all waves of that room. Nothing on the map or door gives it away.

## Entrance
The doors shut, the lamps dim for a moment, it winds itself up and its name flashes up: 1.2 s in all. It can't be hurt and doesn't attack during that time, but you can already move. Then a small health bar with its name appears.

## Rules for all three
- About a third of a boss's health, and every hit costs 1 tick.
- Every attack has a warning of at least 0.5 s.
- **Two phases**, the second at half health. Phases only make it harder.
- The limit on very strong builds that bosses have counts here too.
- Slowed time slows everything about it. Watches that clear bullets clear its bullets.
- Its helpers give no cogs, pickups or points and fall apart when it is destroyed.
- It must **not count as a boss**: no gear stair, no boss part, no boss statistics or challenges, no end of a time lender's loan. The room counts as a normal cleared fight.

All numbers below are starting values and live in data files.

## Ball Tower (floor 1, stands still, 60 health)
After a rolling ball clock from Augsburg, about 1600: a crystal ball runs down a track around a tower.

- **The round:** the ball circles the tower from top to bottom in 4 turns, 2.4 s for the first turn and 1.4 s for the last. Every 0.25 s it fires one bullet outwards from where it is (speed 90). The side away from the ball is safe, so you circle with it.
- **The lift:** at the bottom the ball rolls into a cup and is carried back up for 1.5 s. Nothing fires. A bell rings 0.5 s before the next round.
- **Phase 2:** a second ball runs on the opposite side. The safe places are now the two between the balls, and they keep turning. The lift takes 1.2 s.
- **Not a repeat of:** the Lantern Keeper, whose lights fly at you, or the Elephant Clock, whose balls roll through the room. Here the ball never leaves the tower; only the safe side moves.

## Siege Tower (floor 2, rolls slowly, 70 health)
After the wheeled towers armies pushed against walls, with a drop bridge at the top.

- **Shut, 4.5 s:** it rolls towards you at speed 14. Its armour stops your shots with a spark and a clang. Every 1.5 s it fires a row of 5 bullets from its slits.
- **Open, 4 s:** the flaps rattle for 0.6 s and fall. Two Rocket Hares jump out, and it can be hurt. In phase 1 it doesn't fire while open.
- You choose: shoot the Hares first, or use the opening.
- **At most 4 Hares** at once. If there are already 4, the flaps open anyway and nothing comes out.
- **Phase 2:** it also fires a row every 1.6 s while open.
- **Health 70 instead of the 110 I first named (Claude):** it can be hurt only about half the time, so with 110 the fight would be almost as long as a real boss.
- **Not a repeat of:** the Toolmaker, whose helpers you can stop by breaking them early. Here they arrive exactly when you want to shoot something else.

## Combination Chest (floor 3, stands still, 150 health)
After al-Jazari's chest with a lock of four dials.

- **The dials, 6 s:** four dials on its sides turn, each at its own speed, and fire a bullet every 0.4 s in the direction their notch points (speed 85).
- **The volley:** all dials click into line and point at you (0.7 s warning, the notches light up). Then a block of 4 rows with 5 bullets each flies at you (speed 130).
- **Open, 2.5 s:** the lid springs open and it takes double damage.
- **Phase 2:** the dials turn half as fast again, and the volley comes twice. The second one aims again, with its own 0.5 s warning.
- **Not a repeat of:** the Peacock Fountain and Clock Scribe, where you look for a gap. Here you learn when it is about to line up, and save your magazine for the open lid.
- It must not look like a real treasure chest: big, with legs and four dials.

## Reward

| | Miniboss | Boss |
|---|---|---|
| Fittings | pick 1 of 2, only grades **C and B** | pick 1 of 2, grade B up to S |
| Boss-only fittings | never | 1 in 5 |
| Watch part | none | yes |
| Healing | one Repair Kit (3 ticks) | 4 ticks on the way to the next floor |
| Cogs | 8, about what the room's enemies would have dropped | none |

- The reward lies near the miniboss's spot and stays until you take it. The room's usual tick for clearing is given as always, but its random extra pickup is left out.
- Fittings are not tuned. If too few C and B fittings fit your watch, it offers what is left of them, and never a better grade. If none is left, it gives 10 more cogs instead.
- A lucky treasure room can still give something better. That is fine.

---

# Part 2: Overwound enemies

## When one appears
- Chance per fight room: **10%** on floor 1, **12.5%** on floor 2, **15%** on floor 3, about 2 in a full run.
- A room only gets a type from its own list, so the room mixes stay as they are. Not every room lists one, so the roll must be set so that the share over **all** fights of a floor comes out at the numbers above.
- At most one per fight room, never in the first fight of a floor, never in a room taken by a miniboss, and never in bell rooms.
- It replaces one normal enemy of its type and never joins as an extra.

## Rules for all of them
- **Twice the health** and **three times the cogs** of the normal one.
- **You can tell at once:** a quarter bigger, a broken spring sticks out of it, and it trembles. A ratchet sound plays when it appears.
- Warnings are never shorter than those of the normal enemy, and bullets are not faster.
- Two hits never land without a chance to dodge both.

## The six

| Floor | Enemy | Changed rule | What you have to relearn |
|---|---|---|---|
| 1 | **Cog Turret** | Its ring is followed by a second one 0.4 s later, turned so that it fills the gaps. It gets a 0.4 s warning, which the normal one lacks. | The first gap is not safe for long |
| 1 | **Cuckoo** | A second bird pops out as the first one fires, with its own 0.5 s warning, and aims again. | One dodge is not enough |
| 2 | **Pavise Automaton** | At half health it throws its shield straight at you (0.6 s warning, 1 tick, stops at a wall). From then on it moves 1.6 times as fast and waits a third less between volleys. | It is open to shots, but dangerous |
| 2 | **Organ Gun** | After its rows have swept across, it sweeps back the other way after 0.5 s. | The side you dodged to is next |
| 3 | **Candle Clock** | It burns at both ends: down in 10 s instead of 20 s. After each fan at you, a second one follows 0.5 s later where you are heading. | Kill it early, and change direction |
| 3 | **Clock Scribe** | It writes a second wall behind you with its gap in a different place. That one starts 0.6 s after the first. | Look behind you |

**Two rules changed since we talked (Claude).** The Organ Gun was going to fire backwards as well, and the Candle Clock in two directions. You are only ever on one side, so those extra bullets would never have reached you. The new versions keep the idea and make you move.

- The Clock Scribe's second wall is never written closer than 70 px to you. If there is no floor behind you, it goes to the side with more space.
- The Pavise Automaton does lose its shield. That is not a boss getting weaker: it is a normal enemy, and it gets more dangerous.

---

# Also needed
- **Art:** finished sprites by Claude like the last five enemies: three minibosses (about 64x80, 64x80 and 64x56) with their parts, and a broken spring plus small changes on the six existing sheets.
- **Codex:** a page with portrait and lore for each miniboss, in English and natural German. Overwound enemies share one page about what overwinding does to a machine. The codex of the first meeting works as for other enemies.
- **Test arena:** a row for each miniboss, and an "overwound" switch for the six enemies.
- **Sounds:** fitting old ones for now. Yasin picks new ones by ear on a listening page.
- **The Tower Remembers** treats a miniboss fight as a room fight, not a boss fight.

# Order
1. The surprise, the entrance, the reward and the Ball Tower.
2. The Siege Tower.
3. The Combination Chest.
4. The overwound enemies: the shared part first, then all six.

Commit after each step. Yasin can play after step 1, before the other two are built on top of it.

# Done when
- Over 3000 rolled floors, about 1 in 3 has a miniboss, never in the first fight and only in rooms with a marker. The overwound shares per floor match, and no room ever has both.
- The same run seed gives the same minibosses and overwound enemies.
- A script test shows for each miniboss that warnings come first, phase 2 only adds, the armour and open times are right, and nothing is left behind after the kill.
- After a miniboss kill: no gear stair, no boss part, no boss statistic, loan still running, room counted once.
- Over 1000 dealt rewards, no fitting is above grade B or boss-only.
- A script test shows each overwound rule and that its warning is not shorter.
- The enemy, room and floor checkers report no errors, and both languages work, also after switching mid-game.
- Yasin has fought all three and all six in the test arena and met some in a run.

# Left to the builder
How the scripts are split, exact marker places, art details inside the size and palette rules, and how the overwound roll is balanced between rooms.
