# Clockwork Bullet Hell: Game Design Doc (one page)

**Genre:** top-down bullet hell roguelite, room by room, boss focused.
**Engine:** Godot 4. **Art:** pixel art, clockpunk (brass, gears, steam). **Deadline:** June 2027.

## Pitch
Fight through a clockwork tower room by room. Your health is a wristwatch, and every watch you find gives a power that you pay for with your own health.

## Core loop
1. Enter a stage: a short chain of rooms (combat, then a treasure or rest room midway, and a shop paid with brass cogs from enemies right before the boss).
2. Clear rooms: doors lock until all enemies are dead.
3. Reach the boss room: one boss is picked at random from the stage roster.
4. Beat the boss, pick a reward, go to the next stage. Die and you are back in the workshop.

## The hook: watches
- The HUD health bar is a wristwatch: 12 ticks on the face = 12 HP pips, lit when full.
- **One watch per run**, picked at the workshop rack before the run (variety later also comes from guns).
- **Winding:** each watch's spring winds up as you deal damage. Fully wound, the ability is free. Used early, you **overwind** it and pay ticks for the missing part (up to the watch's tick cost when the spring is empty). Health for power stays the emergency option, and defensive watches don't cost the hit they save you from.
- Spent HP does **not** regenerate. Restored by pickups plus a small refill after each cleared room.
- Not all watches are time based. Examples: **Stopwatch** (freeze enemy bullets for 2 s), **Pocket Bellows** (steam blast clears nearby bullets), **Gearheart** (next 12 shots pierce, double damage).

## Unlocking watches
Stronger watches need more pieces. Hints are cryptic and clockwork-flavoured, never grind counters.
| Tier | Recipe | Where |
|---|---|---|
| 1 (brass) | one challenge **or** one codex folio | unlocks at once |
| 2 (silver) | folio + challenge + banked cogs | crafted at the workshop bench |
| 3 (gold) | boss part + folio + hard challenge + banked cogs | crafted at the workshop bench |
- **Codex folios** (Da Vinci-style blueprints) come from sealed cases in rooms and from treasure chests. A folio for a tier 3 watch only shows up once you own its boss part.
- **Boss parts** drop when a boss dies (The Mainspring: Coiled Mainspring, The Da Vinci Tank: Turret Ring).
- **The watchmaker's workshop** is the hub between runs: a room you walk around with the bench (craft), the watch rack (loadout), the codex lectern (all watches and stats) and the tower door (start a run).
- **Kept between runs** (save file): unlocked watches, done challenges, folios, boss parts, banked cogs, the picked watch, stats. A run banks its cogs: all of them on a win, half on a death. Folios and parts are kept when picked up, even if you die.
- Current watches: Pocket Bellows (start), Tempo Regulator (tier 1: clear a room in 20 s), Gearheart (tier 2: folio + boss without a hit + 40 cogs), Mainspring Heart (tier 3: ring of 24 bullets; Coiled Mainspring + folio + 3 rooms in a row without a hit + 80 cogs). Later ideas: Stopwatch, Pendulum (blink), Orrery (orbiting shields, part from the Da Vinci Tank), Vitruvian Gyro (ornithopter drone, part from the Ornithopter).

## Watch fittings (in-run mods, design, not built yet)
The run's one watch has slots for **fittings**: small clock pieces found during a run that change it. Fittings are **lost when the run ends**. They are not **boss parts**: boss parts are kept forever in the parts drawer and are only used to craft Gold watches at the bench. Fittings never go in a recipe.
- **Slots:** Balance (changes the ability), Barrel (changes the winding), Gear Train (changes your shots). Better watches hold more fittings, so a higher tier is also worth crafting for its synergies:
  | Tier | Fittings | Slots |
  |---|---|---|
  | Brass | 2 | Balance, Barrel |
  | Silver | 3 | Balance, Barrel, Gear Train |
  | Gold | 4 | Balance, Barrel, 2x Gear Train |
  Why Gold gets 4, not 5, and why the extra slot is Gear Train: Gold already has the strongest ability and the hardest recipe, so a 2nd Balance (stacking ability strength) would snowball. Gear Train has the most fittings (4 by stage 2) and the best combos (split + bounce + pierce + curve). The counts are one tweakable file (`data/fittings/slot_table.tres`). If Gold runs fill up too easily, find fewer fittings per run and make each more unique instead of cutting slots.
