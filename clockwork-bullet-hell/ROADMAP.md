# Clockwork Bullet Hell: roadmap to hand-in (June 2027)

Tick a box (`- [ ]` → `- [x]`) when a task is done. Claude reads this file to know what is left and ticks tasks off when it finishes them.
Scope targets come from `docs/GDD.md`. Cut order if behind: stage 3, then gun variety, then extra watches. Bosses are never cut.

## Done so far (Dec 2026)
- [x] Player: move, aim, shoot, dash with i-frames, ammo and reload
- [x] Wristwatch HP bar (12 ticks), art follows the equipped watch
- [x] 3 watches: Pocket Bellows, Tempo Regulator, Gearheart
- [x] 7 enemy types: Cog Turret, Spring Hopper, Steam Mortar, Cuckoo, Spring Mine, Ballista, Wind-up Soldier
- [x] Smarter enemy AI (flanking, strafing, spacing, line of sight, dodging, leading shots)
- [x] Room flow: start room, random rooms out of 9, locked doors, boss room (now: 13 fight rooms, random floors, see below)
- [x] Random enemy spawns with per-room rules and waves
- [x] 2 bosses: The Mainspring, The Da Vinci Tank
- [x] Pickups: Tick Refill, Power Spring, Brass Shield, room-clear refill and drop
- [x] Game loop: score, pause, game over, win, restart
- [x] Main menu, settings screen (audio, video, accessibility, key rebinding)
- [x] Screenshake, hit flashes, placeholder sounds and music
- [x] Watch unlocks: save file, 2 challenges, sealed case, watch-select and Collectibles screens
- [x] Win and death screens with run stats, stage-clear and boss name messages

## December 2026: bigger rooms and run flow
- [x] Room size and door side set on `Walls` (doors can be on any side)
- [x] Trial rooms resized: start room, room 06, room 07
- [x] Follow camera works in every room
- [x] Approve the feel of the bigger rooms and camera
- [x] Resize rooms 01-05, 08, 09 and move their doors off the top wall
- [x] Resize both boss rooms
- [x] Enemy pathfinding: enemies walk around walls and cover (navigation baked per room)
- [x] Playtest enemy pathfinding in the pillar rooms (07, 09) and tune `FEEL_AHEAD`/agent radius if they still scrape corners
- [x] Branching floor: 4 placed floor plans, rooms with 1 to 4 door spots, walking back through cleared rooms
- [x] Minimap uncovered as you explore, icons for start, shop, treasure, rest and boss, big map on Tab
- [x] Random floor generator (`FloorGenerator` + `data/floors/floor_recipe.tres`, 75% of runs) plus 3 more hand-made plans (06 ring, 07 long gallery, 08 two wings); minimap scrolls when a floor is bigger than its grid
- [x] Playtest random floors and plans (length, where the boss sits) and tune `floor_recipe.tres` (fights, junctions, straightness, loops, generated vs hand-made chance)
- [ ] Fight rooms with all 4 doors (only 01, 06, 09) and three-door rooms are what random floors run short of first: add a few before raising `max_junctions`
- [ ] Maybe: shop/special dead ends could also hang off the start room (half of the random tries get stuck placing them; retries are cheap)
- [ ] Minimap art (cells, links, icons in `assets/ui/minimap/`)
- [ ] Decide if the boss door should stay locked until every fight room is cleared
- [x] Boss kill opens the boss room and a lift (`stage_lift.tscn`) instead of ending the run; skipped rooms can still be explored, riding the lift wins (later: next stage)
- [x] Playtest the boss exit: lift spot in both boss rooms, should dying after the boss still count as a death (banks half the cogs)?
- [x] Art: stage lift (Dec 17)
- [ ] Art: minimap exit icon (`icon_exit.png`)
- [x] Playtest the 4 newer enemies (Cuckoo, Spring Mine, Ballista, Wind-up Soldier) and tune their `.tres`
- [x] Room Tools: Rooms dock to create, place and check rooms (doors, cover, spawn areas, nav) plus a floor plan check, headless commands and the room-maker skill
- [x] Try the Rooms dock in the editor and playtest room 10 (gear yard)
- [x] Rooms dock: build walls (any size), pillars and cover walls in the open room from a live map
- [x] Try the dock's "Build in open room" part in the editor (wall pieces are painted from the tile sheet now)
- [ ] Use the dock to add rooms for door combinations with few rooms (e.g. one or two doors) so floors repeat less
- [x] Enemy Tools: Enemies dock (presets from existing movement and attack behaviours, live preview), enemy checker, headless create/check, enemy-maker skill, auto-registration in room spawns and the test arena
- [x] Claude skills: pixel-art (palette rule, style, sheets, art checker), floor-maker, room-maker and enemy-maker extended (hazards, design rules, animation)
- [x] Enemies dock: picking an attack doesn't reset Count/Wind-up/Cooldown (a popout or sniper made in the dock gets a 5-bullet fan and soldier timings), and switching back from popout/mine leaves Movement on stationary; Rooms dock still labels the pillar 24x24
- [x] Try the Enemies dock in the editor and playtest the Tin Beetle (rooms 03, 06, 09, 10 and the test arena); tune `data/enemies/tin_beetle.tres`
- [x] Draw `assets/sprites/enemies/tin_beetle.png` (small, 20-24 px); the hopper, mine and soldier placeholders are 16 px, below the small range (the enemy checker warns)
- [ ] Tools like the Rooms dock for watches, then bosses (one at a time)
- [x] Dev test arena: pick enemies, bosses, counts and watch from the menu and fight them (god mode, refill, restart), hidden in release builds
- [x] Try the test arena; add a waves count or a room picker to it if needed

