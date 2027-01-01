# Current balance of guns and fittings in Clockwork Bullet Hell (state: commit c5beca4, Dec 25, 2026)

How to read this: sources are project files as `file:line`, relative to `clockwork-bullet-hell/`. **[F]** = fact from the files. **[M]** = measured by the coordinator today (boss, 60 s, one run each, watch Gearheart). **[C]** = my own calculation or conclusion. No game was started and nothing was read from the web. "dps" = damage per second. "Tuned" = the improved version from the stopped clock.

## 1. The guns: numbers and damage per second on paper

### Takeaway
On paper without upgrades the three guns are within 13 percent of each other over a full magazine cycle (4.03 / 4.55 / 4.21 dps). The measured gap (5.40 / 9.05 / 8.37) comes mostly from the Gearheart watch, which doubles a fixed number of shots and so pays strong slow shots far more than weak fast ones.

### Cited Findings
| | Brass Wheellock (pistol) | Crossbow | Encore |
|---|---|---|---|
| Source | `data/guns/brass_pistol.tres:9-12`, rest defaults in `scripts/guns/gun_data.gd:7-28` | `data/guns/crossbow.tres:10-21` | `data/guns/encore.tres:10-20` |
| Damage per shot | 1 (`gun_data.gd:9`) | 3 (:14) | 2 (:14) |
| Time between shots | 0.18 s (`gun_data.gd:7`) | 0.5 s (:12) | 0.25 s (:12) |
| Magazine | 12 (:11) | 5 (:18) | 6 (:17) |
| Reload | 1.0 s (`gun_data.gd:28`) | 1.3 s (:19) | 1.6 s (:18) |
| Bullet speed | 300 (`gun_data.gd:8`) | 420 (:13) | 260, released at 400 (:13, `gun_data.gd:23`) |
| Spread, each side | 4 degrees (`gun_data.gd:10`) | 1 (:15) | 14 (:15) |
| Pierces | no | yes (:16) | no |
| Special | none | aim help 1.25 (:17) | notes stop after about 70 px (:16), times 0.7 to 1.3 (`scripts/guns/gun.gd:318`) |
| Unlock | always | Bowstring, Giant Crossbow part (:21) | Peg Drum, Musical Boat part (:20) |
| Damage per magazine [C] | 12 | 15 | 12 |
| dps without reloading [C] | 5.56 | 6.00 | 8.00 |
| Full cycle [C] | 11 x 0.18 + 1.0 = 2.98 s | 4 x 0.5 + 1.3 = 3.30 s | 5 x 0.25 + 1.6 = 2.85 s |
| **dps with reloading [C]** | **4.03** | **4.55** | **4.21** |
| Share of the cycle spent reloading [C] | 34% | 39% | 56% |
| dps if every shot is doubled (Gearheart ceiling) [C] | 8.05 | 9.09 | 8.42 |

- [F] The reload starts automatically on the last shot (`gun.gd:214-215`); that is why the cycle has one interval less than the number of shots.
- [F] Hanging Encore notes wait up to 8 s (`scripts/bullets/player_note.gd:8`) and all fly at the cursor when a reload starts, also a manual one, whether they already hang or not (`gun.gd:181-182`, `192-199`; `player_note.gd:43-51`). An enemy that touches a hanging note is hit (`player_note.gd:3-5`).
- [F] Before today the Encore had 8 notes, 0.2 s and 1.4 s (commit c5beca4; `PROJECT.md:212`). [C] On paper that was 16 / 2.8 = 5.71 dps, so the change is -26% on paper. [M] Measured 10.5 to 8.37, -20%.

### Inferences
- [C] Crossbow has hidden extra value the paper number misses: it pierces, so two enemies in a line double it, and it wastes least on spread. It overkills small enemies: 2 bolts for a 5 or 6 HP enemy, 3 for 7 or 8 HP.
- [C] The Encore loses value when the target moves between shot and release, and its damage arrives in one burst about every 2.85 s.

### Gaps
- Real hit rate of a human per gun is unknown; the shooter in the test never misses aim.

