# The Tower Remembers, part 1: save file and habit tracking

Design talk with Yasin, Dec 22, 2026. Status: approved by Yasin on Dec 22, being built.

Part 1 (this document) builds the new save file and a tower that learns how you play. Part 2, the enemies' reactions, gets its own design after Yasin has checked that part 1 recognises them.

"Yasin" marks what they decided. "My call" marks what Claude filled in; Yasin can change it.

## Why
After the first win there is nothing harder to come back for. Players stay with a roguelite when they can feel themselves getting better and when a run feels like their own. Here the tower learns your habits, and you have to outgrow them. Metal Gear Solid V showed two things: people enjoy being pushed to change tactics, and they are annoyed when they can't tell what the game reacts to.

## Goals
- A new game plus with its own save file, unlocked by beating the game once (Yasin).
- The tower recognises real habits. The tracking has to be really good, or the mode won't feel organic (Yasin).
- Everything it learns can be said in one plain sentence with its proof.

## Non-goals
- No enemy, boss, room or price changes. In part 1 the mode plays like the normal game.
- No pulling out pins during a climb, no final barrel art (part 2).
- No habits from the normal save: the tower starts without knowing you.
- Nothing is sent anywhere. All notes stay on the player's PC.

## What would make it a failure
- It names a habit the player doesn't have.
- It counts something the player didn't choose (a fitting, the river, a cutscene).
- It punishes a long fight or a slow player just for producing more data.
- It changes, loses or slows down the normal save or the normal game.

## Approaches

**Tracking**
| Way | Good | Bad |
|---|---|---|
| Count actions | quick to build | long fights inflate it, forced actions count |
| Judge choices | fair, can explain itself | only finds habits we thought of |
| Record everything, find patterns | finds the unexpected | can't explain itself, finds luck |

**Picked by Yasin: choices and patterns mixed.** Every real choice becomes a readable note. Known habits are judged from the notes, and a search looks for personal patterns in the same notes. Because the notes are made of readable pieces, both can be explained.

**Save file**
| Way | Good | Bad |
|---|---|---|
| A second save file, copied from the first | the normal save can't be touched | the two collections drift apart |
| One file with a mode switch | one collection | a mistake in the mode can hurt the normal save |

**Picked: a second file.** Yasin asked for an extra save file.

## The save file

### What the player sees
- After the final boss has been beaten once, the main menu gets a button under Play: **"The Tower Remembers"** (working title, my call; German "Der Turm erinnert sich").
- First press: a short panel says what the mode is and what is copied, with Start and Back.
- Later presses go straight to that save's workshop.
- "Start over" in the same area deletes this save after a confirmation and copies the normal one again. It never touches the normal save. One such save exists at a time (my call).
- While part 2 is missing, the button only exists in debug builds, like the test arena (my call).

### What is copied
| Copied (Yasin: everything they own) | Starts at zero (my call) |
|---|---|
| watches, challenges, folios, boss parts, guns, picked watch and gun, codex with kill counts, loose pages, seen story and hints | banked cogs, runs, wins, best score and the other lifetime stats, everything the tower knows |

After that the two saves are independent. A watch crafted in one does not appear in the other.

### Rules
- "Beaten once" means the normal save's codex has a kill of the Master Mechanism. `stats.wins` is not safe, because older builds counted a win earlier in the tower.
- The main menu always shows the normal save (Collectibles, background, Play). Only the new button switches to the other one, and returning to the menu switches back. Dying, retrying and the workshop stay in the save you are in.
- `Unlocks` keeps its interface. It gets the notion of an active save file; `save()`, `_load()` and `_forget()` work on that one. Existing `save.cfg` files keep working unchanged.
- The copy is made from the file on disk, not from memory, and not while "Unlock all" (dev) is on.
- Practice games (test arena, flashback, replayed ending) write no runs, unlocks or notes to either save. Marking a story part as seen still works as today, or the flashback would start again at every launch.

## The notes

### One rule before all others
**A note is only made when the player had a choice.** For every answer the note also stores whether it was possible at that moment. Shares are counted only over moments where the answer was possible and at least one other answer was too: a dash share ignores moments when the dash was still recharging. The watch is possible whenever you can use it, also early for ticks; whether it was wound is part of the situation.