## January 2027: more run content
- [x] Watch unlocking v2: tiered recipes (challenges, codex folios, boss parts, banked cogs), workshop hub with bench, watch rack and codex lectern
- [x] One watch per run (picked at the workshop rack) with a winding spring: free when wound, overwind costs ticks
- [x] 4th watch: Mainspring Heart (tier 3, ring of bullets) and the CLEAN_ROOMS challenge
- [x] Playtest winding (`wind_needed`, tick costs), cog banking, recipe cog costs and folio chance
- [x] Gearheart text matches the code: 12 piercing double-damage shots (Yasin kept 12)
- [ ] Art: workshop props and room, wind gauge, Mainspring Heart icon and burst, Coiled Mainspring icon
- [x] Boss part for the Da Vinci Tank: Turret Ring, dropped on the kill
- [x] Orrery watch (tier 3, orbiting shields), crafted with the Turret Ring: bench, rack, codex, folio, German and a new face, Dec 20
- [ ] More watches from the design (Stopwatch, Pendulum, Orrery), one at a time
- [x] Fix the missing `scenes/rooms/hallway.tscn` referenced by `stage.tscn`
- [x] Mainspring Heart bullets home in slightly
- [x] Playtest Mainspring Heart homing (`homing` 75 deg/s in `data/watches/mainspring_heart.tres`) and the ballista's new `keep_distance` 260
- [ ] 5th watch (e.g. Stopwatch: freeze enemy bullets)
- [ ] Use the ABILITY_USES challenge for a watch unlock
- [x] 1-2 more challenges (CLEAN_ROOMS)
- [x] Non-combat rooms: item (treasure) room and rest room
- Special rooms (plan: `docs/superpowers/plans/2026-12-20-special-rooms.md`):
  - [x] Step 1: stopped clock that tunes a fitting after all fights, 5-6 fights, a treasure and a surprise room on every floor (Dec 20)
  - [x] Yasin plays step 1: fitting effects, is the clock worth a full clear, are bosses too easy now (Dec 20: works)
  - [x] Step 2: bell room and time lender (Dec 20, placeholder art and bell sound, tested by script)
  - [x] Yasin plays step 2: are the three waves hard enough for their prizes, are 3 ticks a fair price (Dec 20: works)
  - [x] Step 3: secret rooms behind a ticking wall (Dec 20, placeholder art and sound, tested by script)
  - [x] The time lender has his own six fittings, tick refills drop a third as often, codex page with the whole story after the ending (Dec 20, tested by script)
  - [ ] Yasin plays it: is the lender's deal worth 3 ticks, is the game hard enough with fewer refills
  - [ ] Yasin plays step 3: is the crack easy enough to notice, do the three rooms hint enough