## 2. Every fitting

### Takeaway
There are 30 fittings: 24 graded ones (1 D, 4 C, 11 B, 5 A, 3 S) and 6 from the time lender without a grade of their own. By slot: 9 act when the watch is used, 10 wind or store it, 11 change shots.

### Cited Findings
Grade numbers in the files: 0 D, 1 C, 2 B, 3 A, 4 S (`scripts/fittings/fitting_data.gd:15`); a missing line means C (`:22`). Slots: 0 Balance, 1 Barrel, 2 Gear Train (`:9-13`). A missing `min_stage` means floor 1 (`:24`). Prices: D 15, C 20, B 28, A 40, S 80 to 110 at random (`data/fittings/grade_table.tres:8-10`; `scripts/fittings/grade_table.gd:58-61`). Files: `data/fittings/<id>.tres`, tuned `data/fittings/tuned/<id>.tres`. "Boss-only" = not in the treasure or shop pool, so the price never applies.

**Balance (acts when the watch is used)**

| Fitting | Grade, price, from floor | Effect [F] | Tuned adds [F] | Kind |
|---|---|---|---|---|
| Coin Escapement | D, 15, floor 1 | up to 5 enemy bullets within 80 px become cogs (:17-18) | radius 120 (tuned :18) | per use, economy and defence |
| Grasshopper Lever | C, 20, 1 | leap 90 px where you walk, dash ready (:16) | pushes bullets within 48 px away (tuned :17) | per use, defence |
| Rewind Spring | B, 28, 1 | full magazine that fires 2x as fast (:17) | those shots pierce (tuned :19) | per use and magazine |
| Petard | B, 28, **2** | bomb: 6 damage, 1 s fuse, 56 px (:17-19) | clears enemy bullets (tuned :21) | per use |
| Ticking Lure | A, 40, 1 | enemies aim at a clock for 2 s (:17); bosses ignore it (`scripts/fittings/ticking_lure.gd:4`) | 3 s (tuned :18) | per use, defence |
| Thirteenth Bell | A, boss-only (Elephant Clock) and bell | 13 gun shots in a ring (:16) | they pierce and return after 0.45 s (tuned :17) | per use |
| Strike Hammer | **S**, 80-110, 1 | ability again after 1.5 s at 0.5 strength, then 50% for another, at most 4 (:15-18) | cannot be tuned | per use |
| Grace Period | lender | 1.5 s untouchable (:15) | none | per use, defence |
| Compound Interest | lender | double damage for 4 s (:15; the 2.0 is in `scripts/player/watch_slot.gd:165`) | none | per use |

**Barrel (winds the watch)**

| Fitting | Grade, price, from floor | Effect [F] | Tuned adds [F] | Kind |
|---|---|---|---|---|
| Windlass Ratchet | C, 20, 1 | reload winds 12% times the empty share (:16; `watch_slot.gd:207-209`) | using the watch fills the magazine (tuned :17) | per magazine |
| Remontoire | C, 20, 1 | 8% per second after 2 s without shooting (:17-18) | 16% per second standing still (tuned :20) | defensive |
| Brass Hoard | C, 20, 1 | +1% winding speed per cog carried, cap 50% (:17-18) | each cog picked up winds 2% (tuned :20) | economy |
| Close Gear | B, 28, 1 | kill within 64 px winds 25% (:17-18) | loads 2 bullets (tuned :20) | per kill |
| Mantlet | B, 28, **2** | enemy bullet hitting a wall within 48 px winds 5% (:17-18) | loads 1 bullet (tuned :20) | defensive |
| Grace Note | B, boss-only (Musical Boat) and bell | each bullet dashed through winds 8% (:16) | loads 1 bullet (tuned :17) | defensive |
| Paddle Wheel | B, boss-only (Water Wheel) and bell | walking in a fight winds 2.5% per second (:16) | each dash 4% (tuned :17) | passive |
| Fusee | **S**, 80-110, 1 | stores 2 more uses (:15) | cannot be tuned | per use, storage |
| Penalty Clause | lender | getting hit winds fully (:15) | none | per hit taken |
| Advance | lender | fully wound on entering a room not cleared yet (:15) | none | per room |