- A fitting is held once at most (a 2nd copy can't be fitted). Picking one up for a full slot swaps out the oldest fitting there; it drops on the floor.
- **Where from:** treasure rooms (pick 1 of 2), the shop (cogs), a boss kill (pick 1 of 2, the boss reward choice; some fittings only come from here).
- Fittings must work on every watch, so they change shared numbers (ability `strength`, wind, bullets), never one watch's own code.
- **Starting six** (one 16x16 icon each, plus slot frames on the wristwatch HUD):
  | Fitting | Slot | Effect | Found |
  |---|---|---|---|
  | Grasshopper Lever | Balance | ability 40% stronger (longer, wider or more bullets) | treasure, shop |
  | Strike Hammer | Balance | ability fires again 1.5 s later at half strength | treasure, shop |
  | Fusee | Barrel | spring winds 35% faster | treasure, shop |
  | Windlass Ratchet | Barrel | 30% of the wind stays after using the ability | treasure, shop |
  | Crown Wheel | Gear Train | shots bounce once off walls | treasure, shop |
  | Cannon Differential | Gear Train | every 4th shot splits into 3 | boss reward only |

## Boss roster: Da Vinci inventions (design, not built yet)
Two bosses per stage (stages 1 and 2 get a third), one picked per run. A boss **never gets weaker during the fight**: no breakable pieces and no lost attacks, each phase is harder than the last. All rewards come from the kill: every boss drops its **boss part** (for Gold crafting) and a pick of 1 of 2 fittings.
| Stage | Boss | Fight | Boss part |
|---|---|---|---|
| 1 | The Mainspring | sways, spins, rings and spirals | Coiled Mainspring (Mainspring Heart) |
| 1 | The Da Vinci Tank | rolls at you, cannon volleys, telegraphed ram | Turret Ring (Orrery) |
| 1 | (3rd boss, to pick) | candidates: Mechanical Lion (prowls, shadow-telegraphed pounce, roar ring, chest opens into a bullet bloom) or Self-Propelled Drum (rolls on a track, drum strikes send out shockwave rings) | (to pick) |
| 2 | The Ornithopter | flies over the room, its shadow shows where it lands; drops bomb lines, wing gusts bend your bullets | Ornithopter Wing (Vitruvian Gyro) |
| 2 | The Giant Crossbow | huge siege crossbow at one end of the room: giant bolts down lanes, fans of small bolts from both arms | Bowstring (crossbow gun) |
| 2 (3rd boss, Dec 18) | The Mechanical Knight | Da Vinci's robot knight: sword sweeps, a shield blocks shots from the front so you circle it; phase 2 rides the self-propelled cart. Must not copy the Pavise Automaton: its shield turns slowly toward you and its attacks are bullet patterns, not just melee | Knight's Gauntlet (no watch yet) |
| 3 (stretch) | to pick | ideas: Elephant Clock, Musical Boat (see Story) | (to pick) |
- The self-propelled cart is the Knight's phase 2, not its own boss: a rolling, ramming boss would repeat the Tank.
- Each boss is a placed scene, visible in the editor.

## Stage 2: the Siege Loft (design, Dec 17, not built)
- **Vibe:** distinct from stage 1 but the same mood (dark, lamp-lit). Leans on Da Vinci's war and flying machine designs, less pure clockwork. Muted terracotta floor, plaster and timber walls, canvas and rope details.
- **New enemies (4):** Aerial Screw (Da Vinci's helicopter screw: flies over cover, drops slow bullet rings), Organ Gun (multi-barrel gun: fires one row of bullets, then turns to the next), Pavise Automaton (simple shield-bearer that blocks shots from the front, so you flank it; foreshadows the Mechanical Knight but stays simple so the boss keeps its own moves), Scythed Chariot (small cart, charges in straight lines with spinning blades). Glider cut.
- **Enemy direction from now on:** bullet-hell shooters first (patterns, rings, rows); keep charging and melee rare so the bosses stay unique.
- **Stage 1 enemies in stage 2 (decided Dec 17):** Ballista, Steam Mortar and Wind-up Soldier (the garrison) only; no Cog Turret, Spring Mine, Cuckoo, Spring Hopper or Tin Beetle. Mix: about 75% new stage 2 enemies, 25% stage 1 (one number in `data/stages/stage_2_enemies.tres`).
- **Bosses:** The Ornithopter, The Giant Crossbow and The Mechanical Knight (third boss, Dec 18; see the roster). The Bowstring unlocks a **crossbow gun** (a gun, not a watch).
- **Fittings:** Remontoire (Barrel, the spring winds slowly on its own), Fletched Rounds (Gear Train, shots pierce 1 enemy); boss-only Feather Vane (Ornithopter, shots curve slightly toward enemies) and Tiller Latch (Crossbow, every 6th shot is a heavy bolt). Later: more unique fittings that change how you play, not just numbers.
- **Hazards:** undecided (Clock Hand, Gear Conveyor, Escapement Gate not planned yet).
- **Getting there:** the gear stair (option A under Story, picked Dec 17) carries HP (+4 ticks), watch, spring, fittings and cogs to stage 2.
- **In the story:** floor 2 of the tower, the Renaissance floor.

## Moving clockwork rooms (prototype built, Dec 2026; kept as is, no gear ring)
Some rooms are machines: their hazards run on one shared timer, so a room has a pattern you learn, not random noise. This is plain hazard timing, not a music or rhythm system: the game is not built around a beat.
- **Hazard timer:** one `TowerClock` autoload counts fixed steps (0.6 s each; the code calls them beats). It pauses with the game and restarts with a short calm lead-in when a room starts. Every hazard acts every `every_n_beats` steps, shifted by `beat_offset`, so two pendulums can swing in turn.
- **Telegraph rule:** every hazard warns exactly 1 step before it hurts (rattle, glow, steam puff, sound). Same warning length everywhere, so players learn it once.
- **Narrow spaces:** hazards only matter where you can't walk around them, so they go in corridors, lanes and gaps in inner walls (a pendulum swinging across a corridor, vents in a row down a lane), and in front of treasure (the chest in an alcove behind them).
- **Hazards (5):**
  | Hazard | What it does |
  |---|---|
  | Steam Vent | floor grate; blasts a short column on its step, 1 tick of damage |
  | Pendulum | blade on a pivot; swings across its arc and hurts while it passes the bottom |
  | Clock Hand | long arm on a floor dial; jumps one notch per step like a second hand, hurts on contact |
  | Escapement Gate | wall piece that slides open/shut every few steps; blocks bullets and movement while shut |
  | Gear Conveyor | floor belt that pushes player, enemies and pickups; reverses every few seconds |
- **Who they hurt:** player (1 tick, dash i-frames work) and enemies. Luring enemies into them is a skill. Hazard damage does **not** wind the watch spring and gives no extra cogs, so it can't be farmed.
- **Readability:** hazards never shoot bullets. They sit below bullets (z-index) in dull brass with a red telegraph; bullets keep the bright colours. At most 2 hazard types per room, and clock rooms get fewer enemies (spawn rule budget). "Reduce flashes" swaps the glow for an outline.
- **Scenes:** each hazard is a placed instance (`scenes/hazards/*.tscn`) under a new `Hazards` node in the room, with its numbers as exports. An editor-only outline shows the swept area and the gate's shut position (a gizmo, not art; art is a PNG per `assets/README.md`). The Rooms dock's "Build in open room" gets the hazards in its palette, and the room checker gets hazard rules: no hazard on a door, the player spawn or a spawn area, and at every moment of the cycle there is a safe path between all doors.
- **Enemy pathfinding:** hazards are not under `Obstacles`, so the baked nav floor ignores them. `EnemyBrain` asks the room "is this spot dangerous in the next step?" and steps aside, like its bullet dodge. A gate's doorway is cut out of the main bake and gets its own small nav region that turns on only while the gate is open. The conveyor just adds a push.
- **Where:** stage 1 has 2 or 3 clock rooms with one gentle hazard each; stage 2 leans on them (its theme).
- **Watches and unlocks:** no new currency, recipe or crafting step. Clock rooms only feed the existing systems: sealed folio cases can sit behind a gate or pendulum, and one challenge ("clear 3 clock rooms without a hazard hit") can be a tier 1 recipe or a tier 3 hard challenge. Open idea, not decided: the Stopwatch also stops the hazard timer.
- **Gear ring (dropped Dec 17):** part of a floor is a ring of 4 rooms around a hub room. Pulling a lever or clearing a room turns the ring one step, so different rooms line up with the hub's doors; the minimap turns with it, so you can still plan a route. Risks: the doors must line up after every turn, and the ring must never cut you off from the boss.

## Player
Move (WASD), aim (mouse), shoot, dodge roll with brief invincibility, use watch ability. One starting gun, a few gun pickups per run.

## Scope (realistic)
| Item | Target |
|---|---|
| Stages | 2 (stretch: 3) |
| Bosses | 2 per stage |
| Normal enemy types | 3 to 4 |
| Watches | 4+ (no cap) |
| Guns | 3 to 4 |

Cut order if behind schedule: stage 3, then gun variety, then extra watches. Bosses are never cut.

## Story (light, Dec 17, extended Dec 18)
**Keep it light:** the game never relies on story. Short scenes with a little dialogue only in the intro, the flashback tutorial and the ending (all skippable, no dialogue trees, no voice acting needed). Everywhere else: floor title cards and one-line item and watch text.
- **Setup:** you are the **apprentice of a master inventor** who vanished inside his own tower. Since then his machines run on their own, and the great tower clock keeps winding them tighter, so they attack anything that moves. You climb the tower to stop it.
- **Watches:** each watch is one of the master's timepieces; its spring holds the wearer's life. That is why your HP is a watch and why winding powers it.
- **The tower:** clockwork on the outside (the master's own work). Inside, he stored the machines he collected and rebuilt **floor by floor, sorted by era**. Each stage = one floor = one era with its own look, enemies and bosses.
- **Era rule:** pre-industrial only (no electricity, no factories, no robots beyond automata), so it never turns into a sci-fi mix. Machines are based on real history but can be exaggerated: unrealistic but grounded, like the Da Vinci Tank.
- **The master:** seen **only in the flashback tutorial** and at the very end. In runs he is never seen; his notes on folios and item text are all you have of him. The master in the flashback is the real one; the voice you hear at the top is not (see Story bible v1).
- **At the top:** the master mechanism that drives the tower clock (final boss, if there is time). It speaks with a copy of his mind, not with him.
- **Ending (satisfied, a bit sad, on the warm side; full design in `ENDING.md`):** beaten, the copy kneels and you take the missing gear out of its chest. Behind the dial the real master is wired into the clock, too weak to move. On his bench lies his **unfinished watch**. You set the gear and wind it, the wires slip off his arms, and the watch takes over holding the hour; the tower clock slows, then stops, and the machines on every floor fall still. Morning comes over the town, and in the last picture you sit at the Bench in his place, with his watch on your wrist, and pull out the second stool for a kid with a broken clock. A light still burns at the top of the tower. The Master's Watch as a **final unlock** is planned separately. No time-travel "kill your past" plot, nothing taken from Enter the Gungeon's story.
- **Style:** clockpunk (clockwork tech in a pre-industrial world), not steampunk: steam only as small puffs and vents.

| Floor | Stage | Era and look |
|---|---|---|
| Base | Apprentice's Bench (hub) | your bench at the foot of the tower: watch rack, crafting, codex. Called the Bench so it doesn't clash with stage 1's name |
| 1 | The Master's Workshop | the master's own floor: his clocks, springs and unfinished prototypes (why the Da Vinci Tank is already here) |
| 2 | Siege Loft | Renaissance: Da Vinci's war and flying machines |
| 3 (stretch) | The Castle Clock | **Medieval Islamic, after al-Jazari** (recommended Dec 18): water clocks, the elephant clock, musician automata; tiled floors, arches, water channels. Machines only, no religious imagery. (Antiquity and Baroque stay as ideas for later floors.) |
| Top | Master mechanism | final boss, if there is time |

**Climbing between floors** (replaces the Gungeon-like lift; same job: carries HP, watch, fittings and cogs over):
- **A. Gear stair (picked and built Dec 17):** the wheel stands in the boss room against the wall next to the top door, visibly jammed during the fight (as if the boss holds the key, but there is no key to pick up). After the kill, walking up to it unjams it and its teeth fold into a stair; E climbs. Only visuals and lore, no gameplay change. Killing the boss stops the floor's drive; a giant escapement wheel in the boss room jams and its teeth become a stair up (`escapement_stair.tscn`).
- **B. Pendulum ride:** the tower's great pendulum swings through a shaft in the boss room; grab it and it flings you up to the next landing. Needs a short swing animation.
- **C. Clock hand:** climb out onto the tower face and ride the giant minute hand up. Shows the clockwork outside once per stage; needs an outside backdrop and a short transition.

**Tutorial as a flashback:** before he vanished, the master trains you in his workshop. He talks you through move, aim and shoot (at his practice automata), dodge (he fires slow test shots), reload, winding a watch and using it, and E to interact. It ends with the tower clock striking and him gone, then cut to now. Plays on first launch, replayable from the menu. Contextual first-time prompts in runs stay.

**Watch lore (every watch must feel distinct):** each watch has its own kind of ability (defend, control, attack, summon), its own face and hands in the HUD, and its own winding sound. One line each, shown in the codex:
| Watch | Lore line |
|---|---|
| Pocket Bellows | "The master's first watch. Breathe on it and it breathes back." |
| Tempo Regulator | "Tuned to his own heartbeat, so the world has to keep his pace." |
| Gearheart | "A watch with a gun's temper. He never finished the safety." |
| Mainspring Heart | "Wound from the floor's own mainspring. Let it go all at once." |
| Vitruvian Gyro | "A toy for the wing he never flew. It flies for you instead." |
| Stopwatch (idea) | "Press, and the tower holds its breath." |
| Pendulum (idea) | "Swing out, swing back. Never twice in the same place." |
| Orrery (idea) | "His heavens in brass, set to orbit you." |
| Master's Watch (final unlock) | "Unfinished. You finished it." |

**Floor title cards** (name, era line, on entering a floor):
- Floor I, The Master's Workshop: "His own floor. Nothing here is finished."
- Floor II, The Siege Loft: "Renaissance. Every drawing built, every war machine wound."
- Floor III, The Castle Clock: "After al-Jazari. Water keeps the hours here."
- The Top: "The mechanism that winds them all."

**Intro** (first launch, right after the flashback tutorial; text over a few still pictures, then in-engine at the Bench; about a minute, skippable):
1. The tower at night. "The master never told me what was on the top floor."
2. The clock face. "The night he went up to finish it, the great clock struck thirteen."
3. Machines twitching in the dark. "Since then the tower winds itself. Every hour a little tighter."
4. At the Bench, his note is pinned to the watch rack: "If I'm not down by morning, don't come up. If you come up anyway, take a watch and keep it wound."
5. Apprentice: "That was forty mornings ago." Control starts; the watch rack is the first thing you use.

**Flashback lines** (the master, a few per tutorial step): "Aim with your eyes, not your hands." / "A spring you don't wind is just wire." / "Roll. My tests don't miss twice." / "Good. Again, faster."

**Item texts** (one short line under the stats):
- Fittings: Grasshopper Lever "Jumps a tooth, gains a beat." Strike Hammer "Every strike rings twice." Fusee "A cone of chain that winds even." Windlass Ratchet "It never quite lets go." Crown Wheel "Turns your shots on their side." Cannon Differential "Taken from the Tank. Every fourth turn, a cannon." Feather Vane "Your shots feel for the wind." Tiller Latch "Hold, hold, release." Remontoire "Winds itself a little, always." Fletched Rounds "Feathered to fly through."
- Boss parts: Coiled Mainspring "Still warm with stored force." Turret Ring "A ring that wants to turn." Ornithopter Wing "Canvas, ash wood, and one good flight." Bowstring "Taut enough to pull a wall."
- Cogs: "Brass from broken machines. The bench takes it." Codex folio: "A page in the master's mirror-writing."

**Final boss lines** (the master mechanism, one per phase, spoken by the pin-barrel copy in the master's voice: smooth, certain, a little too calm): "You kept it wound. Good." / "It isn't finished. Neither am I." / "Then finish it."

**Ending** (after the final boss; still pictures + text, about a minute, skippable):
1. The mechanism winds down and the pin barrel goes quiet. Behind it, wired into the gears, sits the master: thin, grey, awake. His coat hangs on the chair next to his bench.
2. The real master speaks for the first time, plainer and warmer than the copy, like in the flashback: "That wasn't me up there. You heard the difference, didn't you?"
3. The unfinished watch, one gear missing. Engraved in the lid: "For my apprentice, when you're ready." You set the gear and wind it; the hour runs out of the clock and into the watch. Apprentice: "I kept it wound."
4. The great clock slows, then stops. "Floor by floor, the tower went quiet. Down in the town, the clocks caught up."
5. Last picture: you at the Bench in morning light, his watch on your wrist; he stays at the top, too frail for the stairs. The Master's Watch unlocks.

**Decided Dec 18:** the Mechanical Knight is stage 2's third boss.

### Story bible v1 (Dec 18, Yasin)

#### The stakes: the stolen thirteenth hour

The one idea that explains everything: **the extra hour was stolen, and it compounds.** "Every hour a little tighter" from your intro becomes a debt growing with every strike.

- **The hour has a victim.** The master borrowed the thirteenth hour from the town below. Its clocks fall further behind every night. If the hour is never closed, the debt comes due all at once.
- **The order, taken literally.** His last order to the machines was: *"Keep the tower running until I'm done."* So they stop anything that interrupts. They are not sad and not confused. They are dangerous, and you destroy them.
- **Earlier visitors.** Forty mornings have passed. People from the town climbed before you: a lantern, a satchel, a boot on every floor. The tower does not give people back.
- **The stolen hour is story only:** it gives the climb stakes but adds no mechanics (decided Dec 18).
- **What happened to the master (decided Dec 18).** When the hour started to run away, he wired himself into the tower clock to hold it back. Over forty days the mechanism recorded his thoughts onto its pin barrel (like a music box drum). The copy took over the machines. It is the order, and it believes it is him. The real master is still inside, weak, and can't stop it.
- **Why it's bittersweet.** You beat the copy, the barrel goes quiet and the real master speaks for the first time. You wind his watch and the watch takes over holding the hour. He is freed but too frail to leave the top.
- **Two voices.** The flashback master is the real one; the final boss is the copy. Same words, different delivery: the real one is plain and warm, the copy smooth and a little too calm. The player hears the difference at the end.
- **Your death loop.** When your watch runs out, the hour rewinds you to the Bench. No extra cost (decided Dec 18).
- **Final boss = the pin-barrel copy, the order in his voice.** Your three lines stay ("You kept it wound. Good." / "It isn't finished. Neither am I." / "Then finish it."). The copy believes it is him and fights to keep the tower running.

#### Boss and enemy lore lines

Short codex lines. Compare with the texts already in the game's codex and keep what is better.

#### Stage 1: The Master's Workshop

- **Wind-up Soldier:** "Wound for the drill ground. Drills on anything that moves."
- **Cog Turret:** "Bolted down to guard a door. The door is gone. It still guards."
- **Spring Mine:** "Left under the floor for a test. The test is still running."
- **Cuckoo:** "Sings the hour. Lately, it sings the thirteenth."
- **Spring Hopper:** "Built to cross a workshop in three bounds. Crosses you instead."
- **Tin Beetle:** "Tin plate, no brain, no brakes."
- **Ballista:** "Built to hold a wall. There is no wall, so it holds you."
- **Steam Mortar:** "A small cough of steam. Then the floor leaves."
- **The Mainspring (boss):** "The tower's heart, wound past its limit. It hums the tightening."
- **The Da Vinci Tank (boss):** "His prototype. He locked it away because it wouldn't stop."

#### Stage 2: The Siege Loft

- **Aerial Screw:** "Lifts on a linen spiral. Drops what it carries on you."
- **Organ Gun:** "Twelve barrels, one hymn. Nobody stays for the end."
- **Pavise Automaton:** "All shield, no hurry. It knows you will come around."
- **Scythed Chariot:** "Built to ride through armies. You are the army."
- **The Ornithopter (boss):** "Canvas, ash wood, and one good flight. It has had a thousand since."
- **The Giant Crossbow (boss):** "Built to break a wall. The tower is the wall."
- **The Mechanical Knight (boss):** "Still waiting to be told the war is over. Nobody told it."
- Stage 2 story: these are the machines that actually hurt people. The master locked them up because he had seen what they did.

#### Stage 3: The Castle Clock (stretch)

Based on al-Jazari, 1206. Treat it as the oldest and most respected floor: real devices, his name in the codex, no genies or bazaar props. Quiet, water, bronze.

- **The Elephant Clock (boss):** "Chimes the hour. In here, the hour has thirteen." Its chime drops bullet rings, as in your GDD.
- **The Musical Boat (boss):** "Four players, one song. They stopped taking requests." Each instrument is one bullet pattern.
- **Enemy ideas, for later:** water-bearers, hour-figures from the castle clock, lantern keepers.

#### The Top

- **The Master Mechanism (final boss):** "His thoughts on a pin barrel. It plays them back as orders."

#### Loose pages (collectible lore)

13 loose pages, found like folios in chests and sealed cases, read in the codex. They use your folio style, margin notes in his mirror-writing, and together they explain the stolen hour. Thirteen because of the XIII. Samples:

1. "The great clock lost an hour last night. Who took it?"
2. "Nobody took it. It is simply unowned. Interesting."
3. "An unowned hour can be wound. I tried once. It came back thicker."
4. "Wound it again. The village clocks lag behind now. I told no one."
5. "Gave the machines one order: keep the tower running until I'm done. I should have said how long."
6. "They do not tire, they do not ask. Whoever interrupts, they stop."
7. "A man from the village came up with a lantern, asking for his missing hour. I was too late to tell them he was a guest."
8. "The hour won't close. Someone has to hold it from inside the clock. I am wiring myself in tonight."
9. "The barrel has started pricking my thoughts into its pins. Sometimes the machines answer before I give an order."
10. "Left the watch unfinished on the bench, one gear missing. It must not be wound by me."
11. "My apprentice winds slowly and listens to the springs. Good. That is how it is done."
12. "If you are reading this, you climbed anyway. I told you not to. Thank you."
13. "If the clock speaks in my voice, it is not me. Stop it, then wind the watch. It can hold the hour so I don't have to."

Placement: pages 1 to 4 on floor 1, 5 to 8 on floor 2, 9 to 12 on floor 3, page 13 at the top. With more floors, spread pages 5 to 12 evenly. Page 12 echoes your note ("If you come up anyway"); page 13 warns you about the voice at the top before you hear it.

#### The Master Mechanism (final boss)

The tower clock's pin barrel, playing back the copy of his mind. A boss never gets weaker during the fight, so every phase is harder than the last. One line per phase, your canon.

1. **"You kept it wound. Good."** The twelve hour figures fire from their numerals in order around the dial, clockwise. The thirteenth position at the top is empty, and bullets leave from nowhere.
2. **"It isn't finished. Neither am I."** The minute hand and second hand sweep the room as moving lanes. Numerals fall from the dial. The empty thirteenth position starts sending rings.
3. **"Then finish it."** The room tightens like a spring being wound: the arena slowly shrinks and rotates, and the patterns from phases 1 and 2 return faster. Beating it silences the barrel and opens the core onto his bench, where the real master is waiting.

#### The Bench over time (hub changes)

No new systems, only visual changes in the hub that show progress without text.

- The bench lamp gets brighter after each boss.
- The watch rack fills with the watches you unlock.
- Pinned pages from the loose pages collection appear on the wall.
- After the ending: his coat on the second stool, and his watch on your wrist.

### Recommendations (optional, decide later)

#### Recommended new enemies (nothing above is removed)

Following your GDD direction: bullet-hell shooters first (patterns, rings, rows), charging and melee rare so the bosses stay unique.

#### Stage 1 additions

- **Scribe Automaton:** stands at a lectern and writes. Fires slow rows of ink-dot bullets, one row per line. "Copies the master's notes. Has started editing yours."
- **Pendulum Warden:** fixed in place, its bob swings and sprays bullets along the arc. "Keeps time. Not yours."
- **Music Box Dancer:** a small figure on a rotating comb; fires a slow rotating ring that follows its tune. "Only knows one song, and you are the last verse."

#### Stage 2 additions

- **Mirror Sentry:** Leonardo's concave mirror on a stand. Telegraphs a lane, then fires one fast focused shot down it. "Catches the lamp light and aims it at you."
- **Clockwork Pigeon:** Da Vinci's mechanical bird, flies in a V formation and drops feather bullets in a line. "Delivers messages. Only one, now."
- **Drum Major (elite):** a marching drum on legs; each beat sends a shockwave ring and nearby soldiers fire faster. "The garrison keeps step. Keep out of it."

#### Stage 3 additions (al-Jazari)

- **Water Bearer:** tilts its jar and drops slow arcing droplets along a channel in the floor. "Pours the hour out, drop by drop."
- **Hour Figure:** steps out of the castle clock's doors on a fixed beat and fires on the hour. Ties to your `TowerClock` system. "Only appears when it is time. It is always time."
- **Lantern Keeper:** slow orbiting lights that become bullets. "Keeps the lamps lit for a master who isn't coming."
- **Scribe of the Castle Clock:** its pen sweeps one long line across the room. "Writes the hours down. Writes yours."

#### Stages beyond 3 (stretch, pick by time)

Same era rule as your GDD: pre-industrial only, machines only, no religious imagery. Each floor you climb is older and quieter, so the debt in the story feels older too. The Baroque floor is the exception on purpose: it is the future he was building toward.

| Floor | Era and look | Boss ideas | Story role |
| --- | --- | --- | --- |
| 4 | **Antiquity, Alexandria:** marble, bronze, oil lamps, water channels | Heron's Temple Doors (doors that open by fire and water, bullet rings through the gates); Archimedes' Mirror Array (a field of mirrors that focus beams, per the legend) | Hero of Alexandria's automata were the first machines made to move on their own, so this floor is where his craft began |
| 5 | **Song China, Su Song's clock tower (1088):** painted wood, a tower inside the tower | The Armillary Sphere (rings that rotate and open lanes); The South-Pointing Chariot (always faces one direction, its guns do not) | A clock tower inside the clock tower: the tower's own blueprint |
| 6 | **Baroque:** silk, gilt, theatre curtains, Jaquet-Droz and Vaucanson automata | The Writer (a small automaton boy that writes, a mirror of you the apprentice); The Mechanical Duck (Vaucanson, 1739) | He built these last: the future he was building toward |
| Top | **The first hour:** a single water clock, then the mechanism | Master Mechanism (final boss, as before) | Where the borrowed hour began |

If you have time for only one extra floor, take floor 4: it keeps the climb-back-in-time logic and gives you the most new boss patterns (mirrors, gates). The Baroque Writer is the best story idea of the three, but it breaks the era order, so only do it if you build floors 4 and 5 too.

#### The Master's Watch ability (suggestion)

Your roadmap still needs its ability, and it must feel different from defend, control, attack and summon. Idea: **the thirteenth hour as a loan.** For 13 seconds every ability is free and the spring never drains. Afterwards you repay it in ticks. It ties directly to the debt in the story.

Lore line stays: "Unfinished. You finished it."

#### Decisions

- Decided: bittersweet ending, all 8 bosses stay in.
- Decided Dec 18: stolen hour stays, as story only.
- Decided Dec 18: the death loop has no extra cost.
- Decided Dec 18: the master wired himself into the clock; the final boss is the pin-barrel copy (replaces "stuck inside the hour").
- Is the apprentice named? Your GDD keeps them unnamed, so I dropped my "Chiave" unless you want it.
- Which extra floors, if any (4 Antiquity is my pick)?
- Next: attack patterns for the Elephant Clock and the Musical Boat, if you want them.

## Milestones
- **Jan:** player movement, shooting, dodge, watch HP bar, one room.
- **Feb:** room chain + door locking, 2 enemy types, first watch ability.
- **Mar:** stage 1 bosses.
- **Apr:** stage 2 + bosses, more watches.
- **May:** art pass, audio, menus, balance.
- **June:** polish, bug fixing, hand-in.