- [x] Brass cog currency dropped by enemies, shop room before the boss
- [x] Playtest cog income vs shop prices and tune them
- [ ] More shop stock: random items per run, watches or permanent upgrades for sale
- [x] Boss reward choice after a boss kill (pick 1 of 2 fittings; the boss part still drops): placed `Props/BossReward` in both boss rooms
- [x] Playtest the boss reward: spot under the lift, the treasure pool plus the boss-only Cannon Differential
- [x] Approve the watch fittings and boss roster design in `docs/GDD.md`
- [x] Stage 1 boss: The Toolmaker (Dec 20, tested by script): a workbench with two arms; hammer rings, gears that stick in the wall and fly back, builds helpers you can break before they are done
- [ ] Yasin plays the Toolmaker (difficulty, helpers, art, song); its sounds and the Mirror Sentry's beam are picked (Dec 20)
- [x] Watches for the Master Calipers, Loose Tooth, Knight's Gauntlet and Lifting Bucket, built Dec 20 (Drafting Watch, Runaway Gear, Gauntlet Watch, Floodgate; design `docs/superpowers/specs/2026-12-20-boss-part-watches-design.md`), each tested by script; the clone duel uses all five boss-part watches too. Yasin still plays them and picks their sounds (stand-ins: sword_thrust, bench_hammer, watch_wind, bench_build, bench_wall, wall_break, wheel_wave)
- [x] Stage 1 boss: The Loose Gears (Dec 20, tested by script): three giant gears bounce round the room on one health bar and fire when two touch
- [ ] Yasin plays the Loose Gears and the harder Tank on floor 2
- [x] Then move The Da Vinci Tank to stage 2 and make it harder (Yasin: Da Vinci bosses only on floor 2)
- [ ] All new bosses: keep the warnings short (Yasin)
- [x] Watch fittings: `FittingData`, Balance/Barrel/Gear Train slots (Brass 2, Silver and Gold 3), swap on pickup, slots on the HUD
- [x] More fittings on better watches: Brass 2, Silver 3, Gold 4 (2nd Gear Train), counts in `data/fittings/slot_table.tres`; a fitting is held once at most
- [ ] Playtest Gold's 4 fittings; if runs fill up too easily, find fewer fittings per run and make them more unique
- [x] HUD without words: watch icon + spring, up to 3 fitting icons (+N), buff icons, ammo and cog numbers; the pause screen (`ui/hud/pause_screen.tscn`) holds the menu, run stats, watch, the full fitting list (Gold's 2nd Gear Train too) and the controls
- [x] Playtest the new HUD and pause screen; draw a small icon for ammo if the bare number reads badly
- [x] First 4 fittings (Grasshopper Lever, Strike Hammer, Fusee, Crown Wheel) in treasure rooms and the shop
- [x] Playtest fittings: strength x1.4, echo timing, Fusee wind, fitting price (12 cogs)
- [x] Fittings 5-6: Windlass Ratchet (Barrel, 30% wind kept) and Cannon Differential (Gear Train, every 4th shot splits into 3), in the treasure/shop/test arena pools for now
- [x] Cannon Differential is boss-only: out of the treasure and shop pools, in the boss reward pick
- [x] Dropped: breakable boss pieces (tried on the Tank's cannon, removed: bosses must not get weaker during a fight)
- [ ] Art: Turret Ring icon (`assets/ui/parts/turret_ring.png`, now a copy of the Crown Wheel)
- [x] Boss hit flash barely shows (white only ~1 frame per hit in `boss.gd`)
- [x] Decide: a Spring Mine that blows itself up counts as a kill (score, cogs, drop roll) even if never shot (yes)
- [x] Spring Mine as a tool: its blast also hurts enemies, and shooting it sets it off at once (chain reactions)
- [x] Spring Mine takes 5 hits and only goes off when shot dead (or when you come close)
- [x] HUD shows the tick cost while the watch is not fully wound, and a glowing bar once it is

## December 2026: quality of life
- [x] Press E (`interact`) to take pickups, fit fittings, open sealed cases and chests, buy at shop pedestals and rest at the bench: one `Interactor` on the Player with an "[E] ..." prompt over the nearest thing (the workshop stations and the lift use it too); cogs are still taken by touch
- [x] Cogs left on the floor fly to you when a room is cleared
- [x] Room-clear chime (`sfx/room_clear`) and doors squash and glow when they open
- [x] Death and win screen: the Retry button names the restart key (R works the moment the run ends)
- [x] Pause menu lists the worn watch's fittings and what they do
- [x] Fitting pickups show their effect under them while you stand on them
- [x] Playtest the E pickups: reach (pickups 12 px radius), prompt spots
- [x] Cogs get no timer: they only vanish when you leave the room; other pickups keep their 12 s timer (Yasin, Dec 17)
- [x] Replace the placeholder `room_clear.wav` chime (Dec 20)
- [ ] Interact prompt art (a key icon instead of "[E]" text) in the UI art pass
- [x] The HUD controls hint is getting long (moved to the pause screen, Dec 17)

## December 2026: art scale
- [x] Scale test room with Yasin's art at 640x360 and 960x540 (`scenes/dev/scale_test.tscn`) and a 32-colour palette from his PNGs (`assets/palette/`)
- [x] Pick the resolution (640x360 stays), then write the size table in `assets/README.md`
- [x] Tile sheet spec, 128x80 template and guides (`assets/sprites/tiles/`); palette grows to 38 colours with key older-art colours and free slots
- [ ] Yasin draws `assets/sprites/tiles/tiles_sheet.png` from the template (a placeholder in that layout is in place; just replace the file)
- [x] Put the new temporary player (32x32 canvas) into the game; hitbox kept at 6 px, reload bar moved above the head, brass pistol at 0.75 scale held at the side
- [ ] Put the new floor and wall tiles into the game
- [ ] Redraw the brass pistol (now 32 px, as long as the player is tall) and the blue bullets at their final size
- [x] Tile sheets with floor and wall variants: rooms, inner walls, pillars and cover walls painted on `TileMapLayer`s from the sheet's named slots; the top wall is 3 tiles high and solid, every room grew 32 px at the top
- [x] Look at the tiled rooms in the editor and in game; room 11 has a pillar nested inside Pillar7 that sits outside the room, and its pillar columns now overlap (pillars went 24 -> 32 px)
- [ ] Maybe: a doorway frame or arch art for the 3-tile-high top door gap (door art is still the old 32x16)
- [x] Room 11 also has a LowWallH nested inside another LowWallH instance; un-nest it with the Pillar7 fix

## February 2027: guns
- [ ] Gun pickups during a run (GDD: 3-4 guns)
- [ ] 2nd gun
- [ ] 3rd gun
- [ ] (stretch) 4th gun
- [ ] Weapon sprites for every gun (art)

## February-March 2027: moving clockwork rooms (design in `docs/GDD.md`)
- [x] Moving rooms design: keep the clock rooms as they are now with random layouts; no gear ring (Yasin, Dec 17)
- [x] `TowerClock` autoload: shared hazard timer (fixed steps), pauses with the game
- [x] First 2 hazards as placed scenes under a room's `Hazards` node: Steam Vent, Pendulum (1-step telegraph, hurt player and enemies)
- [x] Playtest the clock rooms (06 Pendulum Hall, 12 Pendulum Corridor, 13 Steam Lane, Guarded Vault treasure room): timer speed, telegraph readability, damage to enemies
- [x] (Yasin: fine as it is) Pendulum readability in open spaces: the blade swings all the time but only hurts near the bottom (in corridors it now hurts whenever it is inside the corridor, `active_beats` 0.6)
- [ ] Hazard sound cues (warn tick, steam hiss, blade swish) through `AudioManager`
- [ ] Hazards in the test arena (a placed vent and pendulum, or a dev pick)
- [ ] Clock Hand and Gear Conveyor
- [ ] Escapement Gate with its own nav region that turns on while open
- [x] `EnemyBrain` steps out of hazard danger in the next beat
- [x] Room checker: hazards on doors, PlayerSpawn or spawn areas
- [x] Pendulums in a room swing only in step or mirrored (`opposite`), checker warns otherwise; dev test `hazard_sync_test.gd`
- [ ] Rooms dock: hazards in "Build in open room" and the layout preview; checker rule "safe path at every moment of the cycle" and "the hazard really blocks the route" (a pendulum hung along a corridor or a vent narrower than its gap can be walked past)
- [x] 2-3 clock rooms in stage 1 with narrow spaces, fewer enemies in them (06 with a divider wall, 12 corridor, 13 lane)
- [x] Treasure room variant with the chest behind hazards (`treasure_gauntlet.tscn`, "Guarded Vault")
- [ ] Room checker: check that props (chest, fitting offer) are reachable, not only doors and spawn areas
- [ ] Clock-room challenge used in a watch recipe
- [x] Hazard art spec in `assets/README.md` and hazard sprites (pendulum pivot/rod/blade, steam vent grate and puff, Dec 17)

## March 2027: stage 2
- [x] Stage 2 with its own room pool (`stage_2.tscn`: 9 siege fight rooms, start/shop/treasure/rest reskins, 2 boss rooms waiting for their bosses, Dec 17)
- [x] Stage transition after the stage 1 boss (stage 1 → stage 2): run state (HP +4, shield, spring, fittings, cogs, score) carried by `GameState.next_stage()` (Dec 17)
- [x] Stage 2 boss: The Ornithopter (flies, shadow landing, bomb lines, gusts) (Dec 17)
- [x] Stage 2 boss: The Giant Crossbow (bolts down lanes, fans from both arms) (Dec 17)
- [x] Vitruvian Gyro watch from the Ornithopter Wing (Gold, mini ornithopter companion, Dec 17)
- [x] Ornithopter faces you or its flight direction, and mixes following with circling you in the air (Dec 18)
- [x] Ornithopter wind redone as an animated sheet (Dec 18)
- [x] Giant Crossbow: no aim lines any more, the bow draws its string, glows and creaks before the giant bolts (Dec 18)
- [x] Playtest the stage 2 bosses: Ornithopter follow/circle pressure (`fly_switch_time`, `circle_radius`), air time vs ground time (it can't be hit in the air), gust strength, Crossbow bolt damage (2) and wind-up timing (`bolt_telegraph`), HP (200 / 240)
- [x] Playtest the Vitruvian Gyro (recipe: 8 ability uses in one run + 90 cogs) and the crossbow gun (5 bolts, 3 damage, pierce)
- [x] Stage 2 tiles: muted terracotta floor, plaster and timber walls (`tiles_sheet_siege.png`, `RoomWalls.tileset`, Dec 17)
- [x] Stage 2 enemies: Aerial Screw, Organ Gun, Pavise Automaton (simple), Scythed Chariot (Dec 17, placeholder art, not playtested)
- [x] Stage 2 enemy mix and spawn rules: the 4 are `natives` in `stage_2_enemies.tres` (guests at 25%) and in all 9 siege rooms' spawn rules
- [x] Playtest and tune the 4 stage 2 enemies (bullet counts per room, Organ Gun speed, Pavise shield turn speed)
- [x] Sound `sfx/shield_block` for the Pavise shield (Dec 20)
- [ ] Yasin's art for the 4 stage 2 enemies (Aerial Screw, Organ Gun + barrels, Pavise Automaton + shield, Scythed Chariot + arrow)
- [x] Crossbow gun, unlocked by the Bowstring (Giant Crossbow's part), picked at the workshop gun rack (Dec 17)
- [x] Boss-only fittings Feather Vane (Ornithopter) and Tiller Latch (Crossbow) in their boss rewards (Dec 17)
- [x] Stage 2 fittings: Remontoire, Fletched Rounds (treasure/shop pool) (reworked into the 12 new fittings, Dec 21)
- [x] Hidden fitting grades D-S: floor odds, fair picks, shop price, 20% boss fitting (spec 2026-12-21-fitting-grades-design.md)
- [ ] Yasin plays the grades: floor odds, prices, 20% boss fitting, the builder's grades for the boss fittings
- [x] 12 new fittings, 4 per slot, 3 siege ones from floor 2 on (Remontoire, Fletched Rounds reworked) (Dec 21, tested by script)
- [ ] Yasin plays the 12 new fittings: tuned effects, grades, numbers (chain pairs, hop range, Brass Hoard cap at 50 cogs)
- [ ] Petard blast sound: borrows boss_slam for now; listening page for Yasin to pick
- [x] Economy: cogs come in far too fast (Yasin, Dec 21): shop prices ~2x, S fittings 80-110, watches Silver 250 / Gold 550-650 (Dec 21)
- [x] S fittings: Shrapnel Wheel (shards re-split), Strike Hammer (echoes chain), Fusee (3 uses); can't be tuned; Ticking Lure to A (Dec 21)
- [ ] Yasin plays the new prices and the 3 S fittings (where the Fusee stored number sits on the HUD)
- [x] Fitting pairs: 7 synergies with a bonus of their own, no S (spec 2026-12-22-fitting-pairs-design.md) (Dec 22, tested by script)
- [ ] Yasin plays the 7 pairs: numbers, how often a pair comes together, the texts on the floor and on the pause screen
- [ ] Decide: hazards for stage 2 (Clock Hand, Gear Conveyor, Escapement Gate or none)
- [x] Replace the boss lift: jammed escapement-wheel gear stair in every boss room, unjams when you walk up after the kill (Yasin picked A, Dec 17)
- [x] Playtest stage 2: transition, +4 ticks, siege rooms and tiles (is the terracotta grid too busy?), gear stair spot
- [ ] Rooms dock: water in "Build in open room", and pick the stage when creating a room (the headless `--stage 2` and `--stage 3` work; the dock only places in stage 1)
- [ ] Stage 2 door art (timber door) and boss rewards from the stage 2 fittings once they exist
- [ ] Stage 2 rooms: give them more siege identity once its enemies exist (hazards, props like crates, ropes, canvas)
- [x] Fittings that change how you play: new effects for Grasshopper Lever, Fusee and Windlass Ratchet, a tuned version of all 10 (Dec 20)
- [ ] 5th-6th watch (no watch cap)
- [x] Tutorial as a flashback (`scenes/story/flashback.tscn`): the master trains you (move, shoot, dodge, reload, wind, use the watch, E), then the clock strikes and he is gone; first launch, skippable, Tutorial button in the menu (Dec 18)
- [x] Playtest the flashback: lesson amounts, test shot speed, text readability
- [x] Tutorial redone: rolling through shots counts, the watch is your health and early use costs ticks, a real fight at the end; reload and E lessons dropped (Dec 20, tested by script)
- [ ] Yasin plays the new tutorial: is the fight fair for a beginner, are the texts clear
- [x] Hints the first time something comes up in a run (full watch, map, cogs, fitting, shop, stopped clock, bell, lender); remembered in the save file (Dec 20, tested by script)
- [ ] Yasin reads the hints: too many, too long on screen?
- [x] Master inventor NPC sprite for the flashback (placeholder by Claude, Dec 18)
- [x] Story text written in the GDD (Dec 18): opening card, floor title cards, watch lore, item lines, ending
- [x] Story intro in game: 3 still pictures, then the master's note at the Bench; first launch, skippable, "Replay intro" in Collectibles (Dec 18)
- [x] Floor title cards on entering each floor (`ui/story/floor_title_card.tscn`, placed in both stages, Dec 18)
- [x] Story text in game: watch, enemy, boss, fitting and part lore in the codex (Dec 18)
- [x] Collectibles is a codex: 6 tabs, unfound things are ???, filled in during runs and saved (Dec 18)
- [ ] Enemy Tools: also place the new enemy's codex slot in `collectibles_panel.tscn`
- [ ] Short "new codex page" toast when something is found for the first time
- [x] Intro pictures, note, Bench and master figure redrawn at 640x360 with motion (`assets/ui/story/`, Dec 18)
- [ ] Clock strike sound on the intro's clock page
- [x] Collectibles: the 5th watch card overlaps the stats line and the Back button (Dec 18, tabs that scroll)
- [x] Give every watch its own HUD face (Dec 18: `<part>_v2.png` per watch folder)
- [ ] Give every watch its own winding sound
- [x] Recommended Dec 18 (change in the GDD if you disagree): stage 1 = The Master's Workshop, stage 3 = The Castle Clock (al-Jazari), master only in the flashback, ending = wind his unfinished watch
- [x] Decided Dec 18: the Mechanical Knight is stage 2's third boss
- [ ] Yasin plays the Mechanical Knight (difficulty, cart, furious 4th phase, art, song); its sounds are picked (Dec 20)
- [x] Stage 2 boss, Dec 20, tested by script: The Mechanical Knight (turning shield, sword sweeps as bullet patterns and the sword itself hurts too, like the final boss's clock hands (Yasin, Dec 20), phase 2 on the self-propelled cart) + Knight's Gauntlet part
- [x] Story bible v1 saved in the GDD (Dec 18): stolen 13th hour, the machines' order, master lost inside the hour, 13 loose pages, final boss phases; recommendations last
- [x] Decided Dec 18: stolen hour stays as story only (no mechanics)
- [x] Decided Dec 18: the death loop has no extra cost
- [x] Decided Dec 18: the master wired himself into the clock; the final boss is his pin-barrel copy, the real master speaks after (GDD Story bible)
- [ ] Decide: is the apprentice named?
- [ ] Decide: extra floors 4-6, if any (bible picks 4, Antiquity)
- [x] New enemies for floors 2 and 3 (Dec 20, tested by script): Mirror Sentry, Drum Major, Candle Clock, Peacock Fountain; no floor 1 enemies there any more
- [ ] Yasin playtests the four (Test Arena, then a run): beam speed and damage, drum, candle, peacock gaps
- [ ] Yasin's art for the four: Mirror Sentry (+ warning line, beam), Drum Major (+ sticks, floor ring), Candle Clock (4 heights), Peacock Fountain (3 tail rows); Claude's 2nd pass matches the other placeholders
- [ ] Yasin picks a sound for the Mirror Sentry's beam by ear (silent for now)
- [ ] Compare the bible's enemy/boss lore lines with the codex texts in game, keep the better ones
- [x] 13 loose pages: in chests and sealed cases, saved, read in the codex Story tab (Dec 18); 1-8 can be found now, 9-13 wait for stage 3 and the top
- [x] Playtest the loose pages: how often they turn up (chest `page_chance` 0.6, cases `chance` 0.4)
- [ ] Bench over time: lamp brighter per boss, rack fills, pinned pages, coat + watch after the ending

## After stage 2: stage 3, the Castle Clock
Comes before the final boss (Yasin, Dec 18: there is enough time).
- [x] Decided Dec 19: stage 3 bosses are the Elephant Clock and the Musical Boat (patterns in `docs/superpowers/specs/2026-12-19-castle-clock-design.md`)
- [x] Stage 3 tiles, water, rooms, shop/treasure/rest, title card and recipe (`stage_3.tscn`, `next_stage` of stage 2)
- [x] (Yasin, Dec 19: works fine) Playtest stage 3 step 1: water (readable? crossings wide enough?), the 9 rooms, floor pattern
- [x] Stage 3 enemies: Water Bearer, Hour Figure, Lantern Keeper, Clock Scribe (Castle Scribe in the GDD), and their spawn rules (Dec 19, placeholder art)
- [x] Playtest the 4 stage 3 enemies (Dec 19: bullets and new Hour Figure good; look redone a 3rd time after it)
- [ ] Yasin's art for the 4 stage 3 enemies (Water Bearer + jar, Hour Figure + hammer, Lantern Keeper + lamp, Clock Scribe + pen)
- [ ] Yasin plays the Water Wheel (current, waves, art, song); its sounds are picked (Dec 20)
- [x] Water Wheel fix, approved Dec 20 after Yasin's play (spec: "Fix after Yasin's first play"): stronger slanted currents, a splash you can't dodge that soaks you when you stay on dry floor (built and tested by script Dec 20)
- [ ] Yasin plays the fixed Water Wheel and picks a sound for the dry-floor splash (it uses the bucket pour for now)
- [x] Stage 3 boss, Dec 20, tested by script: The Water Wheel (picked Dec 20): buckets throw streams of drops, currents push you and turn round after a warning, later they carry the bullets too
- [x] The Elephant Clock, Falcon Ball (part) and Thirteenth Bell (boss-only fitting) (Dec 19, placeholder art and chime sound)
- [x] Playtest the Elephant Clock: too easy (Dec 19), so it got its own mechanic: thrown balls that roll on and ring with every chime until you break them, from phase 2, plus more HP (300) and shorter pauses
- [x] (Yasin, Dec 19: works fine) Playtest the harder Elephant Clock: balls readable? 8 damage per ball right? Thirteenth chime with 4 balls fair?
- [x] The Falcon Ball crafts a Gold watch: Castle Chime, turns nearby enemy bullets into yours (Dec 19)
- [x] (Yasin, Dec 19: works fine) Playtest the Castle Chime (test arena): reach, 40 bullets per use, recipe (4 rooms in a row without a hit + 100 cogs)
- [x] The Musical Boat, Peg Drum (part) and Grace Note (boss-only fitting) (Dec 19, placeholder art and instrument sounds)
- [x] (Yasin, Dec 19: works fine) Playtest the Musical Boat (its own room, the test arena has no pool): rests long enough to walk through? Encore fair? Hard enough?
- [x] The Peg Drum unlocks a gun: Encore, its notes hang in the air and fly at the cursor when you reload (Dec 19)
- [x] (Yasin, Dec 19: works fine) Playtest the Encore (test arena, Gun: Encore): hang distance, 2 damage a note, 1.4 s reload
- [x] Encore: last shot warning (Yasin's wish, Dec 19): a note with a "!" over the player's head, the hanging notes blink, a soft jingle
- [x] Loose pages 9-12: set `data/codex/pages/pages_floor_3.tres` on the stage 3 chest and 2 sealed cases

## After stage 3: final boss and ending
- [x] Final boss idea (Yasin, Dec 19): fought on a giant dial; the pin barrel records you and plays you back as a clone with your gun and watch; the last phase is a duel against the clone (on top: afterimage and a borrowed second watch, no rewind, no hour strikes)
- [x] Rough clone duel in the test arena ("CLONE DUEL (test)", first row of the enemy list)
- [x] Yasin played the rough duel: good (after slowing it down), then it got a style per gun
- [x] Final boss: the Master Mechanism, 3 phases on the giant dial, top floor after stage 3, art and sounds
- [x] Yasin's first playtest of the final boss, and what came out of it: a rail closes the dial from phase 2, an entrance before the duel, music for the boss and the duel
- [ ] Yasin plays those changes (rail, entrance, music, difficulty of the duel on the closed dial)
- [x] Short entrance for every boss: bars, zoom, its own move, name and line; every run, skippable (Dec 20, tested by script)
- [ ] Yasin watches all seven entrances: length, effects, does each move fit its boss
- [x] The real master has a plainer voice than the boss (small ivory text over his head)
- [x] Loose page 13 at the top, before the fight (`pages_top.tres`)
- [x] Ending, step 1: the kill, taking the gear, light and low-health music, first room at the top, the room behind the dial (design: `docs/ENDING.md`)
- [ ] Yasin playtests ending step 1 (test arena: FINAL BOSS: DUEL, ENDING)
- [x] Ending, step 2: the five pictures in the game (winding with E, moving parts), music box melody, skip once seen, replay from Collectibles
- [x] Yasin looked at the whole ending: all good, only the credits had to go (Dec 19)
- [x] Ending pictures: all five drawn and approved by Yasin (Dec 19)
- [x] Master's Watch: you lend it to a brass copy of you that fights beside you for 8 s; unlocked by the ending (Yasin's idea, Dec 19)
- [x] Yasin played the Master's Watch: likes it (Dec 19)
- [x] Master's Watch: final art and its own sounds

## December 2026: graphics upgrade
- [x] Style test: player walk/idle animation from Yasin's sprite, redrawn Wind-up Soldier (velvet coat, animated), drop shadows, `Anim` support in `Enemy` and the enemy checker
- [x] Yasin liked the style test; all 8 enemies redrawn (Tin Beetle has its own art now), hopper and beetle animated, shadows on every enemy
- [x] Floor and wall tiles redrawn in the same style (dark oak floor, stone walls, brass pipe and cap inlay; old sheet kept as `tiles_sheet_old.png`)
- [x] Doors, chest, rest bench, shop pedestal, shopkeeper, stage lift, sealed case, hazards and a new start gun (brass wheel-lock, Yasin's pistol kept) redrawn Dec 17
- [x] Bosses redrawn (Mainspring, Da Vinci Tank hull, cannons, ram warning) with shadows; steam seen from above
- [x] Clean-rotation shader on every rotating sprite (fewer jaggies while spinning)
- [x] UI theme for every menu (copper pipe panels, brass buttons, tabs, sliders, check boxes, pixel font), menu background, boss bar, minimap cells, fitting slot frames
- [x] Own bitmap font (readable when small, wider spacing) and redrawn fitting icons
- [x] Redrawn minimap icons, watch icons and a title logo
- [x] Workshop redraw: bench, watch rack, lectern, plus rug, wall clock, shelves
- [x] Bullets 2nd pass (smaller enemy orb, hitbox 3.0), longer dash i-frames (0.18 -> 0.32 s, `dash_iframes_extra`), drops never land in walls or cover (`Room.free_drop_point`)
- [ ] UI: wristwatch HUD left as is for now (Yasin: not too much on the watch yet); minimap icons, fitting icons, watch icons, title logo art
- [ ] Rare floor tiles (F5-F8) are off (`RARE_CHANCE` 0, Yasin: the gear and grate read like pickups); redesign them as flat, floor-coloured marks before turning them back on
- [x] Pickups, bullets (new files, Yasin's kept), effects and watch bursts redrawn (Dec 17)
- [ ] Fitting icons, shield ring around the player, reload bar
- [ ] Juice: muzzle flash, hit sparks, screen-space warm lighting
- [ ] Juice: hit-flash shader, particles (sparks, steam, cog debris), muzzle flash, warm lighting (CanvasModulate + PointLight2D)
- [ ] Effects, bullets, pickups, props and bosses redrawn in the same style; then tiles
- [x] Player redrawn with a light sage coat, smoother idle and walk (`player_sheet_v2.png`, Dec 18)
- [x] Player is in his mid-twenties: calm face, adult proportions, no moustache (Dec 18)
- [x] Dash is a low lunge with afterimages and dust; the roll animation is gone (Dec 18)
- [ ] Regenerate `assets/palette/palette_swatch.png` with the 7 teal and water colours added Dec 19

## April 2027: art pass
Yasin draws all art; see `assets/README.md` for sizes and names.
- [ ] Player sprite and animations
- [ ] Enemy sprites (all 7, clockwork/Renaissance theme)
- [ ] Boss sprites (all bosses)
- [ ] Fitting icons (6) and slot frames on the wristwatch HUD
- [x] Bullets: player (normal + charged), enemy, ballista bolt; brass pistol (start gun) sprite
- [ ] Effects (death puff, pickup flash, mine blast, watch bursts)
- [x] Playtest the bullet size (player bullets shown at half scale, about 7-8 px)
- [ ] Redraw the brass pistol at about 24x16 (the 32x21 art is shown at 0.75 scale for now), then set its Sprite2D scale to 1 and the Muzzle to the new right edge
- [ ] Room tiles: floors, walls, doors, pillars, cover walls
- [ ] Pickups, watch icons, wristwatch HUD art
- [ ] Menu and UI art, title screen

## May 2027: audio, balance, menus
- [x] Sound effects remixed from real recordings and instruments; the Musical Boat's players play notes that fit its music (Dec 20, tested by script)
- [x] Yasin picked the sound effects by ear on a listening page (Dec 20)
- [ ] Yasin plays with the picked sounds: which ones clash or feel off
- [x] Music: menu, three floors, six bosses, each floor and boss with a second layer for fights or the last phase (Dec 20, tested by script)
- [ ] Yasin listens to the ten songs: which ones fit, what is too loud or gets annoying
- [ ] Maybe: the final boss, duel and ending again with the same real instruments (they are still synthesised)
- [ ] Stop the `Music` player on quit (Godot reports the theme still in use at exit; harmless)
- [ ] Balance pass: enemy HP, damage, spawn counts, watch costs
- [ ] Difficulty curve over the run
- [x] Controller support (gamepad): sticks, menus, own column in the Controls tab, button names per brand (Dec 19)
- [x] Brass button symbols for PlayStation controllers in every prompt, after Yasin's sketch; dark plate behind the [E] prompt (Dec 20)
- [ ] Yasin plays a run with a real controller (aiming, button layout, menus)
- [x] New main menu background: the tower at night, at sunrise after the ending (Dec 19)
- [x] Custom cursor: crosshair in fights, clock hand in menus (Dec 19)
- [x] Languages: English and German (`translations/de.po`), umlauts in the pixel font, setting in the options (Dec 20)
- [ ] Yasin reads the German texts in the game
- [x] Tutorial or controls screen for first-time players (the flashback)
- [ ] Credits screen (also name the makers of the SoundFont, see `assets/README.md`)

## June 2027: polish and hand-in
- [ ] Full playtests, fix bugs (notes in `docs/PLAYTEST.md`)
- [x] Performance check (Dec 22, by script on Yasin's PC): every boss and a crowd of 24 enemies stay under 4 ms a frame, 1000 bullets take 4 ms (16.7 ms is the limit for 60 FPS); floors load ahead in the background
- [ ] Performance check on a weak laptop
- [x] Movement runs at 120 steps a second (Dec 22; same speeds and boss fire as at 60 by script)
- [x] Arrow to the last enemy when it is off the screen (Dec 22)
- [ ] Yasin plays both: the feel at 120 steps, and the arrow
- [ ] Export a Windows build
- [ ] Final docs (`PROJECT.md`, `GDD.md` up to date)
- [ ] Hand in

## Stretch
- [ ] Extra bosses beyond the GDD
- [ ] (dropped Dec 17, Yasin: no moving rooms) Gear ring: 4 rooms around a hub that rotate one step per lever/clear, minimap rotates too (see GDD). With random floors it would be a 3x3 block the generator reserves first (hub in the middle, ring cells around it) and grows the rest from; the ring rooms need doors on the hub side plus one outward
- [ ] (maybe) Hazard timer follows the music, only if the game ever leans on rhythm
