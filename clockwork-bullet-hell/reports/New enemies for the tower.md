# Build enemies that break player habits

Build four new enemies first, two for floor 2 and two for floor 3. For floor 2 I recommend the **Rocket Hare**, a small machine that fires at you and is thrown backwards by its own shot, and the **Trebuchet**, whose stone breaks into rubble that flies onwards, so the safe direction is towards the thrower. For floor 3 I recommend the **Moving Egg**, a small, fast machine that crosses the water and leaves sparks behind it, and the **Pump Pair**, two linked machines that take turns pushing water at you from different sides. These four fill the clearest holes in the current set: floors 2 and 3 have no small, fast or weak enemy, no enemy on any floor works as a linked pair, and nothing uses the water on floor 3. Floor 1 is already varied, so its one suggestion, the Table Galleon, can wait. Before any of this, change which enemies each room may use. Every room on floors 2 and 3 now lists all six types of its floor, and more types would make that sameness worse. Enter the Gungeon points the same way: its best enemies are simple, and each one breaks a different player habit. A fourth floor in ancient Alexandria would suit the game well, but not now.

**How to read this report.** Facts about your game come from the [notes on current enemies](../research_notes/New%20enemies%20for%20the%20tower/current_enemies_and_gaps.md), which were read from code and data, not from playing. Numbers about other games come mostly from community wikis, which are made by players and are not official. Player opinion is marked as opinion. The enemy designs, starting values, build costs and room mixes are my own judgement, and no source recommends them for your game.

## The recommendation: four enemies, in this order

| Order | What | Floor | Gap it fills | Build cost |
|---|---|---|---|---|
| 1 | Room mixes and a "group size" for spawning | 2 and 3 | Rooms that feel alike, enemies that must arrive in twos | Medium, no art |
| 2 | **Rocket Hare** | 2 | Small, fast, weak; gives the Drum Major something to speed up | Low, after step 1 |
| 3 | **Moving Egg** | 3 | Small and fast; uses the water; leaves a trail | Low to medium, after step 1 |
| 4 | **Pump Pair** | 3 | First linked pair in the game | Medium |
| 5 | **Trebuchet** | 2 | Danger that starts away from the enemy | Low to medium |
| 6 | Table Galleon | 1 | An enemy whose front and back are safe | Low |

"Group size" means that one pick in a room's spawn list can bring two enemies instead of one. The game cannot do that today. The Hare, the Egg and the Pumps all need it, so it pays for itself three times.