### When it records
Only in a fight: living enemies in the current room, game running, player in control. Bell waves and bosses count. Not recorded:
- boss intros, the entrance before the duel, story scenes, `Player.hold()`, fades between rooms
- while the player can't be hurt anyway (after a hit, during a running dash or lunge)
- the watch while it is lent (Master's Watch)
- position, while the river pushes or soaks the player

Actions done by something else are not the player's action. The code emits `dashed` for a Grasshopper Lever leap too; a leap belongs to the watch use that caused it. The same goes for the Gauntlet Watch's lunge and for Strike Hammer echoes.

### The three kinds of moment

**1. Danger: a bullet is about to hit you.**
- Starts when a bullet will hit within about 0.6 s if you keep moving as you do now, and you had about 0.2 s to see it. Bullet time (slowed, frozen, hanging notes) is respected.
- Bullets that arrive together are one moment, not twenty.
- Answers: **dashed through**, **dashed away**, **walked out**, **used the watch**, **didn't react**. The first deliberate reaction counts.
- **Forced** moments: if no walking direction would have been safe, walking out is marked impossible. If dash and watch were both possible, that is still a choice between those two. If only one answer was left, the moment is thrown away. "Dashes through" only counts moments you could have walked out of.
- **The watch is only an answer to danger if it can protect you.** Every watch gets a marker for it in its data. Attack watches (Gearheart, Mainspring Heart, Vitruvian Gyro, Master's Watch) don't count, unless a worn fitting makes the use protect you (such as the Grasshopper Lever's leap). Using an attack watch doesn't end the moment: the tower waits for the real reaction.
- **False alarms** are thrown away: you changed nothing and weren't hit.
- "Didn't react" is kept for checking but is never a habit. Being slow is not a style.
- Beams, blades, blasts and room hazards are left out of part 1.

**2. Watch: your spring is fully wound in a fight.**
- One answer per wound spring, checked in this order: **in need** (used while in danger or at low health), **at once** (used within 2 s), **saved** (still unused after 8 s of fighting; noted then, whatever happens later), otherwise **in between**.
- A use before it is wound is a note of its own: **paid ticks for it**. If it answered a bullet, the danger note says so too.
- "Saved by the watch" is judged from the danger notes only, "at once" and "saves" from the watch notes only.
- If the fight ends before 8 s without a use, there is no note.

**3. Place: where you choose to fight.**
- One note per stretch of about 4 s, from where you spent most of it, and only if you moved by yourself in it or could have.
- **Distance** to the nearest enemy: close, middle, far.
- **Cover**: behind it or in the open. Only in rooms with cover you could reach.
- **Spot**: corner, along a wall, or open floor.
- Most enemies steer to a distance they like (`keep_distance`). So close and far are measured against what the nearest enemy wants: far means clearly farther than it tries to be, close clearly closer. For enemies that don't move, plain distance counts. A charge is skipped. This way the tower learns your style and not which enemies you met.

The clone's `BulletSense` already predicts danger for a thinking fighter. Build on its idea, or share its code, where it fits. Its behaviour for the clone and the Master's Watch copy must not change.

### The situation, stored with every note
| Piece | Values |
|---|---|
| Health | low (3 ticks or fewer), fine |
| Enemies left | one, a few (2-3), many (4+) |
| Fight | just started (first 5 s), running |
| Against | room, boss |
| Bullets around you | few, many |
| Watch | wound, not wound |
| Gun | which one |
| Watch worn | which one |

Each piece has a short text in English and German, so any note can be read aloud. A piece that is the question itself is left out ("wound" for watch notes).

A new piece or answer must be addable later without breaking saved notes.

## From notes to habits

### Every fight has one vote
Notes from one fight are alike, so they are not independent proof. For every question, a fight's notes are first turned into one share, and habits are averages over fights. A long fight therefore doesn't outvote a short one. A fight with very few notes counts less.

### Climbs
- The current climb's notes are saved after every fight, so a crash or quitting loses at most one fight.
- A climb is closed when you die or win. If you quit to the menu or restart, it is closed when the next one begins. Quitting is no way to hide from the tower.
- The tower thinks when a climb closes. **What it knows never changes during a climb (Yasin)**, so a strategy lasts a whole climb.
- It remembers the last 8 climbs. Each older one counts 0.7 times as much as the next newer one, so a habit you drop fades within a few climbs.

### Known habits
Eight to start with, one `.tres` each: question, matching answers, sentence, and the two shares where the habit begins and where it is at full strength.

| Habit | Sentence |
|---|---|
| Dashes through | "You dashed through about 8 of 10 shots you could have walked away from." |
| Walks out | "You walked out of about 7 of 10 shots." |
| Saved by the watch | "In danger you reach for your watch." |
| Watch at once | "You use your watch as soon as it is wound." |
| Saves the watch | "You keep your watch wound and wait." |
| Keeps far / Keeps close | "You fight from far away." / "You fight up close." |
| Behind cover | "You stay behind cover." |
| Along the walls | "You fight with your back to the wall." |

The sentence shows the same share that decides the habit (every fight one vote, older climbs weaker), rounded to "about 8 of 10", so the proof can never contradict the sentence. "Didn't react" moments are not part of it.

A habit needs proof from at least 6 fights and 12 notes (plain counts, not weakened by age). Its strength runs from 0 to 1 between the two shares. The first shares are guesses, set after Yasin's test climbs.

### Personal patterns
- The search looks at every answer in every situation made of one or two pieces and compares it with the same answer in all other situations. Example: "At low health you almost always use your watch (9 of 10; otherwise 3 of 10)."
- It needs more proof than a known habit: at least 15 notes from 5 fights in 2 different climbs, and a difference of at least 30 percentage points.
- **It must beat luck.** The whole search is repeated on many shuffled copies of the notes, and a pattern counts only if it is stronger than the best thing found in 95 of 100 of them. It must also show up in both halves when the fights are split in two. How the shuffling respects that notes from one fight are alike is left to the builder; the test below decides if it is right.
- A pattern that only repeats a known habit, or a smaller version of a stronger pattern, is dropped.
- **Gear is not searched for patterns.** Gun and watch only change between climbs, so there is far too little proof to beat luck. Instead, if all the notes behind a habit come from one gun or one watch, the sentence says so: "With the Crossbow you fight from far away."
- The search runs in the background after a climb and must not delay the result screen or the workshop.

### What comes out
A ranked list: habit or pattern, strength, sentence, proof (shares, notes, fights). Part 2 will act on the strongest two or three. In part 1 nothing reads it except the report.

## The report
- In this save's workshop stands the pin barrel, a placed `WorkshopStation`. It uses the existing art of the final boss's barrel as a stand-in.
- It opens a panel with at most five sentences, strongest first, each with its proof. Before there is enough proof: "The tower doesn't know you yet."
- **Debug builds** get more, for checking: every habit with its numbers even if it is too weak, patterns that were rejected and why, how many moments were thrown away as forced or false alarm, and a "That's me / That's not me" mark per sentence, saved with the notes.
- In the test arena a key shows the last few notes live, so you can dash and read at once whether it understood you. Arena notes are never saved.

## Errors
- Notes are in their own file next to the mode's save. If it is missing or broken, the tower knows nothing and says so; the save itself is unaffected.
- Notes from an older version with unknown pieces are read as far as possible, the rest skipped.

## Tests
By script (all without touching the real save):
1. **Save:** copy has everything it should and zeros where it should; playing the mode leaves `save.cfg` byte for byte the same; the menu shows the normal save again; start over works.
2. **Moments:** placed bullets with a scripted answer give exactly the expected note, one test per answer, plus every exclusion (leap, lunge, river, forced, false alarm, dash not ready, watch lent).
3. **Known players:** scripted players with one clear style each go through real fight rooms. The right habit is found in at least 9 of 10 tries, and the opposite one never.
4. **No style:** a player who chooses at random gets no strong habit.
5. **Patterns:** made-up notes with a hidden pattern: found in at least 9 of 10. Made-up notes without one, but with fights that are alike inside: a false pattern in at most 1 of 20.
6. **Speed:** at most 0.3 ms a frame on average with 1000 bullets on Yasin's PC, and no visible hitch when a moment starts.

By Yasin: three climbs in their normal way, then the report. **Part 1 is done when the report shows at least two sentences and at most one of them is wrong.** Two or three right sentences are better than five weak ones, so the proof rules are not loosened just to fill the panel. After that, one climb played differently on purpose, to see the report move. If a sentence is wrong, the notes behind it show why, and the rule gets fixed before part 2.

## Building it (Yasin)
- Use agents on high effort, because the recognition has to work really well.
- The save file and the notes don't depend on each other and can be built at the same time. Habits need the notes' format, patterns come after habits.

## Left to the builder
File and class names, the notes' file format, exact pixel distances for close and far, how danger is predicted, all numbers marked "about", the panel layout. Numbers go in `.tres` files, scenes are placed, texts work in both languages.