**Gear Train (changes shots; closed on Brass watches)**

| Fitting | Grade, price, from floor | Effect [F] | Tuned adds [F] | Kind |
|---|---|---|---|---|
| Crown Wheel | B, 28, 1 | 1 wall bounce (:16) | then curves 240 degrees/s to the nearest enemy (tuned :17) | per shot |
| Orbit Cam | B, 28, 1 | a missed shot circles you once, blocks 1 bullet (:17) | 2 laps (tuned :18) | per miss, defence |
| Cannon Differential | B, bosses and bell only | every 4th shot becomes 3 (:16-17) | they burst into 3 more of 1 damage (tuned :18; `scripts/bullets/bullet_tricks.gd:110`) | per shot |
| Feather Vane | B, boss-only (Ornithopter) and bell | curves 70 degrees/s (:16) | a miss turns once after 0.6 s (tuned :17) | per shot, aim help |
| Pommel Weight | B, boss-only (Mechanical Knight) and bell | first shot after a dash x3 (:16) | pierces (tuned :17) | per dash |
| Chain Drive | A, 40, 1 | chain between two shots, 1 damage every 0.2 s per enemy (:17-18; `scripts/bullets/chain_link.gd:9`) | stops enemy bullets (tuned :20) | per pair of shots |
| Fletched Rounds | A, 40, **2** | a killing shot flies on to an enemy within 160 px, once (:17; `scripts/bullets/shot_tricks.gd:9`) | twice (tuned :18) | per kill |
| Tiller Latch | A, boss-only (Giant Crossbow) and bell | every 6th shot x3 and pierces (:16-17) | sweeps bullets within 10 px (tuned :18) | per shot |
| Shrapnel Wheel | **S**, 80-110, 1 | each hit breaks the shot into 3 shards, 60% to break again, 3 generations, at most 60 alive (:16-20) | cannot be tuned | per hit |
| Double Entry | lender | every shot also fires one backwards (:15) | none | per shot |
| Final Demand | lender | last shot of the magazine x4 and pierces (:15) | none | per magazine |

- [F] Boss-only fittings by room: `castle_elephant_room.tscn:64`, `castle_boat_room.tscn:60`, `castle_river_room.tscn:56`, `siege_ornithopter_room.tscn:55`, `siege_crossbow_room.tscn:55`, `siege_knight_room.tscn:55` (all in `scenes/rooms/`).

### Inferences
- [C] Grade and strength do not match in several places; see section 7.

### Gaps
- None for the numbers.

## 3. How fittings are offered, slots, and how many a run gives

### Takeaway
A full three-floor run offers about 11 chances for only 2, 3 or 4 slots, plus 3 tunings, so slots are the limit, not finds. The odds favour single fittings that are alone in their grade: Coin Escapement, the only D, shows up in 41% of floor 1 treasure rooms.

