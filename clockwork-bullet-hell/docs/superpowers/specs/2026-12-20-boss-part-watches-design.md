# Four Gold watches for the boss parts, and the Orrery: design

Dec 20, 2026. Draft for Yasin's approval. Builds on the approved ideas in `2026-12-20-boss-part-watches-ideas.md`. Names are still working titles; Yasin can rename any of them.

## What every watch here shares
- **Gold (tier 3), crafted at the bench:** boss part + its folio + a challenge + cogs. The folio is a codex page found in treasure chests and sealed cases, like the other folios.
- **Fittings:** they only change the one shared number `strength` (and the Strike Hammer's echo fires the ability once more, weaker). Each watch says below what `strength` scales. No fitting gets code for one watch.
- **Rule:** nothing fights beside you. Each of these is something you place, throw, do or send, never a helper with its own mind.
- **Looks:** proper art from the start (icon 16x16, the ability's sprites, a wristwatch set for the HUD), German texts written as natural German, a sound picked by Yasin by ear for each.
- **Overwind:** as for all watches, using it early costs ticks for the missing part of the spring.

## Recipes at a glance
| Watch | Part (boss, floor) | Challenge | Cogs | Wind | Ticks |
|---|---|---|---|---|---|
| Drafting Watch | Master Calipers (Toolmaker, 1) | beat a boss without being hit | 80 | 70 | 3 |
| Runaway Gear | Loose Tooth (Loose Gears, 1) | use the watch 6 times in one run | 80 | 70 | 3 |
| Gauntlet Watch | Knight's Gauntlet (Mechanical Knight, 2) | clear a fight room in 12 s | 90 | 60 | 2 |
| Floodgate | Lifting Bucket (Water Wheel, 3) | 5 fight rooms in a row without a hit | 100 | 75 | 3 |
| Orrery (finish) | Turret Ring (Da Vinci Tank, 2) | clear a fight room in 15 s (already set) | 90 | 70 | 3 |

For comparison: Mainspring Heart 80 cogs and 3 clean rooms, Vitruvian Gyro 90 and 8 uses, Castle Chime 100 and 4 clean rooms. Each challenge fits its watch: a careful builder, a gambler who lets the spring go, a fast striker, and someone who stays dry.

## Drafting Watch (Master Calipers)
**What it does:** you draw a brass wall across your aim, 32 px in front of you: 64 px long, 12 px thick, standing upright to the line you aim along. For 6 s it stops enemy bullets and beams and blocks enemies from walking through. You and your bullets pass through it.
- It stays where it was built; you choose your cover and fight from behind it. It can hold 30 bullets, then it cracks and falls. Beams (Mirror Sentry) stop at it but don't count as hits.
- At most two walls stand at once (a second use or the Strike Hammer's echo); the oldest goes first.
- **strength** scales how long it stands and how many bullets it holds.
- **Looks:** a ruler line traces the wall first (0.15 s, so you see where it lands), then brass plates unfold along it. Cracks show at 2/3 and 1/3 of its hits.
- **Codex line:** "He measured the gap twice. Then he closed it."
- **Recipe hint:** "Measure twice. Let nothing of his touch you."
- **Differs from:** the Orrery (follows you and eats bullets from all sides) and the Pocket Bellows (one instant blast). This is the only watch you place and then move around.

## Runaway Gear (Loose Tooth)
**What it does:** you throw a big gear (radius 14) where you aim. It bounces off walls and cover round the room for 6 s, starting at 240 px/s and slowing down to 120. It grinds up every enemy bullet it touches and hurts every enemy it rolls through: 4 damage, at most once every 0.25 s per enemy (bosses too).
- **Catch it:** after its first 0.75 s, walk into it to catch it. It ends, and you get 40% of the spring back. Because it slows down, it gets easier to catch the longer you wait, but then less of it is left to do.
- If you don't catch it, it simply rolls to a stop and falls over.
- **strength** scales its damage and how long it rolls.
- **Looks:** a chipped brass gear with one tooth missing, spinning, sparks where it hits a wall, a little puff when caught.
- **Codex line:** "It still remembers how to roll."
- **Recipe hint:** "Let it slip six times in one climb."
- **Differs from:** the Mainspring Heart (a one-off ring) and the Vitruvian Gyro (follows you and shoots by itself). This one doesn't aim or follow; you aim once and then play around where it bounces.

## Gauntlet Watch (Knight's Gauntlet)
**What it does:** you lunge 110 px where you aim in 0.18 s with the Knight's blade held out. During the lunge and 0.15 s after it you can't be hurt. Every enemy bullet within 14 px of your path is cut, every enemy on it takes 25 damage once.
- It stops at walls and cover. It isn't a dash: it doesn't count for the Pommel Weight, the Paddle Wheel or the Grace Note, and it doesn't use up your dash.
- The low cost (60 wind, 2 ticks) makes it a watch you use often, as a weapon. The danger is where you land.
- **strength** scales the damage and how far you lunge (at most 1.3 times as far).
- **Looks:** the gauntlet with a short blade, a brass streak along the path, cut bullets fall in two halves.
- **Codex line:** "The fingers still know the grip."
- **Recipe hint:** "Strike before the chamber knows you're there."
- **Differs from:** the dash (only lets bullets pass, no damage, short) and every other watch (none moves you).

## Floodgate (Lifting Bucket)
**What it does:** a wave 96 px wide rolls out from you where you aim, at 260 px/s, until it hits a wall. It washes away every enemy bullet it meets, pushes normal enemies 80 px along with it and deals them 8 damage. Bosses take 20 damage and are not pushed.
- Enemies pushed into a wall take 8 damage more (a reason to aim at a wall).
- **strength** scales the wave's width and its damage.
- **Looks:** a curling wall of water in the river colours (not the reserved blues), foam on top, a wet trail that fades behind it.
- **Codex line:** "Always half full. Pour it the right way."
- **Recipe hint:** "Five chambers dry: not a drop on you."
- **Differs from the Pocket Bellows:** the Bellows clears a circle round you, right now. The Floodgate clears a lane across the whole room, takes a moment to get there and moves enemies. You aim it like a weapon, not a shield.

## Finishing the Orrery
The Orrery's watch, ability scene and recipe exist, but nothing in the game shows it. To finish:
- add it to `unlock_list.tres`, the workshop bench, the watch rack and the codex;
- give it a folio page (`data/codex/folio_orrery.tres`) in the chest and sealed-case page lists;
- check its numbers in a test fight (3 planets, 4 bullets each, 8 s) and its art and HUD set;
- German texts.

## Order of building
1. The Orrery first: small, and it checks that the bench, rack and codex take a new Gold watch cleanly.
2. Gauntlet Watch, 3. Runaway Gear, 4. Drafting Watch, 5. Floodgate. One at a time, each with its art, sounds picked by Yasin, German, a scripted test and a commit.

## Answers (Yasin, Dec 20)
- The Drafting wall blocks enemies walking too (bosses still walk through). The lunge is not a dash. The working names stay.

## As built (Dec 20)
All five built in that order, each with its own silhouette face, icon, German, a scripted test and a commit. German names: Planetarium, Panzerhand, Ausreißer, Reißbrett, Schleuse. The Mirror Sentry's beam stops at a Drafting wall. Runaway Gear: catching it gives back 40% of the spring through `WatchSlot.refund`. In the clone duel (`scripts/bosses/clone/clone_tricks.gd`, numbers in `clone_stats.tres`) the clone lunges at the player, throws a gear at them, walls off their shots, orbits planets that eat their shots and sends a wave that carries them 60 px; all five can also be its borrowed watch. Sounds are stand-ins until Yasin picks them.