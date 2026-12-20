# The Water Wheel (floor 3 boss): design

Dec 20, 2026. Concept picked by Yasin. Approved and built the same day.

## Why
Al-Jazari built machines that lift water, so it belongs on floor 3, where water keeps the hours. It is the only boss that moves *you*: the fight is about walking against the floor while you dodge.

## Goals
- The currents matter all the time, but never feel unfair: you are always faster than the water.
- One thing to read: the way the wheel turns is the way the water flows.
- Short warnings (Yasin). Every phase is harder and nothing is lost.

## Not part of this
- A watch for its boss part. The four parts without one get planned together afterwards.

## Must not feel like
| Already in the game | So the Water Wheel |
|---|---|
| Musical Boat: drifts on a pool in the middle | stands at the top wall, the whole floor is the fight |
| Water Bearer: pours straight, aimed streams | throws streams that sweep with the wheel, not aimed |
| Loose Gears: gears rolling through the room | never leaves its channel |
| Final boss: hands sweeping round the middle | has no blades or beams and never stands in the middle |

## Approaches
| Way | For | Against |
|---|---|---|
| **Wheel at the top, currents across the whole floor (Claude's pick)** | you always see the wheel and its turning way, the currents are the star | you always shoot upwards |
| Wheel in the middle, current runs in a circle | shoot from every side | close to the Boat and the final boss |
| Wheel rolls through the room | wild | repeats the Loose Gears and the Tank |

## The fight
Health 320 (Elephant Clock and Musical Boat 300). Starting values, they go in `data/bosses/water_wheel.tres`.

**The wheel** stands upright in a channel along the top wall and slides slowly left and right in it. You can always hit it.

**The currents:** three wide bands of shallow water lie across the floor, one above the other, with dry strips between them. In a band the water carries you along a slant (after the fix below: 1 down for 2 across, away from the wheel when it flows right, towards it when it flows left). Walking speed is 120 px/s, the water never gets above 90. The water itself never hurts and a dash ignores it, but staying on the dry strips brings a splash. A watch that slows enemies slows the water too.

**The turn:** every few seconds the wheel stops, the water stands still and foam arrows show the new way. After 0.6 s everything runs the other way.

### Phase 1 (100 to 65%)
All bands flow the same way, 60 px/s. The wheel turns round every 8 s.
- **Buckets:** every 1.2 s the bucket at the side tips over, after it shook for 0.4 s. It throws a stream of 6 drops that sweeps to the side the wheel turns to.
- **Wave:** every 6 s the wheel dips in deep (0.5 s warning) and pushes a row of drops down across the whole room, with two gaps. The current pulls you past the gaps, so you have to walk against it or go along at the right moment.

### Phase 2 (65 to 30%)
- The middle band flows against the other two, 75 px/s. Changing bands changes where you are carried.
- Two buckets tip at once, one to each side.
- Two waves follow each other, with their gaps in different places.

### Phase 3 (below 30%)
- The currents carry the bullets too. Drops of streams and floods bend to the side in every band, so a straight stream becomes a snake. 90 px/s for you, a bit less for bullets. Waves stay straight: in split bands their gaps would run away from you as fast as you can walk (found in testing).
- The wheel turns round every 6 s.
- **Flood:** every third turn all buckets tip at once while the water stands still: a wide fan of 20 drops, which the new current then bends.

## Fix after Yasin's first play (Dec 20, approved and built)
Yasin: the water pushes far too weakly, only left and right, and you can simply walk off it onto the dry strips.
- **Stronger current:** 60, 75 and 90 px/s per phase instead of 40, 50 and 65. Walking is 120, so you can still walk against it, slowly.
- **Slanted currents (option A, Yasin's pick):** the bands still lie across the room, but the water also pulls towards or away from the wheel at a slant, so it drags you out of your band too. The arrows show the slant. The one rule stays: the water flows the way the wheel turns. (Options not taken: every band its own direction, too hard to read; a whirl round the room, too close to the Musical Boat's pool.)
- **Dry floor is no hiding place:** after about 1.5 s off the water the floor around you darkens for 0.5 s; walk back in and nothing happens. Otherwise a wide splash lands on you. It is water, not a bullet: a dash does not avoid it and it costs no tick. It shoves you into the nearest band and soaks you for 2 s, walking at 80 instead of 120, so the current takes over while the buckets keep throwing. Yasin rejected a splash you can dodge: it would not punish, only annoy.
- Tests to add: the splash always lands after the warning and only on dry floor, a dash does not avoid it, soaking ends after 2 s, and you can still walk against every current.
- **As built:** the slant is 1 down for 2 across (`River.SLANT`); flowing right the water runs down and away from the wheel, flowing left up and towards it, and the arrows and the foam slant with it. The current crosses a band in 2 to 3 s, so you keep walking up or down to stay in the water. The splash is `RiverSplash` (`scripts/bosses/river_splash.gd`): the patch follows you while it darkens and the shove uses the player's collisions, so it never carries you through a wall. Soaked, the player is tinted pale blue. The splash sound is the bucket pour for now (no new sound picked yet). A scripted test checked all four points above, Dec 20.

## Entrance
The wheel stands still and dry. Water runs into the channel, the first bucket fills and tips, the wheel starts to turn with a groan, and the bands on the floor fill up. Then the name.

- Name: **THE WATER WHEEL** / **DAS WASSERRAD**
- Line: "It lifts the river, spills it, and starts again. Nobody asked for water."
- German: "Schöpft den Fluss nach oben, kippt ihn aus und fängt von vorn an. Wasser wollte keiner."

## Rewards
- Boss part: **Lifting Bucket** / **Schöpfeimer**. "Always half full. It checks." / "Immer halb voll. Er passt genau auf." No watch yet.
- A fitting only this boss gives, like the other floor 3 bosses: **Paddle Wheel** / **Schaufelrad** (barrel, works on every watch): walking during a fight winds your watch a little. Only your own steps count, not being carried. Tuned: dashing winds it too.

## Also needed
- A room with castle tiles and no cover, low enough (960x448) that you always see the wheel: **THE RIVER ROOM** / **DER FLUSSRAUM**. The bands belong to the boss scene, so the test arena has them too.
- The bands need their own look: pale and flat with moving foam lines, so nobody takes them for the deep water you can't cross. No blue from the bullet colours.
- Codex slots, a row in the test arena, all texts in English and German.
- **Music:** a flowing song with real instruments, with the louder layer in the last phase.
- **Sounds:** bucket, wave, turn and water on a listening page. Until Yasin picks, it uses known sounds.
- **Art:** finished art in the style of the others: big wooden wheel with bronze rims and turning buckets, channel, foam, arrows. Yasin's own drawings replace it later.

## Done when
- A script test shows: every attack and every turn warns first; the water never carries you faster than you walk, never hurts and never pushes you through a wall; a dash ignores it; the gaps of every wave can be reached on foot, also against the current; in phase 3 bullets bend and still leave the room; nothing is left after the kill, also no current.
- The room checker reports no errors, and both languages work, also after switching mid-game.
- Yasin has fought it in the test arena and in a run.

## Left to the builder
How the scripts are split, exact art sizes and band heights, and how the gaps are picked, as long as they can be reached.