### Cited Findings
- [F] Slots Balance/Barrel/Gear Train: Brass 1/1/0, Silver 1/1/1, Gold 1/1/2 (`data/fittings/slot_table.tres:7-9`). A full slot throws out its oldest fitting (`scripts/player/fitting_slots.gd:87-88`). One of each at most (`:82`).
- [F] Watch tiers: Gearheart is the only tier 2 (`data/unlocks/gearheart.tres:10`, 250 cogs `:13`). Pocket Bellows and Tempo Regulator have no tier line, so tier 1 (`scripts/unlocks/watch_unlock.gd:24`). All others are tier 3, 550 to 650 cogs, the Master's Watch without a cog price (`data/unlocks/*.tres`).
- [F] Grade odds D/C/B/A/S: floor 1 30/30/22/13/5, floor 2 20/25/25/20/10, floor 3 10/20/30/25/15 (`grade_table.tres:7`). If no fitting has the rolled grade, the nearest grade is used (`grade_table.gd:91-101`).
- [F] Treasure room: pick 1 of 2, second at most one grade from the first (`grade_table.gd:80-82`), pool of 17 (`scenes/rooms/treasure_room.tscn:65`, `treasure_gauntlet.tscn:182`).
- [F] Shop: one fitting, same 17 (`scenes/rooms/shop_room.tscn:77`; `scripts/rooms/shop_pedestal.gd:49-52`). Other goods: Tick Refill 10, Brass Shield 20, Repair Kit 28 (`shop_room.tscn:59,65,71`).
- [F] Boss reward: pick 1 of 2, B or better, 20% chance that one is the boss's own fitting (`grade_table.tres:11-12`; `scripts/rooms/fitting_offer.gd:41-43`). Pool of 18 = the 17 plus Cannon Differential (e.g. `boss_room.tscn:50`).
- [F] Bell room, after the third round: pick 1 of 3 from all 24 graded fittings, none you wear (`bell_room.tscn:100-102`; `scripts/rooms/bell_room.gd:71-72`). Lender: 2 of his 6, ungraded, not worn, costs 3 maximum ticks of 12 until the floor boss dies (`time_lender.tscn:47-50`; `scripts/rooms/time_lender.gd:9`; `PROJECT.md:137`).
- [F] One treasure room, one shop and one surprise room per floor, 5 to 6 fights (`data/floors/floor_recipe.tres:8-12`, same in `_2` and `_3`). Surprise kinds (rest, bell, lender) do not repeat until all were seen (`PROJECT.md:134`).
- [F] Every offer leaves out slots the watch lacks (`fitting_slots.gd:51-53`), but treasure, boss and shop are dealt when the floor loads and can show something you already wear (`fitting_offer.gd:31-32`; only `skip_worn` filters, `:59-61`).
- [F] Stopped clock: tune one worn fitting per floor after all fights (`PROJECT.md`, "Stopped clock").
- [F] Income: enemies drop 1 to 3 cogs (`data/enemies/*.tres`, default 1 in `scripts/enemies/enemy_data.gd:22`), a chest 10 (`scripts/rooms/treasure_chest.gd:10`), the bell 12 + 8 (`bell_room.gd:13`).

### Inferences
- [C] Per run over three floors: 3 treasure + 3 boss + 3 shop (paid) + 1 bell + 1 lender = 11 chances. The third boss reward only helps on the top floor. A Brass player fills both slots by about the end of floor 1; after that every find is a swap.
- [C] Chance that Coin Escapement is offered in a treasure room: floor 1 30% + 30% x 30/82 = 41%, floor 2 27%, floor 3 13%. In the shop 30 / 20 / 10%. Each of the four C fittings gets only 7.5% per floor 1 shop roll.
- [C] On a Brass watch on floor 1 the pool has 10 fittings: D 1, C 4, B 2 (Rewind Spring, Close Gear), A 1 (Ticking Lure), S 2.
- [C] Boss reward odds on floor 1, first pick, without the boss fitting: B 55%, A 32.5%, S 12.5%.
- [C] Rough income of a full clear, all rooms equally likely and enemy types equally common: floor 1 about 50 cogs, floor 2 about 65, floor 3 about 75, so about 200 plus bell and secret rooms. The economy spec says about 300 for a win (`docs/superpowers/specs/2026-12-21-economy-and-s-fittings-design.md`, "Why"). In my estimate a shop S fitting (80 to 110) costs more than one whole floor.

### Gaps
- True income per floor was not measured. The death share for the bank is 50% (`scripts/unlocks/unlocks.gd:24`).

## 4. Fitting pairs

### Takeaway
Seven pairs. Six need Balance + Barrel, which fills both of those slots on every watch, so a run can hold only one of the six; the seventh needs a Gold watch. Only Rewind Spring + Windlass Ratchet was measured, and it is the biggest measured gain on two of three guns.

