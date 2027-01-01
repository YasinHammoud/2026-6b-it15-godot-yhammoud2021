# The Binding of Isaac: how items, stats and synergies are balanced

Labels: **[DEV]** developer statement or patch note, **[WIKI]** wiki / datamined value, **[PRESS]** journalist, **[PLAYER]** player opinion.
Versions: Rebirth (R), Afterbirth (AB), Afterbirth+ (AB+), Repentance (Rep), Repentance+ (Rep+).
Reading note: wiki pages were read through a text extractor that drops square-root signs. Both stat formulas below were restored by checking them against the page's own worked examples; the check is given each time.

## How do the damage and tear-rate formulas work?

### Takeaway
Ordinary damage ups go under a square root, ordinary tear ups go under a square root and stop at 5 shots per second. Only a small set of special items (flat bonuses, multipliers, direct fire-rate changes) escapes these limits, so those few items decide how strong a run gets.

### Cited Findings
**Damage**
- [WIKI] Effective damage = (CharacterBase x sqrt(TotalDamageUps x 1.2 + 1) + FlatDamageUps) x Multipliers. Base is 3.50 for most characters. The page's example gives 3.5 x (1 x 1.2 + 1)^0.5 = about 5.19 for one +1 damage up, and about 6.45 for two (first adds about 1.69, second about 1.26) — [wiki.gg Damage](https://bindingofisaacrebirth.wiki.gg/wiki/Damage)
- [WIKI] The page says the formula "makes most damage upgrades less potent the more that Isaac has" — [wiki.gg Damage](https://bindingofisaacrebirth.wiki.gg/wiki/Damage)
- [WIKI] Flat damage is added after the square root and is then multiplied. (The extracted formula's brackets are ambiguous, but the text says flat modifiers come "after the main formula".) — [wiki.gg Damage](https://bindingofisaacrebirth.wiki.gg/wiki/Damage)
- [WIKI] Most multipliers multiply with each other: Proptosis 2x and Eve's Mascara 2x give 4x. Exception: Cricket's Head, Magic Mushroom, and Blood of the Martyr + Book of Belial are 1.5x each but do NOT stack with one another (two of them still give 1.5x, not 2.25x) — [wiki.gg Damage](https://bindingofisaacrebirth.wiki.gg/wiki/Damage)
- [WIKI] Other multipliers: Sacred Heart 2.3x; Immaculate Heart 1.2x (Rep/Rep+); 20/20 0.8x (Rep/Rep+); Almond Milk 0.3x (Rep/Rep+); Crown of Light 2x while no red heart is empty — [wiki.gg Damage](https://bindingofisaacrebirth.wiki.gg/wiki/Damage)
- [WIKI] Character base damage is itself a multiplier on 3.50: Eve 0.75x (2.625), Cain 1.2x (4.20), Judas 1.35x (4.725), Azazel 1.5x (5.25) — [wiki.gg Damage](https://bindingofisaacrebirth.wiki.gg/wiki/Damage)

**Fire rate**
- [WIKI] Shots per second = (30 / (TearDelay + 1) + direct additions) x fire-rate multipliers — [wiki.gg Tears](https://bindingofisaacrebirth.wiki.gg/wiki/Tears)
- [WIKI] Tear delay for Tears stat T of 0 or more = max(5, 16 - 6 x sqrt(1.3 x T + 1)); for T between -0.77 and 0, 16 - 6 x sqrt(1.3T + 1) - 6T; for T of -0.77 or less, 16 - 6T. Check of the restored root: the page says T = 1.816 is where delay 5 is reached (16 - 6 x sqrt(3.361) = 5.0) and that two +0.7 items get the delay "under 6" (T = 1.4 gives 5.92); without the root neither holds — [wiki.gg Tears](https://bindingofisaacrebirth.wiki.gg/wiki/Tears)
- [WIKI] Start value: T = 0, about 2.73 shots per second. Limit from tear ups alone: delay 5 = 5 shots per second. Extra Tears above the limit do nothing directly — [wiki.gg Tears](https://bindingofisaacrebirth.wiki.gg/wiki/Tears)
- [WIKI] The limit is reached at T of about 1.37 before Repentance (delay was rounded down to a whole number) and about 1.82 in Rep/Rep+ (no rounding). Hard maximum: 15 shots/s (delay 1) before Repentance, 120 shots/s in Rep/Rep+ — [wiki.gg Tears](https://bindingofisaacrebirth.wiki.gg/wiki/Tears)
- [WIKI] Before Repentance, special items took off 1 or 2 delay. Repentance replaced each "-1 delay" with about +0.5 shots/s added directly — [wiki.gg Tears](https://bindingofisaacrebirth.wiki.gg/wiki/Tears)
- [WIKI] Rep fire-rate multipliers: Soy Milk 5.5x, Almond Milk 4x, Eye Drops 1.2x, Technology 2 2/3x, Eve's Mascara 0.66x, Inner Eye 0.51x, Polyphemus and Mutant Spider 0.42x, Dr. Fetus 0.4x, Brimstone and Ipecac 1/3x, Monstro's Lung 1/4.3x — [wiki.gg Tears](https://bindingofisaacrebirth.wiki.gg/wiki/Tears)

**Items with a built-in trade**
- [WIKI] Polyphemus: damage (Damage + 4) x 2, fire rate x 0.42 in Rep/Rep+ (before: delay x 2.1 + 3); quality 4 — [wiki.gg Polyphemus](https://bindingofisaacrebirth.wiki.gg/wiki/Polyphemus)
- [WIKI] The Inner Eye (triple shot): fire rate x 0.51 in Rep/Rep+ (before: delay x 2.1 + 3) — [wiki.gg Inner Eye](https://bindingofisaacrebirth.wiki.gg/wiki/The_Inner_Eye)
- [WIKI] Soy Milk: damage x 0.2, fire rate x 5.5 in Rep/Rep+. Before Repentance (delay / 4) - 2: a small DPS gain at base stats, but a DPS LOSS once delay was already 8 or lower — [wiki.gg Soy Milk](https://bindingofisaacrebirth.wiki.gg/wiki/Soy_Milk)
- [WIKI] Sacred Heart: 2.3x damage and +1 flat, paid with -0.4 tears and -0.25 shot speed; quality 4 — [wiki.gg Sacred Heart](https://bindingofisaacrebirth.wiki.gg/wiki/Sacred_Heart)

### Inferences
Own calculations from the formulas above, not sourced figures:

| +1 damage ups | Damage | Gain of the last one |
|---|---|---|
| 0 | 3.50 | - |
| 1 | 5.19 | +48% |
| 2 | 6.45 | +24% |
| 3 | 7.51 | +16% |
| 4 | 8.43 | +12% |
| 5 | 9.26 | +10% |
| 10 | 12.62 | about +5% |

| Tears stat | Delay | Shots/s (Rep) |
|---|---|---|
| 0 | 10 | 2.73 |
| 0.7 | 7.71 | 3.44 |
| 1.4 | 5.92 | 4.34 |
| 1.82 | 5 | 5.00 |

- What this prevents: many small ups cannot run away (10 damage ups = 3.6x damage, not 11x), while the first one or two still feel large. The fire-rate limit alone allows at most 1.83x.
- What it does not prevent: multipliers. That is why they are few and why the common 1.5x ones share one slot. "Same group does not stack" is a cheap rule to copy.
- Trade items at base stats: Soy Milk 0.2 x 5.5 = 1.1x DPS; Inner Eye 3 x 0.51 = 1.53x if all shots hit; 20/20 2 x 0.8 = 1.6x; Polyphemus at 3.5 damage = 15 x 0.42 = 6.3, so 1.8x DPS, but at 10 damage only about 1.18x. Polyphemus is strong early and levels off by itself because of its +4 flat part.
- Moving from "minus delay" to "plus shots per second" stops the hidden snowball where taking 1 frame off a short delay is worth far more than off a long one.

### Gaps
- No developer statement was found that explains why the square root was chosen; "what it prevents" is inferred.
- The end of the wiki Damage page (exact order of all exceptions) was not read.

## What is the item quality system, and how do pools and weights work?

### Takeaway
Quality (0 to 4) is a hidden rating that mainly drives rerolls and a few items; it does not by itself set drop odds. Odds come from which pool an item is in and its weight there: normally 1, lowered to 0.1 to 0.5 for selected strong or odd items.

### Cited Findings
- [WIKI] Quality was added in Repentance, runs 0 to 4, is hidden, and is described as arbitrary, not a measure of how useful an item is in a given run — [wiki.gg Item Quality](https://bindingofisaacrebirth.wiki.gg/wiki/Item_Quality)
- [WIKI] What uses it: Sacred Orb rerolls every quality 0-1 item and 33% of quality 2; Tainted Lost has a 20% chance to reroll quality 2 or lower; Tainted Bethany's Birthright gives only quality 3+ wisps; NO! (upgraded) rerolls quality 0; Bag of Crafting picks results by it; Rep+ adds Poker Chip (rerolls quality 0-2 from chests) and Abyss (locust damage by quality) — [wiki.gg Item Quality](https://bindingofisaacrebirth.wiki.gg/wiki/Item_Quality)
- [WIKI, LOW CONFIDENCE] Partial count, activated items only, 138 of 171, Repentance values: quality 0: 15; 1: 53; 2: 42; 3: 19; 4: 9. Counted automatically from a cut-off table, so use it for the shape only — [wiki.gg Items](https://bindingofisaacrebirth.wiki.gg/wiki/Items)
- [WIKI] Examples of quality 4: Brimstone, Sacred Heart, Polyphemus, 20/20, Holy Mantle — [Brimstone](https://bindingofisaacrebirth.wiki.gg/wiki/Brimstone), [Sacred Heart](https://bindingofisaacrebirth.wiki.gg/wiki/Sacred_Heart), [Polyphemus](https://bindingofisaacrebirth.wiki.gg/wiki/Polyphemus), [20/20](https://bindingofisaacrebirth.wiki.gg/wiki/20/20), [Holy Mantle](https://bindingofisaacrebirth.wiki.gg/wiki/Holy_Mantle)
- [WIKI] Chance of an item = its weight / total weight of the pool. Nearly all weights are 1. The page's example: 200 items of weight 1 = 0.5% each; an item at 0.5 has about half that — [wiki.gg Item Pool](https://bindingofisaacrebirth.wiki.gg/wiki/Item_Pool)
- [WIKI] Lowered weights in the Rep/Rep+ Treasure Room: 0.1 for Epic Fetus, Mega Mush, Pyro, Skeleton Key, Spindown Dice; 0.2 for Holy Mantle, Mom's Knife, Holy Light, Death's Touch, Astral Projection, The Body/Mind/Soul/Relic; 0.5 for Magic Mushroom, The Halo, Eternal D6, Gello, Plum Flute, Esau Jr. — [wiki.gg Item Pool](https://bindingofisaacrebirth.wiki.gg/wiki/Item_Pool)
- [WIKI] Before Repentance only a handful of items had a weight other than 1 (Mega Blast 0.2, Plan C 0.2, Delirious 0.4, Bomber Boy 0.2) — [wiki.gg Item Pool](https://bindingofisaacrebirth.wiki.gg/wiki/Item_Pool)
- [WIKI] Repeat protection: in the Treasure Room, SEEING an item removes it from the pool, taken or not. Other pools only lower its weight on sight (50% for beggars and Curse Room, 40% for golden/red chests, 10% for Library). Picking an item up removes it from all pools. An empty pool falls back to the Treasure Room pool — [wiki.gg Item Pool](https://bindingofisaacrebirth.wiki.gg/wiki/Item_Pool)
- [DEV, patch notes via press] At Repentance's release Epic Fetus moved from Treasure to Secret Room pool, Magic Mushroom left the Boss pool, and about a dozen Treasure items got a lower weight — [DualShockers patch notes](https://www.dualshockers.com/the-binding-of-isaac-repentance-patch-notes-full-list-of-new-features/). Conflict: the wiki still lists Epic Fetus in Treasure at 0.1, so it may have been re-added later — [wiki.gg Item Pool](https://bindingofisaacrebirth.wiki.gg/wiki/Item_Pool)
- [WIKI] Qualities are retuned over time. Rep v1.7.5: Holy Water 0 to 3, D infinity 1 to 4, Serpent's Kiss 4 to 2, 120 Volt 3 to 2 — [wiki.gg V1.7.5](https://bindingofisaacrebirth.wiki.gg/wiki/V1.7.5)
- [WIKI] Rep+: Void, Abyss, Satanic Bible 4 to 3; D100 3 to 1; Guillotine and Mars 2 to 0; Rock Bottom 3 to 4; Inner Eye, The Halo, Lachryphagy, Luna, My Reflection 2 to 3; about 40 items went 2 to 1 — [wiki.gg Repentance+](https://bindingofisaacrebirth.wiki.gg/wiki/Repentance%2B)

### Inferences
- Isaac separates three levers a small team can copy: WHERE an item appears (pool), HOW OFTEN (weight), and a hidden RATING for rerolls and guarantees. A too-strong item can be made rare without weakening its effect.
- With weight 0.1 in a pool of about 200, an item shows up in roughly 1 of 2,000 rolls instead of 1 of 200.
- Rep+ lowered far more qualities than it raised. Because quality drives rerolls, that changes what Sacred Orb and Tainted Lost players see, not normal drops.

### Gaps
- The full number of items per quality (passives included) could not be verified; the wiki table was too long to read whole and no public count was found.
- Total items per pool were not found.

## How do boss armor and HP scaling per floor work?

### Takeaway
Enemies with "stage HP" grow by a fixed amount per floor and stop growing at stage 10; late bosses instead use armor, a soft limit on damage per second that forces a minimum fight length on very strong builds.

### Cited Findings
**HP per floor**
- [WIKI] HP = BaseHP + (min(4, Stage) + 0.8 x clamp(Stage - 5, 0, 5)) x StageHP. So full steps on stages 1-4, none on 5, 0.8 steps on 6-10, no growth after 10 — [wiki.gg Stage HP](https://bindingofisaacrebirth.wiki.gg/wiki/Stage_HP)
- [WIKI] Example Dip (3 base, 1 stage HP): 4 HP on stage 1, 9.4 on stage 8, 11 on stage 12 — [wiki.gg Stage HP](https://bindingofisaacrebirth.wiki.gg/wiki/Stage_HP)
- [WIKI] Only 52 monsters and 18 bosses use it. Stage HP values run from 0.2 (Swarm Spider) to 14 (Holy Bony) for monsters and up to 45 for bosses (Krampus, The Fallen) — [wiki.gg Stage HP](https://bindingofisaacrebirth.wiki.gg/wiki/Stage_HP)
- [WIKI] Repentance raised several Sins from 15 to 20 stage HP and gave Boom Flies 3 (before: 0) — [wiki.gg Stage HP](https://bindingofisaacrebirth.wiki.gg/wiki/Stage_HP)

**Armor**
- [WIKI] Introduced in Afterbirth. Soft DPS cap = base HP / armor value. Damage per second below the cap is untouched, above it is reduced — [wiki.gg Damage Scaling](https://bindingofisaacrebirth.wiki.gg/wiki/Damage_Scaling)
- [WIKI] It looks at damage taken in the last 4 seconds (120 logic frames). A single hit above 4x the soft cap is reduced in advance. The reduction never goes below 0.09x, so every hit keeps at least 9% — [wiki.gg Damage Scaling](https://bindingofisaacrebirth.wiki.gg/wiki/Damage_Scaling)

| Boss | HP | Armor | Soft cap (DPS) | Version with armor |
|---|---|---|---|---|
| Satan | 600 | 12 | 50 | Rep+ |
| Isaac | 2,000 | 20 | 100 | Rep+ |
| ??? (Chest) | 2,000 | 25 | 80 | Rep+ |
| The Lamb | 2,000 | 25 | 80 | Rep+ |
| Hush, phase 2 | 6,666 | 160, later 140 | 41.66, later 47.61 | before Rep, later Rep on |
| Ultra Greed | 3,500 | 85 | 41.18 | no note |
| Ultra Greedier | 2,500 | 85, later 60 | 29.41, later 41.67 | AB+, later Rep on |
| Mega Satan, phase 1 | 5,000 | 90 | 55.56 | Rep, Rep+ |
| Mega Satan, phase 2 | 2,000 | 90 | 22.22 | Rep, Rep+ |
| Mother, phase 1 | 2,222 | 90 | 24.69 | Rep, Rep+ |
| Mother, phase 2 | 2,000 | 90 | 22.22 | Rep, Rep+ |
| Dogma (each form) | 1,200 | 30 | 40 | Rep, Rep+ |
| The Beast | 10,000 | 60 | 166.67 | Rep, Rep+ |
| Delirium (transformed only) | 10,000 | up to 80 | up to 125 | AB+ on |

All rows: [WIKI] — [wiki.gg Damage Scaling](https://bindingofisaacrebirth.wiki.gg/wiki/Damage_Scaling)
- [WIKI] Bombs and most explosions, Necronomicon-type effects, strong knockback damage and the Tick trinket ignore armor. Dr. Fetus, Epic Fetus, Fire Mind and Ipecac explosions do NOT ignore it — [wiki.gg Damage Scaling](https://bindingofisaacrebirth.wiki.gg/wiki/Damage_Scaling)
- [DEV, patch notes via press] Repentance raised bomb damage from 60 to 100 and made bombs pierce armor; Mega Satan got boss armor, "not as much as Hush" — [DualShockers patch notes](https://www.dualshockers.com/the-binding-of-isaac-repentance-patch-notes-full-list-of-new-features/)
- [PLAYER] A design blog calls boss armor a "much-maligned mechanic" — [On Games And Design, 13 Apr 2026](https://urflow.bearblog.dev/roguelites-the-binding-of-isaac)

### Inferences
- Since cap = HP / armor, the armor number is simply the fight length in seconds at the cap: Mega Satan phase 1 about 90 s, Hush phase 2 about 140 s (Rep on), Satan 12 s. A designer can set "this boss should last at least about X seconds" directly. Strong builds still finish faster, because the cap is soft.
- Armor does not hurt weak builds, unlike more HP, which punishes them most. That is its main advantage.
- Rep+ gave the older end bosses only light armor (12-25), enough to stop kills within a few seconds.
- Risk: a player who worked for a strong build feels it taken away. Bombs as an exception give a way around it.
- Stage HP grows linearly and stops, while player power multiplies. So the game lets a good build outgrow normal enemies, and only end bosses resist.

### Gaps
- The exact damage multiplier above the cap is unknown. A user on the [talk page](https://bindingofisaacrebirth.wiki.gg/wiki/Talk:Damage_Scaling) says the once-published formula is wrong or incomplete. Do not quote values for "2x the cap".
- No developer statement on why armor exists was found.

## How are synergies handled, and what do the developers say about broken versus weak runs?

### Takeaway
Most effects combine freely; items that replace the shot follow hand-set priority rules, with a group of real hand-made fusions. McMillen's stated aim in Repentance was fewer broken runs AND fewer bad runs, not the end of powerful combinations.

### Cited Findings
- [DEV] Original game (2011): "70 percent of the items in Isaac stack, and all the item abilities will affect Isaac in some way" — [McMillen, Game Developer postmortem](https://www.gamedeveloper.com/business/postmortem-mcmillen-and-himsl-s-i-the-binding-of-isaac-i-)
- [DEV] Cost of that: some bugs from the many variables took "100,000+ people four weeks to find" — [Game Developer postmortem](https://www.gamedeveloper.com/business/postmortem-mcmillen-and-himsl-s-i-the-binding-of-isaac-i-)
- [WIKI] Brimstone shows the layers. (1) It cancels many shot effects: Dr. Fetus, Epic Fetus, Holy Light, Lead Pencil, Spirit Sword. (2) For some items only the stats count: Cricket's Body, Technology 2. (3) Some are hand-made fusions: Tech X fires a Brimstone ring, Ludovico makes a steerable ring, Mom's Knife fires a barrage, Monstro's Lung adds 3-5 random beams — [wiki.gg Brimstone](https://bindingofisaacrebirth.wiki.gg/wiki/Brimstone)
- [WIKI] Rebirth's 20/20 was simply overridden by Brimstone, Inner Eye, Mom's Knife, Monstro's Lung, Mutant Spider and Technology. In Rep it adds beams to Brimstone, and Polyphemus + 20/20 is a set synergy — [wiki.gg 20/20](https://bindingofisaacrebirth.wiki.gg/wiki/20/20), [wiki.gg Brimstone](https://bindingofisaacrebirth.wiki.gg/wiki/Brimstone)
- [WIKI] Second copies are limited by hand: in Rep the first extra Brimstone gives 1.2x damage, +1 damage and double width, later copies only +1 damage. At most 16 beams — [wiki.gg Brimstone](https://bindingofisaacrebirth.wiki.gg/wiki/Brimstone)
- [DEV] "We rebalanced the game to hand you fewer BROKEN runs but also made there be fewer SHIT runs." (April 2021, on Rep) — [McMillen, GameGrin](https://gamegrin.com/articles/edmund-mcmillen-interview)
- [PRESS reporting DEV] McMillen did not mind powerful combinations, but wanted them to need three or four specific items instead of two. The original quote was not found; this is a paraphrase — [copy of a GameRant article](https://royalbluetron.pages.dev/posts/the-binding-of-isaac-repentance-s-nerfs-make-sense-now) (the GameRant original returned 404)
- [DEV] On Rep+: public polls were used to find the worst items, with "worst" meaning useless. "I never want the player to feel fucked over by getting a do-nothing item." The aim is that all items have some use, "better in some archetypes and play styles than others" — [McMillen, Cubed3](https://www.cubed3.com/features/interviews/edmund-mcmillen-discusses-the-binding-of-isaac-repentance)
- [DEV] Disliked but swingy items such as Bob's Brain and Curse of the Tower were kept because "chaos can be a lot of fun sometimes" — [McMillen, Cubed3](https://www.cubed3.com/features/interviews/edmund-mcmillen-discusses-the-binding-of-isaac-repentance)

### Inferences
- A workable rule for a small team: write effects as independent modifiers that always stack; give each shot-replacing item a clear priority; hand-make only a limited list of fusions; when an item loses, at least keep its stats so it is never a dead pick.
- "Raise the number of parts needed for a broken build" is a gentler nerf than lowering numbers.

### Gaps
- No count of hand-made versus automatic synergies was found.
- McMillen's tweets defending the nerfs are only known second hand.

## Which items were nerfed or buffed in Repentance and Repentance+?

### Takeaway
Repentance cut repeatable resource loops and multi-hit damage while buffing bombs and neglected items; Repentance+ mostly reworked useless items. Players accepted many changes but attacked the ones that made an item feel dead, and some were partly undone within days.

### Cited Findings
**Repentance at release (2021)**, [DEV, patch notes via press] — [DualShockers patch notes](https://www.dualshockers.com/the-binding-of-isaac-repentance-patch-notes-full-list-of-new-features/)

| Item | Before | After |
|---|---|---|
| Brimstone beam | 13 ticks | 9 ticks |
| Technology Zero | 100% damage per tick | 30% |
| Lil Brimstone | 3.5 x 9 ticks | 2.5 x 8 ticks |
| Blue spiders | 2.5x Isaac's damage | 2x |
| Cracked Crown | +33% stats | +20% |
| Lucky Rock coin chance | 100% | 33% |
| Flat/Burnt/Bloody Penny | 50% | 25% |
| Book of the Dead charge | 4 | 6 |
| Bombs | 60 damage | 100, ignore armor |
| Mega bombs | 110 | 185 |
| Bob's Rotten Head | 50 damage, 3 charges | 185 damage, 2 charges |
| Sister Maggy | 3.5 | 5 |
| Hot Bombs contact | 1 | 16 |
| Missing Page 2 | 40 | 80 |
| Necronomicon, The Bible and others | 6 charges | 4 |

- [WIKI] Guppy: chance to spawn a blue fly per attack 100% to 50% (Rep) — [wiki.gg Repentance](https://bindingofisaacrebirth.wiki.gg/wiki/Repentance)
- [PRESS] Blank Card no longer copies runes, which ended the endless item copying with Jera. Batteries became rarer as room rewards, many Devil Room prices went up, Hard Mode shops got worse — [copy of GameRant article](https://royalbluetron.pages.dev/posts/the-binding-of-isaac-repentance-s-nerfs-make-sense-now)
- [PRESS] Within a few days the shop change was partly reverted and soul-heart rocks became more common — [copy of GameRant article](https://royalbluetron.pages.dev/posts/the-binding-of-isaac-repentance-s-nerfs-make-sense-now)

**Later Repentance patches**
- [WIKI] v1.7.5: Holy Mantle safe time after a hit 0.5 s to 1 s; Godhead aura damage 1.05 to 2; higher-tier angel shop items 15 to 30 coins; Ghost Pepper and Bird's Eye capped at 50% trigger chance — [wiki.gg V1.7.5](https://bindingofisaacrebirth.wiki.gg/wiki/V1.7.5)
- [PRESS on patch notes] v1.7.9 (Nov 2022): C Section 100% damage every 8 frames to 75% every 10; 20/20 penalty -25% to -20%; Isaac's Tears +5 damage — [Player.One](https://player.one/binding-isaac-rebirth-major-item-changes-implemented-update-179-151930)

**Repentance+** [WIKI] — [wiki.gg Repentance+](https://bindingofisaacrebirth.wiki.gg/wiki/Repentance%2B)
- Buffs: Void 6 to 4 charges; Epiphora full power after 6 s (before 9); God's Flesh 10% to 20%; Bag Lunch 2% to 5%; Tonsil 6-12 hits (before 12-20); Lazy Worm +0.5 damage; 2Spooky +0.5 fire rate and +0.2 shot speed; Jupiter heals 2 red hearts (before half a heart).
- Nerfs: Mega Bean 3 to 6 rooms; Eden's Blessing copy limit 10 to 2; 1up! and D20 weight 1 to 0.1 in Greed pools.

**Reactions** [PLAYER]
- April 2021: Guppy, D4/D100 and Sharp Plug nerfs went too far; one player says it "ended up making broken items even more necessary because of how terrible everything else is". Others: "some changes were necessary since some items could hard carry you" — [Steam thread](https://steamcommunity.com/app/250900/discussions/0/3068614788779198199)
- May 2021: long 12-room recharges on copied cards were attacked ("Your active is dead for so long with the 12 charges"); the same thread's author liked having to "put in some more effort to break the game". Players asked for 6, 8 or 10 instead of a jump to 12 — [Steam thread](https://steamcommunity.com/app/250900/discussions/0/3122660456805954742)
- [PRESS] PC Gamer (16 April 2021) says the update "wipe[s] out years of popular strategies" (only the summary could be read) — [PC Gamer](https://pcgamer.com/the-binding-of-isaac-repentance-feels-like-a-whole-new-game-and-some-fans-are-struggling-to-adapt)

### Inferences
- C Section: from 100% per 8 frames to 75% per 10 frames is 40% less DPS. Brimstone: 13 to 9 ticks is about 31% less per beam. 20/20: 1.5x to 1.6x total.
- Multi-hit weapons were nerfed by tick count and tick damage, not by base damage: a good lever for beams and continuous guns.
- Loops (free copies, free recharges) were removed outright, plain strength was only trimmed.
- The complaints are mostly about waiting (recharge) and dead items, less about lower damage. Avoid large jumps such as 6 to 12.

### Gaps
- Most patch notes give no reason for single changes.
- SteamDB copies of the official notes refused access; release numbers come from press and wiki copies.
- Forum threads are small samples, not a measure of all players.

## What do players praise and criticise about the balance?

### Takeaway
Players love the power spikes and variety; they criticise weak items filling the pool, big differences between lucky and unlucky runs, and rewards that go to those already winning.

### Cited Findings
- [PLAYER] Power spikes are part of the appeal, and Repentance's tuning of weights plus buffs to weak items may be "the best compromise you can have" — [On Games And Design, 13 Apr 2026](https://urflow.bearblog.dev/roguelites-the-binding-of-isaac)
- [PLAYER] Pool dilution: "Every bad item you add to the item pool therefore dilutes the chance of you finding a good item." — [On Games And Design](https://urflow.bearblog.dev/roguelites-the-binding-of-isaac)
- [PLAYER] Snowball: Devil/Angel Rooms are less likely for people on a bad run, and players often restart runs that begin weakly — [On Games And Design](https://urflow.bearblog.dev/roguelites-the-binding-of-isaac)
- [PLAYER] Luck: the game "can easily be more luck oriented and reliant than it can be on skill"; proposed fix: guaranteed quality in Treasure Rooms based on what you hold. Another commenter prefers to let "the game be random" — [Steam thread](https://steamcommunity.com/app/250900/discussions/0/3122660456794928443)
- [PLAYER] Useless items: "bomb upgrades and passive items that do nothing bloat the game to the point where I just ignore item rooms" — [Steam thread](https://steamcommunity.com/app/250900/discussions/0/3122660456794928443)
- [DEV] McMillen agrees on two points: do-nothing items are bad ([Cubed3](https://www.cubed3.com/features/interviews/edmund-mcmillen-discusses-the-binding-of-isaac-repentance)), and leaving 700+ items without descriptions "simply doesn't work at all" ([GamesRadar](https://www.gamesradar.com/the-creator-of-one-of-the-most-popular-roguelikes-of-all-time-is-using-his-new-project-to-right-11-year-old-wrongs), seen in search extract only)

### Inferences
Lessons for guns and upgrades in a small top-down shooter:
1. Put common stat upgrades on a square-root curve; keep multipliers few, and let similar ones not stack.
2. Limit fire rate from normal upgrades (Isaac: 1.83x the start value) and let only special items pass it.
3. Give shot-changing upgrades a price in fire rate so they land around 1.1x to 1.8x DPS at base stats.
4. Control strong items through weight and pool before lowering their effect.
5. Set boss protection as a minimum fight length, and keep one way around it.
6. Remove endless loops completely; trim plain strength in small steps.
7. Buff the bottom as seriously as you nerf the top. In a small pool one useless item costs more than in a pool of hundreds.
8. Say in the game what each upgrade does.

### Gaps
- No win-rate or pick-rate data per item was found.
- TV Tropes' list of disliked items and Destructoid's interview refused access.