The two small enemies come first because this gap has the strongest support. Three separate design sources describe fights as a few demanding enemies plus light filler: [Birkhead's enemy roles](https://icewyrmgames.github.io/research/designing-enemies-how-i-learned-to-stop-worrying-and-love-the-mvc), [Boghog's guide to bullet-hell design](https://shmups.wiki/library/Boghog's_bullet_hell_shmup_101) and an article on [Monolith](https://www.gamedeveloper.com/design/mixing-bullet-hell-shmup-with-roguelike-in-team-d-13-s-i-monolith-i-), the closest game to yours in these notes. Your floors 2 and 3 have the demanding enemies and no filler. The weakest enemy on floor 3 has 15 health, and only the Scythed Chariot's charge can catch a player who keeps walking.

### What the current 20 already do

| Floor | Enemies | What is missing |
|---|---|---|
| 1 (8 types) | Cog Turret, Spring Hopper, Steam Mortar, Wind-up Soldier, Tin Beetle, Cuckoo, Ballista, Spring Mine | A supporter, a flyer, a shield bearer. It already has small, fast and dodging enemies. |
| 2 (6 types) | Aerial Screw, Organ Gun, Pavise Automaton, Scythed Chariot, Mirror Sentry, Drum Major | Anything small, fast or weak. The six are clearly different from each other. |
| 3 (6 types) | Water Bearer, Hour Figure, Lantern Keeper, Clock Scribe, Candle Clock, Peacock Fountain | Anything small or fast, a trail, a flyer or water user, a sniper. |

Floor 3 needs help most. The Water Bearer, Clock Scribe and Peacock Fountain all ask you to find the gap in a formation. The Lantern Keeper and Candle Clock both ask you to sidestep aimed shots. All six stand still or stop at a middle distance while you read their pattern. That is why I do not put another standing pattern shooter first, even though the historical notes rank two of them highly for this floor.

## The new enemies in detail

All values below are starting points for the test arena. Bullet speeds stay inside your own range of 80 to 210, and every attack has a warning.

### Rocket Hare (floor 2, small)

- **Real device:** Giovanni Fontana's machine book from Venice, dated between about 1415 and 1430, includes a [rocket-propelled bird, fish and rabbit](https://en.wikipedia.org/wiki/Giovanni_Fontana_(engineer)). A [modern reconstruction](https://arxiv.org/pdf/1304.4588) of the rocket device was tested and works. How his rabbit rolled was not confirmed, so the rollers are our own design.
- **In a fight:** It hurries closer, stops and turns its tail towards you, which is the warning. The rocket fires a short fan of bullets at you, and the push throws the Hare away from you. It needs a moment to get up.
- **What you must do:** Dodge the fan, then see where the Hare lands and shoot it while it is down. In twos, the second one tests whether you keep watching while you chase the first.
- **Closest to:** The Spring Hopper and Tin Beetle on floor 1, and the Scythed Chariot. The first two circle you and dodge. The Chariot rushes at you and leaves a lane. The Hare does the opposite of a charge: its attack moves it away.
- **Art:** 24x24, one sheet of 4x2 frames like the Wind-up Soldier, plus a tail-flame frame. Long ears make it readable at this size.
- **Starting values:** 6 health, speed 75, warning 0.5 s, fan of 3 at speed 130, about 0.7 s on the ground, arrives in twos.
- **Build cost:** Low. It must use the same timed base script as most enemies (`TimedEnemy`), or the Drum Major will not speed it up.
- **Combines with:** The Drum Major, which now often has nobody worth speeding up. Also the Pavise Automaton, because the Hare pulls you around while the shield walks in.

### Trebuchet (floor 2, big)

- **Real device:** A beam on a high axle with a sling. The moment of release sets the range. [Counterweight types had to be winched up slowly](https://en.wikipedia.org/wiki/Trebuchet), and the earliest known picture of one dates from 1187.
- **In a fight:** It winds up its weight in three visible clicks and marks the spot where you stand. The stone flies over cover, lands on the mark and breaks. The rubble flies onwards in a half circle, away from the thrower.
- **What you must do:** Leave the mark, and leave it sideways or **towards** the Trebuchet. Running straight away is the wrong answer, and most players do that first.
- **Closest to:** The Steam Mortar on floor 1, which also ignores cover but fills the room with rings and spirals. The Ornithopter boss drops bombs that burst into full rings, so the half circle is essential here. With a full ring this would be a small copy of the boss.
- **Art:** 48x48 as the largest size: an A-shaped frame from the front, a separate arm in 3 to 4 positions, a 12 px stone and a landing mark. This is the most art work of the four.
- **Starting values:** 24 health, speed 10, distance 210, warning 1.4 s, flight 0.6 s, 9 pieces of rubble over 150 degrees at speed 90, at most one per wave.
- **Build cost:** Low to medium. The Ornithopter's bomb is a model for the landing.
- **Combines with:** The Mirror Sentry, because cover protects you from the beam but not from the stone. Do not put it together with the Organ Gun at first: two slow, tough machines make it unclear what to shoot.
- **Later option:** A hit of a certain strength during the wind-up makes it throw early and too short. Test the simple version first.

### Moving Egg (floor 3, small)

- **Real device:** Hasan al-Rammah in Syria, about 1275 to 1280, described [an egg which moves itself and burns](https://en.wikipedia.org/wiki/Hasan_al-Rammah): two joined metal pans filled with a burning mixture and driven by a rocket. It is known from sketches, and [nobody knows whether it was built](https://airandspace.si.edu/collection-objects/model-rocket-torpedo-hassan-er-rammah-or-hasan-al-rammah-ca-1280-ad/nasm_A19762056000).
- **In a fight:** It skims through the room in long wavy lines and also crosses the channels. Behind it hangs a short line of sparks that soon go out. When you destroy it, it blinks and its last fuel bursts into a small ring.
- **What you must do:** Hit a fast target, keep the sparks from cutting off your path, and choose where it dies.
- **Closest to:** The Scythed Chariot's lane and the Spring Mine's explosion. The Chariot aims at you and charges. The Egg never aims at you with its body, and touching it does no damage. The Mine waits in one place.
- **Art:** 20x20, one sheet of 4x2 frames: two pans, two tail rods and a flame. The spark is an enemy bullet and keeps the reserved bullet colours.
- **Starting values:** 6 health, speed 90, a spark every 0.3 s that lasts 1.2 s, 0.4 s of blinking and then a ring of 6 at speed 75, arrives in twos, one pair per wave.
- **Build cost:** Low to medium. Crossing water only means leaving the water out of what blocks it. The Mine already shows how to delay a death.
- **Combines with:** The Clock Scribe, because sparks can lie in front of the one gap in its wall. Also the Candle Clock, because the Eggs tempt you away from the target that is running out of time.

### Pump Pair (floor 3, two medium bodies)

- **Real device:** Al-Jazari's pump with two opposed cylinders, from his book finished in 1206. [One piston draws while the other pushes, so the flow never stops](https://aljazaribook.com/en/tag/al-jazari/page/3/).
- **In a fight:** Two pumps, joined by a thin visible link, try to stand on different sides of you. One pushes a short, curved wave of water at you while the other draws. Then they swap. The drawing pump has its valve open and takes double damage.
- **What you must do:** Dodge the wave from one side and shoot the other side, then turn round. When one pump is destroyed, the other has to stop and draw for itself, so you see and feel that the pressure drops.
- **Closest to:** The Hour Figure, which shares a clock with others but not a task, and the Water Bearer, which pours long lines. No boss has two linked bodies that take turns. The Loose Gears share a health bar, which is a different idea.
- **Art:** 28x28, one sheet used for both, with the second mirrored. It needs two clear states, valve closed and valve open, plus a small link sprite.
- **Starting values:** 11 health each, speed 28, distance 130, warning 0.6 s, a wave of 5 at speed 115, a swap about every 1.6 s, at most one pair per wave.
- **Build cost:** Medium, and the riskiest of the four. The pair must spawn together and find opposite places, and walkers cannot cross the channels.
- **Combines with:** The Moving Egg, which crosses the space between them. Avoid the Peacock Fountain in the first version, because two large formations plus a swap is much to read at once.

### Table Galleon (floor 1, medium, later)

- **Real device:** The [Mechanical Galleon](https://en.wikipedia.org/wiki/Mechanical_Galleon) by Hans Schlottheim, about 1585. This table ship rolled on wheels, played music and fired its guns with smoke.
- **In a fight:** It rolls in slow curves and never aims. It fires its small guns one after another along one side, then turns and fires the other side.
- **What you must do:** Stay in front of it or behind it, where no guns point.
- **Closest to:** The Organ Gun on floor 2, which turns its rows towards you. The Galleon ignores you, so your position decides everything.
- **Art:** 32x32, seen from above so that it can turn: gold hull, three masts, tiny guns.
- **Starting values:** 16 health, speed 35, warning 0.6 s, 5 shots per side 0.15 s apart at speed 100, at most one per wave.
- **Build cost:** Low.
- **Combines with:** The Ballista, whose aim line can force you out of the safe place at the bow.

Two findings about floor 1 cost less than a new enemy. The Spring Hopper and Tin Beetle feel almost alike, with the same movement and speeds of 75 and 80. The Cog Turret, Spring Hopper and Steam Mortar also have no warning before they fire, although your own rule asks for at least 0.35 s before every dangerous attack.

## What other games teach: one enemy, one broken habit

The Gungeon wiki lists well over 100 enemies, but they come down to about 14 jobs (the researcher's own grouping). Most small ones have 10 to 25 health and one attack idea. The differences come from how they move, what shape their bullets make, what happens when they die, and what changes when they are hurt or alone. Unless another link is given, the Gungeon examples come from the [wiki's enemy page](https://enterthegungeon.wiki.gg/wiki/Cult_of_the_Gundead).

| Job | Example | Why it works | Lesson for this game |
|---|---|---|---|
| Plain filler | Bullet Kin, 15 health, single shots | Harmless alone, but makes every other enemy harder | Floors 2 and 3 need this most: Hare and Egg |
| Direction | Shroomer fires a V, so standing still is right | It turns a normal reflex into a mistake | The Trebuchet does this with running away |
| Sniper | Sniper Shell shows a laser, then one fast shot | The threat is a countdown you can see | The Ballista and Mirror Sentry already do this |
| Hittable only at certain times | [Lead Maiden](https://enterthegungeon.wiki.gg/wiki/Lead_Maiden) opens only to fire | The moment to attack is also the dangerous one | Pump Pair, but gentler: normal damage always, double while drawing |
| Supporter | Gunsinger strengthens one ally and stops when hurt | It sets an order of targets, and you can interrupt it | The Drum Major is enough, once it has company |
| Dangerous death | Nitra's explosions point away from the player | You choose where and when to kill | The Egg's last ring |
| Splitter | Blobulon becomes two, then four | One target becomes a crowd | Good, but needs new room code; later |
| Area taker | Bullet Shark leaves bullets beside its path | A barely successful dodge is not enough | The Egg's sparks |
| Unkillable hazard | Lead Cube slides when you line up with it | Forbids a row and a column | Leave this to your room hazards |
| Last one standing | Chain Gunner throws its chain when alone | Keeps the end of a wave interesting | The surviving Pump, with a visible change |

Other roguelites confirm the same idea. In The Binding of Isaac, the Mask cannot be hurt, but [killing its partner, the Heart, kills it too](https://bindingofisaacrebirth.wiki.gg/wiki/Monsters). Two enemies are already a small puzzle, which suits your waves of 2 to 4. In Dead Cells, the Protector cannot attack at all. It [shields everyone near it, and lightning shows whom it protects](https://deadcells.wiki.gg/wiki/Protector). The lesson is that a link between enemies must be visible, so the Pumps need their link sprite. In Hades, the developers gave [every enemy in Asphodel its own way to cross the magma](https://threadreaderapp.com/scrolly/1311777010239193088). Your castle has water in all 11 fight rooms, and no normal enemy uses it.

The complaints are just as useful. In two old Steam threads ([first](https://steamcommunity.com/app/311690/discussions/0/364040166681144368/), [second](https://steamcommunity.com/app/311690/discussions/0/135510669591162184)), players mostly named unpredictable bullets, attacks from outside the view, enemies that appear right beside them, and too little time to react. One player disliked being hit by a sliding block they had not seen, and found the version with a fire trail easier because the trail shows it (player opinion). For this game that means no teleporting next to the player, visible paths, and at most one enemy per wave whose bullets stay in the room.

You also do not need many types. By the wiki lists, Gungeon's main floors hold about 34 to 60 names, and [the first floor](https://enterthegungeon.wiki.gg/wiki/Keep_of_the_Lead_Lord) alone has 34. Regions in Nuclear Throne have only [about 3 to 9](https://idntg.pages.dev/areas/main) (the researcher's count). Eight types on each of your floors is a sensible goal, in my judgement. Gungeon's useful idea is its structure: a shared core of simple enemies plus a few specials that belong to each floor.

I found no statement from Dodge Roll, the makers of Gungeon, about warning times or enemy mixes. Dave Crooks did say that hand-designed rooms are ["more fun and more fair"](https://gamedeveloper.com/design/q-a-the-guns-and-dungeons-of-i-enter-the-gungeon-i-). Returnal's director is the clearest voice on mixes: his team listed the roles each area needed and [tested enemies in pairs](https://blog.playstation.com/?p=348148).

## Room mixes: leave types out instead of adding more

Each room now rolls its enemies one by one from a weighted list. On floors 2 and 3 that list always contains all six types, and only the weights differ, from 1 to 3. A normal wave shows about 2 to 3 different types on average (calculated from your data). Some rooms are exact twins: siege 07 and 10, castle 07 and 10, and castle 01 and 11 have the same spawn rules. A room therefore has its own layout and look, but not its own fight.

The better way is to let each room list only 3 or 4 types that ask for something together. The room looks were finished on December 25, and they are an ideal guide, because the player can then learn what a kind of room usually holds.

**Floor 2**

| Rooms | Types to list | What the fight is about |
|---|---|---|
| Armouries (01, 03) | Pavise Automaton, Drum Major, Organ Gun, Rocket Hare | A garrison: break the drum or get round the shield |
| Timber stores (07, 09) | Trebuchet, Scythed Chariot, Rocket Hare | A siege yard: you are pushed from place to place |
| Model workshops (04, 11) | Aerial Screw, Mirror Sentry, Rocket Hare | Flying rings while a beam wants you behind cover |
| Map rooms (05, 08) | Mirror Sentry, Trebuchet, Pavise Automaton | Cover helps against one and not against the other |
| Basic 02 | Scythed Chariot, Pavise Automaton, Organ Gun, Mirror Sentry | Lanes and shields |
| Basic 06 | Aerial Screw, Drum Major, Scythed Chariot, Rocket Hare | Movement |
| Basic 10 | Organ Gun, Aerial Screw, Drum Major, Pavise Automaton | Slow and heavy |

**Floor 3**

| Rooms | Types to list | What the fight is about |
|---|---|---|
| Water gardens (04, 05) | Water Bearer, Pump Pair, Moving Egg | Everything uses water |
| Music rooms (07, 08) | Hour Figure, Peacock Fountain, Lantern Keeper | Rhythm |
| Astronomers' rooms (06, 11) | Clock Scribe, Hour Figure, Moving Egg | Reach the gap while something fast disturbs you |
| Lantern halls (03, 09) | Lantern Keeper, Candle Clock, Moving Egg | Aimed fire and a burning clock |
| Basic 01 | Water Bearer, Candle Clock, Hour Figure | Lines and timing |
| Basic 02 | Peacock Fountain, Clock Scribe, Lantern Keeper, Moving Egg | Gaps under pressure |
| Basic 10 | Pump Pair, Peacock Fountain, Lantern Keeper, Moving Egg | The mixed test; keep the Pumps and the Peacock from rolling together if you can |

Let a pair of Hares or Eggs use one place in the wave, and a Pump Pair two places. With one pair of each per wave and otherwise the present limits, every room above can still fill its largest wave. The bell rooms can keep all types, because a mixed final test suits them.

You can try this before drawing anything: use the tables without the new names and fill the holes with old types for now. Give the timber stores the Organ Gun and Aerial Screw, the model workshops the Scythed Chariot, and the map rooms the Organ Gun. On floor 3, give the water gardens the Peacock Fountain and Hour Figure, the astronomers' rooms the Lantern Keeper, and the lantern halls the Water Bearer. Later, two additions would help: a rule that the Drum Major only comes with an enemy it can speed up, and a first meeting where a new type appears alone. [Readability advice for action games](https://www.gamedeveloper.com/game-platforms/designing-for-difficulty-readability-in-arpgs) supports the second one, because learning two new patterns at once is hard.

## Ideas checked and set aside

**Good ideas for a second round**

| Idea | Why it waits |
|---|---|
| Turning Fountain (floor 3): switches between [one centre jet and six curved ones](https://aljazaribook.com/en/tag/al-jazari/page/2/) | A strong rhythm, but another standing pattern shooter beside the Peacock. If you want it, let it replace the Peacock in some rooms. |
| Combination Chest (floor 3): [four dials](https://aljazaribook.com/en/tag/al-jazari/page/3/) fire along their notches and line up for one big volley | Same problem, and four small dials are hard to read at 28 px. |
| Caltrop Sower (floor 2): scatters [four-pointed spikes](https://en.wikipedia.org/wiki/Caltrop) that later fire in a cross | The best third enemy for floor 2, but its lying spikes should be tested after the Egg's sparks. |
| Clock Keg (floor 2): a keg with a dial that counts down, based on the [clockwork fuse used at Antwerp in 1585](https://en.wikipedia.org/wiki/Hellburners) | Readable, but the Candle Clock and Spring Mine already cover "deal with it in time" and "it explodes". |
| Ball Tower (floor 1): a [ball circles down a tower](https://artsandculture.google.com/asset/rolling-ball-clock/9gFTASf_iFjVkw) and drops bullets | Pretty and readable, but floor 1 needs new enemies least. |
| Clockwork Pigeon (floor 2, already in the design document) | Still valid as a flyer that follows a visible wire. It needs a different credit, see below. |

**Rejected**

| Idea | Reason |
|---|---|
| Bombard with bursting shell | It was the top pick in the historical notes, but bombs that burst into rings belong to the Ornithopter on the same floor. The Trebuchet keeps the good part, danger that lands elsewhere. |
| Hare that shoots across the room, bounces and leaves a trail | Too close to the Chariot's lane and the bouncing Loose Gears. The recoil version replaces it. |
| Steam cannon | Repeats the Ballista or the Steam Mortar. |
| Battering ram | Repeats the Chariot and would be mostly a body attack. |
| Petard enemy | The Petard is already a fitting, so the name would confuse. |
| Mantlet cart (a rolling wall for allies) | Too close to the Pavise Automaton. |
| File Cutter | The Toolmaker boss already owns the hammer. |
| Wick Cutter | Too close to the Candle Clock. |
| Falcon or serpent | The Elephant Clock already uses both. |
| Healer | Healing is hard to see and slows small fights down. It was also rare in the games studied. |
| Teleporter or hidden attacker | Players complained most about threats they could not foresee, and hiding needs extra work in the code. |
| Thief that steals cogs or watch charge | It exists in Isaac, but it breaks your direction of bullet patterns first. |

**A correction for the design document.** `docs/GDD.md` calls the Clockwork Pigeon "Da Vinci's mechanical bird". No evidence for a mechanical pigeon by Leonardo was found. The known ancient flying dove is credited to [Archytas of Tarentum](https://www.smithsonianmag.com/arts-culture/a-brief-history-of-robot-birds-77235415/), about 350 BCE. Very little is known about it, so treat it as a legend. It may have hung from a cable, which would explain a flight along a wire. I have not changed the document.

## A fourth floor in Alexandria fits, but not yet

Ancient Alexandria is the right choice if you ever add a floor. It keeps your idea that every floor is older than the last, and it offers real machines with new rhythms. The best four are these:

- **The polybolos**, a [repeating catapult](https://en.wikipedia.org/wiki/Polybolos) with a hopper and chain. It could fire a steady stream and stop only to refill.
- **The owl and the birds**, where [the birds sing while the owl looks away and fall silent when it turns to them](https://kotsanas.com/exhibits/pneumatic-automata/the-hydraulic-automaton-of-the-chirping-birds/). The birds could shoot only while the owl looks elsewhere.
- **The steam ball**, a [ball spun by two steam jets](https://en.wikipedia.org/wiki/Hero_of_Alexandria), which naturally makes a spiral that speeds up.
- **The theatre cart**, Hero's [self-moving stage](https://en.wikipedia.org/wiki/Hero_of_Alexandria), whose doors could open on a new pattern each time.

I would not build it now. Floors 2 and 3 each have 11 fight rooms and three bosses, so a floor of the same size also means tiles, about six enemies, music, texts in two languages and a new balance pass. Your roadmap still lists full playtests, the balance pass, much of the final art and the hand-in. Four enemies and better room mixes improve floors that every long run already visits. Decide again after the hand-in, or once the new enemies have been played.

If you do build it, show the temple machines as plain technical devices. Treat Archimedes' burning mirrors as a legend, as your design document already does. One more sentence there needs care: it says Hero's automata were the first machines that moved on their own. The owl automaton goes back to Philo, whom Hero improved upon, so Hero was not the first.

## What is uncertain

- **Fun and readability are untested.** Nothing here was built. The Pump Pair is the least certain, because the two may not find good places around the channels.
- **"Feels alike" is read from data.** You have played these floors and I have not. If the Water Bearer and the Peacock feel different to you, trust that.
- **Community numbers can be wrong.** Wiki pages were read through a tool that summarises them, so check a number before you reuse it. No reliable warning times or bullet speeds from Gungeon were found.
- **The player opinions are few and old.** They come from two threads from about 2016 and 2017, written mostly by annoyed players. No thread about favourite enemies was found.
- **Some history is second-hand.** The details of al-Rammah's egg and the Archytas dove come from search summaries, not from reading the full pages. Check them before you use them in lore texts.
- **No source gives a right number of types per room or floor.** Three or four per room and eight per floor are my own judgement.

## Conclusion

The research changes the question. The tower does not lack attack patterns; it lacks enemies that change what the existing patterns mean. An Egg in front of the Clock Scribe's gap makes an old enemy new again without a single change to the Scribe. That is cheaper for one person who draws everything than ever more complicated shooters.

A good first test is small: change the lists of two rooms per floor, play them, and only then draw the Hare. If the rooms already feel different, you know the mixes work. For every later idea, ask which habit the enemy breaks and which three current enemies become more interesting beside it. If you cannot answer both, it belongs in the notes.