### Cited Findings (all `data/fittings/pairs/<id>.tres`; members checked in `scripts/fittings/fitting_pair_table.gd:9-15`)
| Pair | Bonus [F] |
|---|---|
| Crown Wheel + Cannon Differential (split_bounce, Gold only) | split shots bounce 3 times; each bounce size x1.3 and + 50% of the shot's damage, at least 1 (:11-13; `bullet_tricks.gd:68-70`) |
| Grasshopper Lever + Grace Note (leap_return) | bullets you leap through come back for 3 damage (:11) |
| Coin Escapement + Brass Hoard (coin_shots) | the bullets first fly at enemies for 3 damage, then drop as cogs (:11) |
| Petard + Close Gear (bomb_chain) | bomb kills count as close kills; each drops a bomb of 4 damage, 44 px, 0.5 s (:11-13); small bombs drop none (`scripts/fittings/petard.gd:36`) |
| Thirteenth Bell + Paddle Wheel (walking_ring) | +1 ring shot per second of walking, up to 13 more (:11-12) |
| Ticking Lure + Mantlet (hungry_clock) | the clock swallows bullets within 14 px, each winds, then blows up for 3 + 1 per bullet, at most 12, 56 px (:11-15) |
| Rewind Spring + Windlass Ratchet (instant_reload) | fast magazine emptied without a pause over 0.6 s: next reload is instant (:11; `gun.gd:176`) |

- [F] There are no better odds for the second half of a pair (`docs/superpowers/specs/2026-12-22-fitting-pairs-design.md`, "Non-goals").
- [F] Two pairs need boss-only halves: Grace Note, and Thirteenth Bell + Paddle Wheel (both floor 3 bosses; otherwise the bell prize).

### Inferences
- [C] walking_ring is close to unreachable in a normal run: outside the bell prize both halves come only from two different floor 3 bosses at 20% each, and a floor has one boss. At most one bell room comes per three floors.
- [C] In split_bounce the "at least 1" favours the pistol: after 3 bounces 1 becomes 4 (x4), Encore 2 becomes 5 (x2.5), crossbow 3 becomes 9 (x3, because 1.5 rounds to 2).

### Gaps
- Six pairs have no measurement.

## 5. How bonuses stack, and which gun profits

### Takeaway
Within one kind of number only the strongest worn value counts, but different damage multipliers on one shot multiply without a cap. Bonuses per shot or per magazine as a multiplier favour the crossbow and Encore; flat 1-damage extras favour the pistol.

### Cited Findings
- [F] `best()` takes the maximum of the worn fittings, never a sum (`fitting_slots.gd:170-174`).
- [F] Order on one shot: base x boost, rounded (`gun.gd:313`); then the watch charge x2 (`:320`); then the larger of Tiller Latch and Final Demand, not both (`:223`, `:322`); then Pommel Weight (`:255`). Each of these rounds up (`scripts/bullets/bullet.gd`, `charge()`). No cap exists.
- [F] Double damage from the Power Spring pickup and Compound Interest share one value, so they do not multiply (`gun.gd:133-136`).
- [F] Watch charges add up: `charged_shots += count` (`gun.gd:145-148`). Charged shots also pierce.
- [F] Extra bullets (split sides, back shot, ring) carry gun damage and boost but never the watch charge or heavy bolt (`gun.gd:230-240`, `264-266`).
- [F] Winding by damage uses damage / `wind_needed` (`watch_slot.gd:194-196`). Shards, chain, ring, petard and orbiting shots never wind; split side shots and back shots do.
- [F] Most share-based winding stops at one full use (`watch_slot.gd:215-216`, `236-248`). Only damage, reload and dodge winding can fill the Fusee's stored uses (`:194-209`). All Barrel fittings share one slot, so next to a Fusee in practice only damage does.
- [F] Limits: 60 shards, 3 generations, 4 echoes, 5 coins, 26 ring shots, +50% hoard, 12 blast damage.
- [F] Whole-number floors: shards deal max(1, damage / 2) with whole-number division (`scripts/bullets/shrapnel.gd:25`); burst and chain deal 1 (`bullet_tricks.gd:110`, `chain_drive.tres:17`).

