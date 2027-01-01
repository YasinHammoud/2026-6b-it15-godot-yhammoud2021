# Enter the Gungeon: balancing of guns, items and synergies

Labels: **[DEV]** = developer statement or official patch notes. **[WIKI]** = community wiki / datamined number, not confirmed by the developer. **[PLAYER]** = player or reviewer opinion. **[CALC]** = my own arithmetic on wiki numbers. Pages were read through a summarising fetch tool, so developer wording is paraphrased here; check the source before quoting anyone.

"1S" on the wiki is the S tier. Wiki numbers describe the final version (A Farewell to Arms) unless marked "Classic".

## How are guns balanced against each other?

### Takeaway
Starter guns have infinite ammo but only about 14-22 DPS. Found guns are paid for with limited ammo. The middle value of DPS rises with tier, but the tiers overlap heavily: tier describes usefulness and rarity, not just DPS.

### Cited Findings

**Starter guns, all infinite ammo [WIKI]** — [Guns](https://enterthegungeon.wiki.gg/wiki/Guns)

| Gun | Magazine | Damage | Seconds between shots | Reload (s) | DPS |
|---|---|---|---|---|---|
| Rusty Sidearm | 6 | 6 | 0.20 | 1.2 | 16.4 |
| Marine Sidearm | 10 | 5 | 0.25 | 1.2 | 15.6 |
| Rogue Special | 8 | 5 | 0.25 | 1.2 | 13.6 |
| Budget Revolver | 5 | 6 | 0.15 | 0.9 | 20.0 |
| Dart Gun (co-op) | 6 | 6 | 0.20 | 1.0 | 18.0 |
| Robot's Right Hand | 20 | 5 | 0.20 | 1.2 | 20.0 |
| Slinger | 7 | 6 / 4 | 0.10 / 0.25 | 1.3 | 22.4 |
| Blasphemy (sword, B tier) | none | 14 | 0.20 | 1.0 | 28 |

**Examples per tier [WIKI]** — [Guns](https://enterthegungeon.wiki.gg/wiki/Guns)

| Tier | Gun | Magazine | Total ammo | Damage | Reload (s) | DPS |
|---|---|---|---|---|---|---|
| D | Pea Shooter | 6 | 1000 | 4 | 1.5 | 10.6 |
| D | Klobbe | 32 | 900 | 1.2 | 2.0 | 11.9 |
| D | Makarov | 7 | 350 | 5 | 1.2 | 16.6 |
| D | 38 Special | 6 | 350 | 5 | 0.78 | 26.5 |
| D | Regular Shotgun | 8 | 150 | 4x6 | 1.8 | 32.0 |
| C | M1911 | 7 | 200 | 8 | 1.2 | 26.0 |
| C | Shades's Revolver | 6 | 150 | 15 | 1.5 | 30.0 |
| C | Tangler | 4 | 150 | 6x6 | 1.5 | 43.6 |
| C | Glass Cannon | 1 | 25 | 140 | 2.0 | 50.0 |
| B | Cold 45 | 12 | 350 | 6 | 1.2 | 25.3 |
| B | Jolter | 12 | 200 | 13 | 1.2 | 39.5 |
| B | Magnum | 6 | 140 | 13 | 1.0 | 44.6 |
| B | Alien Engine | 400 | 1000 | 10 | 0.9 | 160.4 |
| A | AWP | 8 | 50 | 40 | 2.1 | 30.5 |
| A | Zorgun | 30 | 300 | 5.5 | 0.6 | 57.5 |
| A | Knight's Gun | 6 | 180 | 8x5 | 1.7 | 64.9 |
| A | Old Goldie | 4 | 150 | 3.5x10 | 1.2 | 88.1 |
| S | AKEY-47 (also a key gun) | 30 | 500 | 5.5 | 0.6 | 44.7 |
| S | Patriot | 100 | 500 | 7 | 1.0 | 69.0 |
| S | AU Gun | 1 | 22 | 100 | 1.2 | 80.0 |
| S | Vulcan Cannon | 900 | 900 | 5 | 0.6 | 100.0 |
| S | Yari Launcher | 20 | 140 | 10 / 15 | 1.5 | 221.2 |

- [WIKI] Gunther (S) is an infinite-ammo gun that grows by clearing rooms: 34.6, then 51.9, then 69.2 DPS (6, 9, 12 damage per shot). — [Gunther](https://enterthegungeon.wiki.gg/wiki/Gunther)
- [WIKI] Regular ammo boxes fully refill the held gun. Spread Ammo gives 50% to the held gun and 20% to every other gun. — [Pickups](https://enterthegungeon.wiki.gg/wiki/Pickups)
- [WIKI] Chance of ammo after a room clear: 6% on floor 1, 8.5% on floors 2-3, 9% on floors 4-6, and only if the player holds a gun without infinite ammo. — [Pickups](https://enterthegungeon.wiki.gg/wiki/Pickups)
- [DEV] Dave Crooks says the team tried automatic reloading but kept manual reloading for its tension; an active-reload system was moved onto an item because newcomers already had enough to learn. — [Game Developer Q&A](https://gamedeveloper.com/design/q-a-the-guns-and-dungeons-of-i-enter-the-gungeon-i-)
- [DEV] Crooks says the game can be won with the starting gun. — [Game Developer Q&A](https://gamedeveloper.com/design/q-a-the-guns-and-dungeons-of-i-enter-the-gungeon-i-)

### Inferences
- [CALC] Middle (median) DPS from the wiki table, single-value guns only. Guns with a DPS range, Casey (melee) and Makeshift Cannon are left out, and the C and B samples are partial, so treat these as rough:

| Tier | Guns counted | Median DPS | Lowest-highest | Times a 16.4 starter |
|---|---|---|---|---|
| D | 24 | about 18 | 10-44 | 1.1x |
| C | 33 | about 26 | 2-83 | 1.6x |
| B | 22 | about 36 | 10-160 | 2.2x |
| A | 39 | about 43 | 5-125 | 2.6x |
| S | 16 | about 58 | 29-221 | 3.6x |

- [CALC] A typical D gun barely beats the starter. This may explain why early bad luck feels so bad.
- [CALC] Total ammo x damage (all shots hit, no modifiers) gives a damage budget: 38 Special 1,750; Magnum 1,820; AU Gun 2,200; Pea Shooter 4,000; Vulcan Cannon 4,500; Old Goldie 5,250. Budgets overlap between tiers, so S guns are often faster damage, not more damage.
- [CALC] For simple guns the wiki DPS fits: magazine damage / ((magazine - 1) x shot interval + reload). Rusty Sidearm: 36 / 2.2 = 16.4. It includes reloads, assumes every shot hits, and does not match every gun exactly (Marine Sidearm gives 14.5, wiki says 15.6).

### Gaps
- No developer document with a target DPS or ammo budget per tier was found.
- Hit rate, range, crowd control and safety are not in the DPS value.

## How do quality tiers work, and does the game steer luck?

### Takeaway
Tier sets chest colour, price and drop chance per floor. Luck is steered from both sides: guaranteed chests and shop keys lift poor runs, while "magnificence" strongly lowers the chance of further A/S finds.

### Cited Findings
- [WIKI] Chest colours: brown D, blue C, green B, red A, black S. On every floor one treasure-room chest holds a gun and the other an item. — [Chests](https://enterthegungeon.wiki.gg/wiki/Chests)
- [WIKI] Pool sizes (guns/items): D 30/49, C 68/71, B 70/73, A 44/49, S 20/17. — [Quality](https://enterthegungeon.wiki.gg/wiki/Quality)

**Chest tier chance in % [WIKI]** — [Quality](https://enterthegungeon.wiki.gg/wiki/Quality)

| Floor | Current D/C/B/A/S | Classic D/C/B/A/S |
|---|---|---|
| 1 | 35 / 32 / 20 / 9 / 4 | 42.5 / 35 / 15 / 5 / 2.5 |
| 2 | 10 / 37 / 40 / 9 / 4 | 20 / 32.5 / 35 / 9 / 3.5 |
| 3 | 2 / 26 / 54 / 12.5 / 5.5 | 10 / 22 / 50 / 12.5 / 5.5 |
| 4 | 2 / 20 / 50 / 20 / 8 | same |
| 5 | 0 / 10 / 42.5 / 35 / 12.5 | same |

**Boss reward tier chance in % [WIKI]** — [Quality](https://enterthegungeon.wiki.gg/wiki/Quality)

| Floor | D/C/B/A/S |
|---|---|
| 1 | 10 / 50 / 35 / 4 / 1 |
| 2 | 0 / 40 / 44 / 11 / 8 (adds to 103 as extracted; one value is probably wrong) |
| 3 | 0 / 20 / 40 / 30 / 10 |
| 4 | 0 / 10 / 50 / 30 / 10 |

**Shop tier chance in % [WIKI]** — [Shop](https://enterthegungeon.wiki.gg/wiki/Shop)

| Floor | Current D/C/B/A/S |
|---|---|
| 1 | 60 / 30 / 10 / 0 / 0 |
| 2 | 55 / 35 / 10 / 0 / 0 |
| 3 | 40 / 40 / 15 / 5 / 0 |
| 4 | 20 / 30 / 30 / 20 / 0 |

**Shop prices in casings [WIKI]** — [Merchants](https://enterthegungeon.wiki.gg/wiki/Merchants) (column order was inferred from the table layout)

| Floor (multiplier) | Half heart, blank | Armor, key | Heart, ammo | D | C | B | A | S |
|---|---|---|---|---|---|---|---|---|
| 1 (100%) | 20 | 25 | 30 | 35 | 45 | 65 | 90 | 120 |
| 2 (120%) | 24 | 30 | 36 | 42 | 54 | 78 | 108 | 144 |
| 3 (140%) | 28 | 35 | 42 | 49 | 63 | 91 | 126 | 168 |
| 4 (150%) | 30 | 38 | 45 | 52 | 68 | 98 | 135 | 180 |
| 5 (160%) | 32 | 40 | 48 | 56 | 72 | 104 | 144 | 192 |

- [WIKI] Sell values: D 16, C 21, B 30, A 41, S 54. — [Sell Creep](https://enterthegungeon.wiki.gg/wiki/Sell_Creep). This is 45% of the purchase price, rounded up. — [Money](https://enterthegungeon.wiki.gg/wiki/Money)
- [WIKI] **Magnificence**: starts at 0 and rises by 1 the first time the player picks up each A or S gun or item; dropping or selling does not lower it. Red and black chests already on the floor count too. Chance that a high-tier reward is downgraded, by total: 0 = 0%, 1 = 79.84%, 2 = 95.53%, 3 = 98.62%, 4 = 99.23%, 5 = 99.34%. — [Quality](https://enterthegungeon.wiki.gg/wiki/Quality)
- [WIKI] Room-clear pickups other than ammo: flat 20% chance (30% in co-op). Main weights: half heart 36%, key 24%, blank 11%, armor 6%. — [Pickups](https://enterthegungeon.wiki.gg/wiki/Pickups)
- [WIKI] Rainbow chest: 0.0333% chance to replace a chest; gives 8 guns/items from B to S. — [Chests](https://enterthegungeon.wiki.gg/wiki/Chests)
- [DEV] Patch 2.0.0 (19 Jul 2018) added a new default loot profile: better shops, more frequent room rewards, more generous chests, especially early in a run. The older profile stays available in the options. — [Developer patch thread, Steam](https://steamcommunity.com/app/311690/discussions/0/1711815918578469582)
- [DEV] The same patch replaced hidden "key forcing" with tuned key drops plus guaranteed keys in the first two floors' shops. The reason given is that leaving a key on the ground should never be an advantage. — [GOGDB release notes](https://www.gogdb.org/product/1456912569/releasenotes)
- [DEV] Crooks summarised it as better drops in nearly every category, fewer brown chests, more high-tier chests, more money and better shops, with the aim of being more forgiving for newcomers. — [PlayStation Blog](https://blog.playstation.com/2018/07/19/game-changing-enter-the-gungeon-update-out-today/)
- [DEV] Tiers themselves are a balance tool. 1.0.4 raised Fightsabre's tier; 1.0.6 lowered Chaos Ammolet's; 1.1.0 lowered Heck Blaster, Brick of Cash, Honeycomb, Iron Coin and Smoke Bomb and raised Cog of Battle and Medal of Valor. — [GOGDB release notes](https://www.gogdb.org/product/1456912569/releasenotes)

### Inferences
- [CALC] Price ratio D:S is about 1:3.4, close to the median DPS ratio of about 1:3.2.
- The loot rework cut D chests on floor 1 from 42.5% to 35% and on floor 2 from 20% to 10%, but left floors 4-5 untouched: the help was aimed at the early game.
- After one A/S pickup, about 4 in 5 further A/S rolls are downgraded. This is an anti-snowball rule, the opposite of a pity system.

### Gaps
- No pity counter ("no good drop for N chests") was found on the pages read. That does not prove there is none.
- No developer explanation of magnificence was found.
- Average casings earned per floor could not be found.

## Does it have a boss DPS cap or HP scaling per floor?

### Takeaway
Yes, both. The cap is 30 DPS on floor 1 and rises to 78 on floor 5, measured over 3 seconds. Enemy health rises from 100% to 210%. The cap means most bosses last at least 23-25 seconds.

### Cited Findings
- [WIKI] Boss DPS cap per floor — [Bosses](https://enterthegungeon.wiki.gg/wiki/Bosses). Health and price scaling — [Keep](https://enterthegungeon.wiki.gg/wiki/Keep_of_the_Lead_Lord), [Gungeon Proper](https://enterthegungeon.wiki.gg/wiki/Gungeon_Proper), [Black Powder Mine](https://enterthegungeon.wiki.gg/wiki/Black_Powder_Mine), [Hollow](https://enterthegungeon.wiki.gg/wiki/Hollow), [Forge](https://enterthegungeon.wiki.gg/wiki/Forge)

| Floor | Cap now | Cap before 2.1 | Enemy health | Shop price |
|---|---|---|---|---|
| 1 Keep | 30 | 25 | 100% | 100% |
| 2 Gungeon Proper | 42 | 35 | 130% | 120% |
| 3 Black Powder Mine | 60 | 50 | 160% | 140% |
| 4 Hollow | 70 | 58 | 185% | 150% |
| 5 Forge | 78 | 65 | 210% | 160% |
| 6 Bullet Hell | 80 | 70 | not found | not found |

- [WIKI] Rules: applied over a 3-second window; one shot can deal at most 3x the floor's cap; co-op raises the cap by 70%; no cap in Boss Rush. — [Bosses](https://enterthegungeon.wiki.gg/wiki/Bosses)
- [WIKI] Exceptions that ignore the cap: Glass Cannon, Makeshift Cannon, Yari Launcher, the Boxing Glove's 3-star punch, High Kaliber's souls, and any single projectile of 1,000+ damage. — [Bosses](https://enterthegungeon.wiki.gg/wiki/Bosses). A search extract of the same wiki's [Boss](https://enterthegungeon.wiki.gg/wiki/Boss) page also names Pulse Cannon.
- [WIKI] Boss health: [Gatling Gull](https://enterthegungeon.wiki.gg/wiki/Gatling_Gull) 700 (floor 1), [Gorgun](https://enterthegungeon.wiki.gg/wiki/Gorgun) 975 (floor 2, seen in a search extract only), [Treadnaught](https://enterthegungeon.wiki.gg/wiki/Treadnaught) 1520 (floor 3), [Wallmonger](https://enterthegungeon.wiki.gg/wiki/Wallmonger) 1757.5 (floor 4), [High Dragun](https://enterthegungeon.wiki.gg/wiki/Dragun) 2767.8 + 500 in phase 2 (floor 5).
- [DEV] 2.1 raised the cap slightly to be more lenient for players. — [GOG changelog](https://www.gog.com/forum/enter_the_gungeon/changelog)
- [WIKI] The wiki, not the developer, says the cap exists so that strong guns cannot destroy bosses in seconds. — [Boss](https://enterthegungeon.wiki.gg/wiki/Boss) (seen in a search extract)
- [DEV] 2.0 limited High Priest and Cannonbalrog to two uses each of their immune attacks. — [Developer patch thread, Steam](https://steamcommunity.com/app/311690/discussions/0/1711815918578469582)

### Inferences
- [CALC] Shortest possible fight at the cap, against a fight with only the Rusty Sidearm (16.4 DPS, every shot hits):

| Boss | At the cap now | At the old cap | Starter gun only |
|---|---|---|---|
| Gatling Gull | 23 s | 28 s | 43 s |
| Gorgun | 23 s | 28 s | 59 s |
| Treadnaught | 25 s | 30 s | 93 s |
| Wallmonger | 25 s | 30 s | 107 s |
| High Dragun, phase 1 | 35 s | 43 s | 169 s |

- [CALC] The minimum fight stays near 25 seconds until the final boss, while the starter-only fight grows about 4x. This shows how far the starter gun falls behind.
- [CALC] The 2.1 cap raise is +20% on floors 1-5 and +14% on floor 6.
- [CALC] A median D gun (18 DPS) stays under the floor 1 cap; a median B gun (36) already exceeds it. On floor 1, a very strong gun is mostly wasted on the boss but still pays off in normal rooms.
- The boss values divide neatly by the floor scaling (1520 / 1.6 = 950; 1757.5 / 1.85 = 950), so the wiki figures already seem to include it.

### Gaps
- No first-hand developer reason for introducing the cap was found; only the "more lenient" note for raising it.
- Co-op boss health was not found.

## How are synergies designed, and what changed in Advanced Gungeons & Draguns?

### Takeaway
The July 2018 update (2.0) added several hundred named synergies with a clear on-screen signal. The goal was to answer the complaint that guns were too simple or alike, and weak items deliberately got more synergies.

### Cited Findings
- [DEV] Crooks: about 500 new synergies, with results that are often over the top and very powerful. — [PlayStation Blog](https://blog.playstation.com/2018/07/19/game-changing-enter-the-gungeon-update-out-today/)
- [DEV] Crooks: critics felt too many guns were too simple or too alike, and synergies were partly meant to address that. — [Hypertext interview](https://htxt.co.za/?p=163920)
- [DEV] Crooks: early on the team was very strict about balance and avoided anything too good or too easy; later they relaxed and enjoyed players' creativity. — [Hypertext interview](https://htxt.co.za/?p=163920)
- [DEV, second-hand through the wiki] Brent Sodman said the team deliberately gave "bad" items more synergies than items that were already powerful. The original statement was not found. — [Synergies](https://enterthegungeon.wiki.gg/wiki/Synergies)
- [WIKI] Feedback: a blue arrow above the player, the synergy's name in the item pop-up, and matching items outlined in the menu. — [Synergies](https://enterthegungeon.wiki.gg/wiki/Synergies)
- [WIKI] **Synergy Factor**: items that would complete a synergy get a higher loot weight. With 0 synergies found this run it is x6.0 on a new save, then about x4.0, x2.5, x2.0 and x1.8 as the player has reached deeper floors. After 1 synergy it is x1.12, after 2 x1.03, after 3 x1.01. — [Synergies](https://enterthegungeon.wiki.gg/wiki/Synergies)
- [WIKI] Synergy chests appear in reward rooms at about 5% once the Synergrace character is rescued. — [Chests](https://enterthegungeon.wiki.gg/wiki/Chests)
- [WIKI] Examples — [Synergies](https://enterthegungeon.wiki.gg/wiki/Synergies):
  - Armored Corps (AC-15 + Void Core Assault Rifle): both +25% damage and faster shots.
  - AK-47 Island Forme (AK-47 + Orange): 7 damage per shot instead of 5.5 (+27%).
  - Arctic Warfare (A.W.P. + an ice item): +62.5% damage and freezes.
  - Double Double Helix (Helix + Helix Bullets): 4 projectiles instead of 2, +25% damage.
  - Cold 1896 (Colt 1851 + Cold 45): both guns fire together, magazines doubled.
  - Bomberpal (Bomb + Lil' Bomber): two bombs, charges twice as fast, 40% shorter reload.
  - Akey Breaky (AKEY-47 + Shelleton Key): +10 damage per bullet and infinite ammo.

### Inferences
- Many plain damage synergies sit near +25%, often with a visible change (more projectiles, dual wielding, new element). The strongest ones are reserved for rare items.
- The game steers the player towards a first synergy, then nearly stops helping.

### Gaps
- Exact synergy count before 2.0 and a full list of removed pre-2.0 synergies were not found.

## Which guns/items were nerfed or buffed?

### Takeaway
The official notes almost never give before/after numbers; twice they only say there were many balance changes. The boss cap and the loot tables are the only before/after values found, and those come from the wiki.

### Cited Findings
- Before/after values available [WIKI]: boss cap 25 to 30 on floor 1 and 65 to 78 on floor 5 ([Bosses](https://enterthegungeon.wiki.gg/wiki/Bosses)); floor 1 chest chances D 42.5% to 35%, A 5% to 9%, S 2.5% to 4% ([Quality](https://enterthegungeon.wiki.gg/wiki/Quality)).

All entries below are [DEV] patch notes without numbers — [GOGDB release notes](https://www.gogdb.org/product/1456912569/releasenotes):

| Patch | Change | Reason given |
|---|---|---|
| 1.0.4 (Apr 2016) | Treadnaught made easier | lower difficulty |
| 1.0.8 (May 2016) | Coolness cooldown reduction capped at 50% | none |
| 1.0.10 (Sep 2016) | Yari better against bosses, Flame Hand greatly improved, Big Boy improved | none |
| 1.1.0 (Jan 2017) | Buffs: Gamma Ray, Charmed Bow, Luxin Cannon, Demon Head, Plunger, Yari, Zilla Shotgun; more ammo for Ice Breaker and Polaris | none |
| 1.1.0 | Slight nerfs: Bloody 9mm, Gunbow, Cursed Bullets | none |
| 1.1.1 (Feb 2017) | Chaos Bullets toned down with beam weapons | overpowered |
| 2.0.2 (Jul 2018) | Several explosive items no longer hurt the player | none |
| 2.0.6 (Jul 2018) | One unnamed synergy's damage reduced; Elder Blank + Luxin Cannon limited | first one overpowered |
| 2.0.9 (Jul 2018) | Fightsaber + Knife Shield synergy toned down | far too strong |
| 2.1.2 (Apr 2019) | Many gun/item changes; red chests with health items also drop a key | make red chests consistently good |
| 2.1.7 (Apr 2019) | Knight's Gun nerfed; still meant to be good | was too strong |
| 2.1.7 | Ticket no longer refunds its own cooldown | none |

### Inferences
- The pattern: buffs come in broad groups, nerfs are few and target runaway combinations (infinite loops, multipliers on beam weapons).
- The "red chest should feel like a red chest" fix means raising the floor of a tier, not its ceiling.

### Gaps
- Per-gun before/after numbers could not be verified. The Fandom wiki, which has its own version pages, blocked access (HTTP 402).

## What do players praise and criticise?

### Takeaway
The main complaints are the weak starter gun on bosses, scarce loot and dependence on luck, and a cap that wastes strong builds. The 2018 update was received as an improvement.

### Cited Findings
- [PLAYER] PC Gamer's review found it infuriating to be stuck shooting bosses with the starter pistol, called loot and ammo stingy, and felt most guns were flat to fire. It praised hand-made rooms as fair and secondary gun effects as strategic. — [PC Gamer review](https://www.pcgamer.com/uk/enter-the-gungeon-review)
- [PLAYER] A later PC Gamer piece says randomness used to feel stingy and that the expansion improved the game a lot. — [PC Gamer](https://www.pcgamer.com/au/thanks-to-its-huge-expansion-i-no-longer-suck-at-enter-the-gungeon/)
- [PLAYER] Steam thread on the cap (Sep 2018, 11 comments). For: boss kills always need skill, and pacing is better. Against: it makes fights too similar, hurts replay value and wastes guns like the Big Shotgun and Patriot. Suggestions: raise it, scale damage down softly instead of a hard cap, or add an item that removes it. — [Steam discussion](https://steamcommunity.com/app/311690/discussions/0/1743346190274433318)
- [PLAYER] Steam thread on the Gunslinger (Apr 2019): one player blames poor drops for lost runs; others answer that the same guns are viable and that practice matters more. — [Steam discussion](https://steamcommunity.com/app/311690/discussions/0/1681441347870727953)
- [DEV] Crooks agrees the game is too hard for some, by design. — [Game Developer Q&A](https://gamedeveloper.com/design/q-a-the-guns-and-dungeons-of-i-enter-the-gungeon-i-). He also says a run is very winnable after an early hit, and that design choices were made to reduce the urge to restart. — [Hypertext interview](https://htxt.co.za/?p=163920)

### Inferences
- "Bullet sponge" is partly the starter gun, not the boss: with the starter, a floor 4 boss takes about 4 times as long as at the cap (107 s against 25 s).
- Ideas for a small team, not claims about Gungeon: set a target minimum and maximum boss time per floor; keep the starter at least half as strong as a typical found weapon on each floor; use a soft cap and show it to the player; give weak upgrades more synergies; raise the odds of the first synergy.

### Gaps
- Opinions come from a few reviews and two threads. No survey or win-rate data by gun was found.
- The TrustedReviews and GameRevolution pages could not be opened, so they are not used here.
