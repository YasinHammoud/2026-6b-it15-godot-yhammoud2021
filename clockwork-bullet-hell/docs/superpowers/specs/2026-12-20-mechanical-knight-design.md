# The Mechanical Knight (floor 2 boss): design

Dec 20, 2026. Concept picked by Yasin (Dec 18 and 20). Approved and built the same day.

## Why
Da Vinci really built a robot knight, so it belongs on floor 2. It is the only boss that fights up close and the only one that guards itself, so the fight is about where you stand.

## Goals
- The sword hurts by itself, not only its bullets (Yasin).
- You get damage in by circling it, not by waiting.
- Short warnings (Yasin). Every phase is harder and nothing is lost: it keeps shield and sword to the end.

## Not part of this
- A watch for its boss part (see Rewards).
- The Water Wheel, which comes after this one.

## Must not feel like
| Already in the game | So the Knight |
|---|---|
| Pavise Automaton: plants its shield to shoot | never plants it, the shield follows you even while it swings |
| Da Vinci Tank: rams at you | never aims the cart at you, it rides past and swings |
| Final boss: hands that sweep round all the time | swings short and fast, each with its own warning |

## Approaches for phase 2
| Way | For | Against |
|---|---|---|
| **The cart rides lanes past you (Claude's pick)** | like a joust, you can read the lane | needs a wide room |
| The cart chases you | simple | repeats the Tank |
| No cart, only faster | least work | phases 1 and 2 feel the same |

## The fight
Health 230 (Ornithopter 200, Tank 220, Crossbow 240). Starting values, they go in `data/bosses/mechanical_knight.tres`.

**Shield:** blocks every shot from its front (110 degrees wide). It turns towards you, but slower than you can run round it at close range. Going close is how you hit it, and close is where the sword is.

**Sword:** touching the blade while it swings costs 1 tick, once per swing. A dash goes through. The blade reaches about 75 px.

### Phase 1 (100 to 60%), on foot
Walks slowly towards you.
- **Slash**, every 2.4 s: the arm goes back and the blade lights up, 0.5 s warning. It cuts half a circle in front of it, and a row of 9 bullets leaves the blade one after another.
- **Thrust**, when you are far away: it points the sword at you for 0.5 s, then lunges a short way. 5 bullets fly off the tip in a line.

### Phase 2 (60 to 25%), on the cart
The cart has been standing in the room since the start. The Knight climbs on while the phase changes.
- It rides straight lanes across the room. The wheels turn towards the next lane 0.5 s before it starts. Touching the cart costs 1 tick.
- It slashes on your side as it passes, 0.45 s warning, 11 bullets.
- At the end of a lane it turns and thrusts at you.

### Phase 3 (below 25%), combos on the cart
- Three swings in a row: left, right, then a full circle with a ring of 18 bullets. First warning 0.45 s, then 0.3 s before each next swing.
- The cart is faster and the shield turns a bit faster.
- After a combo the blade needs 0.8 s to come back. That is the best moment to attack.

### Phase 4 (below 20%), furious on foot (added by Yasin after the first build)
The cart falls apart under it. It jumps off with steam coming out of its shoulders and keeps shield and sword.
- It walks twice as fast as in phase 1 and keeps coming while it swings.
- Near: the combo of three, 0.4 s warning, then 0.25 s each, the full circle with 22 bullets.
- Far: three long lunges in a row, each aimed anew.
- With four phases the steps are 65, 40 and 20%, and health is 260 instead of 230.

## Entrance
It kneels, leaning on its sword. Light behind the visor, it stands up, swings once and salutes. Then the name.

- Name: **THE MECHANICAL KNIGHT** / **DER MECHANISCHE RITTER**
- Line (from the GDD): "Still waiting to be told the war is over. Nobody told it."
- German: "Wartet noch auf die Nachricht, dass der Krieg vorbei ist. Es hat ihm bloß keiner Bescheid gesagt."

## Rewards
- Boss part: **Knight's Gauntlet** / **Ritterhandschuh**. "Still holding on to something." / "Hält noch immer etwas fest." No watch yet.
- A fitting only this boss gives, like the other floor 2 bosses: **Pommel Weight** / **Schwertknauf** (gear train): the first shot after a dash deals triple damage.

## Also needed
- A wide room with siege tiles and no cover: **TILTYARD** / **TURNIERPLATZ**, with the cart placed in it. The cart belongs to the boss scene, so the test arena has it too.
- Codex slots, a row in the test arena, all texts in English and German.
- **Music:** a riding song with real instruments, with the louder layer in the last phase.
- **Sounds:** blade, lunge and cart get a few versions on a listening page. Until Yasin picks, it uses known sounds.
- **Art:** finished art in the style of the others, with animations: knight with separate shield and sword arm, cart with turning wheels, blade trail. Yasin's own drawings replace it later.

## Done when
- A script test shows: every swing warns first; the blade hurts once per swing and a dash goes through; shots from the front are blocked and from behind they land in every phase; the cart stays in the room; nothing is left after the kill.
- A test that runs circles round it at normal speed gets behind the shield in every phase.
- The room checker reports no errors, and both languages work, also after switching mid-game.
- Yasin has fought it in the test arena and in a run.

## Left to the builder
How the scripts are split, exact art sizes, and how lanes are picked, as long as a lane is never aimed at the player.