**[C] Expected gain on one target from the formulas, and the measured gain [M]**

| Fitting | On paper without the watch | Measured pistol / crossbow / Encore |
|---|---|---|
| Final Demand | +25% / +60% / +50% | +30 / +60 / +59% |
| Tiller Latch | +33% on every gun | +38 / +33 / +41% |
| Cannon Differential | up to +50% on every gun | +31 / +19 / +27% |
| Chain Drive | flat 1 per tick | +26 / +8 / +14% |
| Double Entry | +0 (behind you), Encore up to +100% | 0 / 0 / +56% |
| Crown Wheel | 0 on a hit that stops the shot | +8 / +27 / +11% |
| Rewind Spring | per use | +13 / +29 / +11% |
| Windlass Ratchet | about 12% wind per cycle | +7 / 0 / +8% |
| Strike Hammer | per use | +24 / 0 / +4% |
| Grace Note, Fusee, Shrapnel Wheel | 0 for this shooter | 0 / 0 / 0 to +4% |
| Rewind + Windlass | pair | +42 / +49 / +80% |

### Inferences
- [C] **Important limit of the measured data: the crossbow and the Encore were at the Gearheart ceiling.** Their base results (9.05 and 8.37) are 99% of "every shot doubled" (9.09 and 8.42). With six of the twelve fittings the crossbow scored exactly 9.05 again. So any fitting that only gives more watch uses cannot show a gain there. The pistol was about one third charged. The 0% of Windlass, Strike Hammer, Fusee and Grace Note on the crossbow is not proof of weakness; with another watch it can differ.
- [C] The same ceiling explains the split numbers: extra bullets are not charged, so against a fully doubled base Cannon Differential can add at most +25%, and Double Entry on the Encore at most +50% (measured +56%, within the noise).
- [C] The results also need more watch uses than damage alone pays for (pistol 324 damage / 80 = about 4 uses, but about 7 needed). Probably the shooter overwinds. I could not check the test script.
- [C] Fast gun: flat extras. A shard is 100% of a pistol shot, 50% of an Encore note, 33% of a bolt; the tuned Cannon burst likewise.
- [C] Strong gun: everything counted in shots. 12 Gearheart charges add 12 damage on the pistol, 24 on the Encore, 36 on the crossbow, for the same 80 damage of winding. Thirteenth Bell's 13 shots are worth 13, 26 and 39.
- [C] Small magazines profit from "loads N bullets": 2 bullets are 17% of a pistol magazine, 40% of a crossbow one. Final Demand too: 1 of 5 shots against 1 of 12.
- [C] **Encore's release turns scattered shots into aimed ones.** Every `PlayerNote` in the air is sent to the cursor, so back shots and split shots that would miss come back and hit. Ring shots of the Thirteenth Bell are notes too and live 2 s (`scenes/bullets/player_note.tscn:13`), so using the watch just before the last note sends the whole ring, 13 x 2 = 26 damage (52 with a full walking_ring), at one target. On other guns only the one or two ring shots flying at a lone boss hit. Read from `gun.gd:192-199` and `264-275`; not tested in game.
- [C] Largest single shots, all proven from the multiplier order: crossbow + Gearheart + Compound Interest + Final Demand = 3 x 2 x 2 x 4 = 48 (Silver). Gold without charge: Compound Interest + Final Demand + Pommel Weight = 3 x 2 x 4 x 3 = 72. Two lender fittings in one run are rare, since a run normally meets the lender once and takes one.
- [C] Current damage multipliers are whole numbers, so rounding does nothing today. A future +10% or +25% would: `charge()` rounds up, so x1.25 on a 1-damage shot becomes 2 (+100%), while a boost rounds to the nearest and x1.25 becomes 1 (+0%).

### Gaps
- Watches other than Gearheart, several enemies, and walls are not measured.

## 6. Boss and enemy HP per floor

