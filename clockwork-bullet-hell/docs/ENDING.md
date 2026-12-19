# The ending and the mood of the final boss: design

Talked through with Yasin on Dec 19, 2026. Points marked *(Claude)* are Claude's calls, not Yasin's. Story base: GDD, "Ending" and "Story bible".

## Why
The player should leave **satisfied, and a bit sad**, on the warm side. The story should feel finished. Beating the clone felt the least special of the whole fight, so that moment gets the most work.

**Failure would be:** pictures that look worse than the intro's, a kill that still feels like any other enemy, a scene you can't skip the second time, or bullets that get harder to see because of the light.

## Approaches
- **Watch the ending** (pictures only): safe and good-looking, but hands off at the biggest moment.
- **Play the ending** (a quiet room only): strong, but nothing is ever seen up close.
- **Both (picked):** you play up to and including the winding, then pictures.

Last picture: lonely was rejected, "two cups" was okay but not enough. Picked: you are the master now.

## 1. Mood of the fight
1. **Before.** The first room at the top has no music, only slow ticking. Things of earlier visitors lie on the floor: a lantern, a satchel, one boot.
2. **Light.** Warm in phase 1, darker in phase 2; in the duel only the dial is lit. Bullets, warnings, the player and the clone stay as bright as they are now *(Claude)*.
3. **Low health in the duel** (last quarter of the clone's health *(Claude)*): the music thins out and a heartbeat of ticking comes through. The clone does not get weaker.

## 2. The kill
Takes about 6 seconds until the player can move *(Claude)*. Nothing can hurt the player from the last hit on.

1. **The hit (about 1 s).** Freeze, white flash, deep bell, the music cuts off mid-note. Every bullet stops in the air. The flash follows the "reduce flashes" setting.
2. **The fall.** Time comes back slowly. All bullets drop to the floor as small brass pins and roll away. The clone staggers and drops its gun.
3. **Winding down.** It raises its arm at you once more, in jerks, tick by tick, slower each time. It looks at its hands and kneels. Its eyes go dim.
4. **Silence.** The rail sinks, the light comes back over the dial, warm. Only its last ticks, further and further apart.
5. **The gear.** A small door in its chest stands open, the missing gear glows inside. The player can move again. Walk up, press E:
   - **Short animation (about 2 s *(Claude)*):** the camera moves in, you kneel down to your copy and reach into its chest, the gear comes loose with a click, its eyes flicker once and go out. You stand up with the gear in your hand.

First it should feel like a victory, only then sad. The way on opens after the gear is taken. The kneeling copy stays in the room.

## 3. The room behind the dial
A small room: the back of the great dial with the numerals mirrored, morning light slowly coming in through it, turning gears, the master wired into them in his chair, the bench with the unfinished watch, his coat on a chair.

- No HUD, no gun, no watch, no music: a heavy, slow ticking. You walk a little slower.
- The master speaks when you come close, in short lines over his head. His voice is plain and warm like in the flashback and looks and sounds different from the boss's lines *(Claude: smaller, ivory, no growl)*.
  - "That wasn't me up there. You heard the difference, didn't you?"
  - When he sees the gear: "So that's where it went." *(Claude, new line)*
- On the bench, the watch. In the lid: "For my apprentice, when you're ready." E sets the gear and leads straight into picture 1.

## 4. The pictures
The ending answers the intro: the same places come back, changed. All as detailed as the intro's: layers, moving parts, strong light, small details that tell the story. **Yasin sees every picture before it goes into the game, and any they don't like is redone.**

| # | Picture | Moving parts | Text |
|---|---|---|---|
| 1 | **The winding.** Close up: the master, thin, white beard, wires on his arms, watching your hands; your hands with the open watch, the new gear shining; dark gears and the glowing dial behind. | **You wind it: hold E**, about 6 turns. Each turn the gears behind slow down, the great ticking gets slower, your watch gets louder, the light on his face gets warmer. Letting go just waits. On the last turn the wires slip off his arms, then one second of silence. | "I kept it wound." |
| 2 | **The clock stops.** The intro's clock face. | Gears run out and stand still, the purple XIII fades away. | "The great clock stopped." |
| 3 | **The machines rest.** The intro's hall, warm light through the clock. | Soldier lowers its gun, cuckoo folds its wings, dust in the light. | "Floor by floor, the tower went quiet." |
| 4 | **Morning.** The intro's tower at sunrise, the town below. | Golden clouds, birds, smoke from chimneys. | "Down in the town, the clocks caught up." |
| 5 | **The Bench, full morning.** You sit in his place, his watch on your wrist. His coat and glasses on a hook. The 40 marks, then no more. The door is open; a kid from the town holds up a broken clock. Through the window the tower, one small light on at the top. | You pull out the second stool for the kid. | Ticking only, then: "A spring you don't wind is just wire." |

The last line is the one he taught you with in the tutorial.

From picture 2 on there is soft music: the boss's melody, slow, in major, on a music box *(Claude)*.

## 5. Credits and after
Short credits over black *(Claude: "A game by Yasin", editable in the scene)*, then the normal result screen, then the workshop.

## Rules *(Claude)*
- The run counts as won when you leave the dial room, so closing the game during the ending loses nothing.
- The ending can be skipped once it has been seen to the end, and replayed from Collectibles like the intro. Each text stays until the player presses on, as in the intro.
- Pausing works everywhere. Keys shown are the player's own.
- The test arena's final boss ends after the gear. A new test arena row starts the ending directly.
- It must make sense without any of the 13 loose pages.
- The GDD's "Ending" text is updated to this version.

## Not in this step
- The Master's Watch (its ability needs its own talk). Until then the ending does not promise a new watch.
- Changes to the Bench in the workshop after the ending (ROADMAP, "Bench over time").
- Rewind or hour strikes in the duel, and anything that makes the boss weaker.

## Order of building *(Claude)*
1. The kill and the gear. 2. Light, sounds and the first room. 3. The room behind the dial. 4. The pictures, one at a time, each shown to Yasin. 5. Music, credits, skipping and replaying. 6. Test everything in a real run.

## Left to the builder
Exact timings, sounds, room size, how the light is made, and the drawing itself.