### Takeaway
Average boss HP goes 197, 345, 460, 600 (x1.75, x1.33, x1.30). Enemy HP goes from about 12 to 17 to 20. No code raises HP further per floor, so growth comes only from the different enemies and bosses.

### Cited Findings
| Floor | Bosses [F] (`data/bosses/*.tres`, `max_hp`) | Average [C] | Seconds at paper dps, pistol / crossbow / Encore [C] |
|---|---|---|---|
| 1 | Mainspring 180 (:73), Toolmaker 200 (:71), Loose Gears 210 (:64, one shared bar) | 197 | 49 / 43 / 47 |
| 2 | Ornithopter 300 (:95), Tank 330 (:79), Crossbow 360 (:108), Knight 390 (:92) | 345 | 86 / 76 / 82 |
| 3 | Elephant Clock 450 (:96), Musical Boat 450 (:165), Water Wheel 480 (:71) | 460 | 114 / 101 / 109 |
| Top | Master Mechanism 600 (:40) | 600 | 149 / 132 / 143 |

- [F] All bosses got +50% today (commit c5beca4).
- [F] A boss is untouchable for 0.8 s by default at each new phase (`scripts/bosses/boss_data.gd:17`; `boss.gd:77-83`). The Master Mechanism also cuts off damage at each phase border (`scripts/bosses/mechanism/master_mechanism.gd:100-104`).
- [F] Enemy HP (`data/enemies/*.tres`). Floor 1: Mine 5, Hopper 6, Cuckoo 7, Beetle 8, Soldier 12, Ballista 14, Turret 15 (default, `enemy_data.gd:16`), Mortar 25. Floor 2: Mirror Sentry 7, Screw 14, Chariot 14, Pavise 18, Drum Major 20, Organ Gun 26. Floor 3: Lantern Keeper 15, Water Bearer 16, Hour Figure 18, Peacock 18, Candle Clock 24, Scribe 28.
- [F] Soldier and Beetle take double damage during their wind-up (`windup_soldier.tres:38`, `tin_beetle.tres:42`).
- [F] Enemies per wave are 2 to 5 on floors 2 and 3, mostly in 2 waves (`data/rooms/siege_*`, `castle_*`).

### Inferences
- [C] Unweighted average enemy HP: floor 1 11.5, floor 2 16.5, floor 3 19.8 (x1.43, x1.20).
- [C] To keep the floor 1 boss time, a player needs x1.75 damage on floor 2, x2.3 on floor 3 and x3.0 at the top. A Brass watch has no Gear Train slot, so apart from Balance fittings its damage hardly grows: with the pistol the top boss takes about 2.5 minutes of perfect hits.

### Gaps
- Uptime in real boss fights (dodging, walls, phase pauses) is unknown, so real fights last longer.

## 7. Too strong, too weak, nearly useless

### Takeaway
Clearest problems: two S fittings that do nothing for a lone boss, a D fitting that dominates early offers, grades that do not match strength, and a cheap B + C pair that beats every other measured result on the pistol and the Encore. Final Demand and Double Entry depend strongly on the gun.

### Cited Findings and conclusions: too strong
1. **Rewind Spring + Windlass Ratchet** (28 + 20 cogs, B + C). [M] 7.67 / 13.45 / 15.07, which is +42 / +49 / +80%. With it the weakened Encore passes its old base of 10.5. It works on every watch tier from floor 1. The Encore gains most because it spends 56% of its cycle reloading.
2. **Final Demand** (lender). [M] +60% on crossbow and +59% on Encore, +30% on the pistol. The highest single-fitting result on two guns (14.45 and 13.30). The price (3 maximum ticks) ends at the floor boss; the fitting stays.
3. **Pommel Weight** (B). [C] A dash is possible every 0.63 s (`scripts/player/player.gd:252`; `data/player/player_stats.tres:10-11`) and the crossbow fires every 0.5 s, so with constant dashing every bolt can deal 9: about 45 damage in 3.8 s = 11.8 dps, x2.6 on paper. Pistol about x1.4, Encore about x1.6. Not measured; the test shooter apparently did not have it.
4. **Double Entry on the Encore**. [M] +56%, and 0% on the other two against a boss in front. One fitting is top or empty depending on the gun.
5. **Tiller Latch** (A). [M] +33 to +41% on all guns. Even across guns, so a healthy benchmark for an A fitting.

### Too weak or nearly useless
1. **Shrapnel Wheel (S, 80 to 110 cogs)** against a lone boss. [M] 5.40 / 9.05 / 8.40, no gain. [F] The enemy that was hit is ignored by its own shards (`shot_tricks.gd:59`) and shards live 0.35 s (`scenes/bullets/shard.tscn:14`). [C] In a group it can be huge: up to 39 shards per shot, about 18 on average if every shard hits something.
2. **Fusee (S)** adds no uses, only storage. [M] no gain for a shooter who uses the watch at once. [C] It helps only when the watch would sit full; it also takes the only Barrel slot, so nothing else speeds up the winding.
3. **Strike Hammer (S)** depends on the watch. [C] On average 1.875 echoes per use, each at half strength: +94% Gearheart charges. [F] With the Master's Watch it does nothing while the watch is lent: the first echo after 1.5 s stops because the watch is away for 8 s (`watch_slot.gd:180-182`; `scripts/watches/masters_watch/masters_watch.gd:38`; `data/watches/masters_watch.tres:28`), and the chain ends there. The watch script has code meant to add time on an echo (`masters_watch.gd`, `add_time`), so this looks like an unintended conflict (read from the code, not tested in game).
4. **Petard (B, from floor 2)**. [F] 6 damage; the weakest native enemy on floors 2 and 3 has 7 HP. [C] So the bomb alone never kills a fresh enemy there, which also starves its pair with Close Gear. On a 345 HP boss one bomb is under 2%.
5. **Paddle Wheel (B) is weaker than Windlass Ratchet (C)** while shooting. [C] 2.5% per second against 12% per cycle = 4.0 / 3.6 / 4.2% per second. Paddle Wheel alone needs 40 s of walking for one use.
6. **Coin Escapement (D)**: at most 5 cogs per use, yet the most offered fitting on floor 1 (section 3).
7. **Orbit Cam**: only acts on misses; notes that hang until their time runs out just vanish (`player_note.gd:27-31`), so it rarely triggers on the Encore.
8. **Ticking Lure (A)**: no effect on bosses.

### Tunings that add nothing in some builds
- [F] Tuned Windlass fills the magazine on use; Rewind Spring already does (`watch_slot.gd:160-161`; `gun.gd:98`). Inside their own pair that tuning is wasted.
- [F] The crossbow always pierces (`crossbow.tres:16`), so tuned Rewind Spring and tuned Pommel Weight add nothing to it.

### Other risks
- [C] Winding by a share of the spring ignores the watch: 12% is worth 3.6 damage on Pocket Bellows (30 needed) and 12 on the Master's Watch (100 needed) (`data/watches/*.tres:18`). Share-based fittings are therefore strongest on expensive watches.
- [C] Remontoire winds 8% per second while the pistol winds a Gearheart about 5% per second by shooting. Hiding is faster than fighting for the spring, though not for the fight.
- [C] Final Demand + Tiller Latch on Gold waste each other when they fall on the same shot (`gun.gd:223`). On the Encore (magazine 6, every 6th shot) they can line up every time; a manual reload shifts it.
- [F] Outdated text: `PROJECT.md` still names fitting prices D 8 to S 22, a shop fitting at 12 and shop goods at 5 / 10 / 14 cogs. The data files say 15 to 110 and 10 / 20 / 28.

### Gaps
- Fletched Rounds, Close Gear, Mantlet, Brass Hoard, Feather Vane, Orbit Cam, Pommel Weight, Petard, Thirteenth Bell and all lender fittings except two have no measurement.
- Worth measuring next: a second watch that does not double shots (Pocket Bellows or Tempo Regulator) to remove the ceiling, a group of 4 enemies near walls, and Pommel Weight with constant dashing.
