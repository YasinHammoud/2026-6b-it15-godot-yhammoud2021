# Hades (2020) and Hades II: weapon and upgrade balancing

**How to read this file**
- **[DEV]** = official Supergiant patch notes or announcements, or a reported developer interview.
- **[DATA]** = wiki, datamined or fan-site numbers. Not official.
- **[OPINION]** = player or reviewer view.
- H1 = Hades (final version 1.38, February 2022). H2 = Hades II (early access from 6 May 2024, v1.0 on 25 September 2025, Post-Launch Patch 2 on 14 April 2026).
- **Most important limit:** Supergiant's patch notes almost never print numbers. They say "increased damage" or "slightly reduced". Official before/after numbers mostly do not exist. The few pairs below were rebuilt from older and newer guides and are marked as such.
- The Fandom wiki refused automated reading. H1 numbers come mainly from teemo.dev (cites the wiki, v1.38290) and gamerofpassion.com (says it read the v1.38 game files). The two agree on most values but may share a source, so this is not fully independent proof.
- H2 numbers are weaker. Fan sources conflict and often do not name a version.

## 1. How are the weapons balanced against each other when they differ in speed and range?

### Takeaway
Slow weapons get high damage per hit and fast weapons get low damage per hit. Percentage boons favour big hits and flat boons favour many hits, so each weapon has natural partners instead of one best upgrade. Specials get larger bonuses than attacks, and H2 adds time limits to flat effects so that fast weapons cannot abuse them.

### Cited Findings

**H1 base damage, v1.38290 [DATA]** — all from [teemo.dev weapon reference](https://teemo.dev/game-design/hades/systems/weapons-and-aspects-reference/)

| Weapon | Attack per hit | Special | Dash attack | Other |
|---|---|---|---|---|
| Sword | 20 / 25 / 30 combo | 50 area | 30 | |
| Spear | 25 / 30 / 30 combo | 25 out + 25 back | 20 | Charged spin 30 / 50 / 100 |
| Shield | 25 | 15, bounces | 25 | Charged rush 20–40, also blocks |
| Bow | 20–60 by charge, 70 with perfect timing | 9 arrows x 10 | 20–40 | Longest range |
| Fists | 15 x 5 | 30 x 2 | 25 | Shortest range |
| Rail (gun) | 10 per shot, 12 shots, 0.75 s reload | 60, radius 400 | 10 | Shot range 710 |
| Cast (all weapons) | 50 | | | |

- Spear thrust range is 430 units against 710 for the rail — [teemo.dev](https://teemo.dev/game-design/hades/systems/weapons-and-aspects-reference/)
- An older guide gives the same spear, fists and rail values — [mejoress guide](https://www.mejoress.com/hades-weapons-guide-infernal-arms/) (read through search results only). A different site lists other values (spear 20, bow 50) and names no source — [ntgame](https://ntgame.com/en/hades/weapons/). I trust the first set more.

**H1 god bonuses at Common rarity, attack against special against cast [DATA]** — [teemo.dev boon reference](https://teemo.dev/game-design/hades/systems/boons-and-gods-reference/)

| God | Attack | Special | Cast | Dash |
|---|---|---|---|---|
| Aphrodite | +50% | +80% | 90 | 20 |
| Poseidon | +30% | +70% | 60 | 35 |
| Athena | +40% | +60% | 85 | 10 |
| Demeter | +40% | +60% | 8 per 0.2 s | 15 |
| Artemis (also gives crit) | +20% | +40% | 70 | +50% on dash-strike |
| Zeus (flat lightning) | 10 | 30 | 60 | 10 |
| Dionysus (damage over time per stack) | 4 | 5 | 100 | 2 |
| Ares (delayed hit) | 50 | 60 | 20 per hit | 10 per hit |

- An older Steam guide (last updated October 2020) lists the same attack/special pairs, except Ares special at 70 — [Steam guide](https://steamcommunity.com/sharedfiles/filedetails/?id=1988497904)
- Bonuses only work on the base damage of their own target. The community damage guide's example: a first-hit bonus of 75% adds 37.5 damage to a 50-damage sword special but only 7.5 to a 10-damage rail shot [DATA] — [Hades damage guide](https://docs.google.com/document/d/1eWrbcMIPSAkFhfDHOtOKEmcYxGfHE5ctP2hBehXUEU4/export?format=pdf)
- Dionysus' effect is capped at 5 stacks, 4 damage per stack, every 0.5 s = 40 damage per second at Common. A fast weapon fills it sooner but cannot go above the cap [DATA] — [teemo.dev damage math](https://teemo.dev/game-design/hades/systems/damage-and-build-math/)
- Supergiant re-balanced the attack, special and cast bonuses of every god in one early access update (the High Speed Update, 2019) [DEV] — [official patch notes](https://www.supergiantgames.com/blog/hades-the-high-speed-update-patch-notes/)

**Weapon aspects in H1: power comes in 5 small steps [DATA]** — [teemo.dev](https://teemo.dev/game-design/hades/systems/weapons-and-aspects-reference/)
- Sword (Nemesis): +15% to +30% crit chance after a special
- Spear (Achilles): +50% to +150% on the next 4 attacks or casts after a rush
- Rail (Eris): +15% to +75% damage for 4 s after standing in your own special's blast
- Rail (Hestia): first shot after a reload deals 50 to 150
- Shield (Beowulf): +20% to +100% rush damage, but you take 10% more damage
- Spear (Guan Yu): much stronger moves, but -70% to -50% life and healing

**Hammer upgrades in H1 [DATA]** — [teemo.dev](https://teemo.dev/game-design/hades/systems/weapons-and-aspects-reference/)
- Big numbers come with a condition or a cost:
  - Bow Sniper Shot: +200%, only beyond 675 units
  - Bow Point-Blank Shot: +150%, only within 330 units
  - Bow Explosive Shot: +300%, but charging takes twice as long
  - Rail Spread Fire: 40 per blast, but 6 fewer rounds and range 320
  - Rail Hazard Bomb: +300%, but it can hurt you
  - Sword Cursed Slash: heals 2 per hit, but costs 60% of maximum life
- Armor upgrades scale with how weak the hit is: sword +300%, spear, shield and bow +400%, fists +900%

**H2 base damage [DATA, uncertain version]** — [source of a fan damage calculator, last changed 18 August 2026](https://danieljbuckley.github.io/hades2-calculator/index.html). The author marks only the blades and axe as checked against the wiki.

| Weapon | Attack | Special | Omega (charged) attack / special |
|---|---|---|---|
| Sister Blades (checked) | 20, 20, 10x5, 80 = 170 over 8 hits | 40 | 120 / 5 x 40 |
| Moonstone Axe (checked) | 40, 80, 160 = 280 over 3 hits | 30 | 45 x 11 / 200 |
| Staff (estimate) | 20 x 3 | 20 | 80 / 100 |
| Umbral Flames (estimate) | 10, about 5 per second | 20 | 25 / 2 x 30 |
| Argent Skull (estimate) | 70, limited ammo | 40 | 130 / 2 x 100 |
| Black Coat (estimate) | 35 | 45 | 200 / 160 |

**H2 god bonuses Common to Heroic, same calculator [DATA]** — [calculator](https://danieljbuckley.github.io/hades2-calculator/index.html)
- Attack: Hera 50/60/70/80%, Apollo 40/60/80/100%, Aphrodite 80/100/120/140% (close range only)
- Special: Hera 60/70/80/90%, Apollo 60/80/100/120%, Aphrodite 100/150/200/250% (close range only)
- Flat: Poseidon attack splash 20/25/30/35, special 25/30/35/40
- **Conflict:** other sites give different values, for example Apollo attack +30% at Common on [hades2.wiki](https://hades2.wiki/boons) (which says it tracks early access data). Use the pattern, not the exact number.

**H2 limits flat effects by time, not by hit [DATA]** — [calculator](https://danieljbuckley.github.io/hades2-calculator/index.html)
- Poseidon splash: at most once per 0.15 s, and 0.3 s on the fast Umbral Flames. A special rule for the fastest weapon.
- Hephaestus attack blast: always 400 damage. Rarity shortens the recharge (12/10/8/6 s) instead of raising damage.
- Hephaestus special blast: 500 damage, recharge 15/13/11/9 s.
- Zeus Blitz: strikes after the target has taken 120 damage, then 0.6 s pause. It counts damage, not hits.
- Hestia Scorch: burns down at 80 damage per second, so applying more than that only makes it last longer.

**Developer evidence that hit rate matters [DEV]**
- v1.0 of H2 made Poseidon's splash more reliable with strikes of varying speed and strength, and cut its rarity bonus to compensate — [v1.0 notes, 25 Sep 2025](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1811772772248733)
- H1 v1.0 raised the damage of two Ares boons and lowered their hit rate to compensate — [v1.0 notes, 17 Sep 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3819572206267800157)
- H2 patch 10 gave the Supay flames fewer but stronger projectiles — [2 Jul 2025](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1803527891710568)

### Inferences
Own arithmetic from the numbers above, H1:

| Upgrade | Rail shot (10) | Fist hit (15) | Bow perfect shot (70) |
|---|---|---|---|
| Flat +10 (Zeus) | +100% | +67% | +14% |
| +50% (Aphrodite) | +5 | +7.5 | +35 |

- So the same slot is balanced around two opposite upgrade types. A small team can copy the principle: every flat bonus needs either a per-second cap or a per-weapon value.
- Attack bonuses are about 50–70% of special bonuses (30/70 up to 50/80), probably because attacks are used far more often.
- A cap per second (recharge, stack limit, damage threshold) is the simplest protection when gun fire rates differ widely.

### Gaps
- No trustworthy attacks-per-second table was found for either game, so base DPS cannot be compared fairly. The H2 calculator's rates are the author's assumptions.
- No developer statement was found that explains the attack/special/cast ratios.

## 2. How do rarity, levels, prerequisites and duo/legendary conditions control power, and how do bonuses stack?

### Takeaway
Damage bonuses add up in one pool, so each extra bonus is worth less than the last. True multipliers (crits, a few duos) are rare and hard to get. Rarity roughly doubles a boon at most, and levels shrink quickly to a small fixed gain.

### Cited Findings

**Stacking in H1**
- Damage bonuses add: +50% +50% +50% = +150%. Damage reduction multiplies: 30% and 30% gives about 50%, not 60%. Crits multiply the finished hit by 3 [DATA] — [Hades damage guide](https://docs.google.com/document/d/1eWrbcMIPSAkFhfDHOtOKEmcYxGfHE5ctP2hBehXUEU4/export?format=pdf)
- Early versions multiplied bonuses. Example with +80%, +60%, +50% and +40%: x6.05 multiplied, x3.30 added [DATA] — [teemo.dev damage math](https://teemo.dev/game-design/hades/systems/damage-and-build-math/)
- Official support for part of this change: the High Speed Update made Power Shot damage bonuses additive instead of multiplicative [DEV] — [official patch notes](https://www.supergiantgames.com/blog/hades-the-high-speed-update-patch-notes/)
- The same notes also made damage reduction additive. The later community guide describes reduction as multiplicative, so this rule apparently changed again; I found no patch note for that — [official patch notes](https://www.supergiantgames.com/blog/hades-the-high-speed-update-patch-notes/)

**Stacking in H2**
- hit = (base + flat power) x (1 + sum of all % bonuses) x crit (x3) x reductions [DATA] — [calculator](https://danieljbuckley.github.io/hades2-calculator/index.html)
- Same rule in a guide updated November 2026: 70 base + 30 power with +100% = 200, and 600 on a crit. Some Ares effects double a hit, which with a crit gives x6 [DATA] — [Lee Reamsnyder guide](https://www.leereamsnyder.com/hades-2-build-guide)
- Boon effects with their own damage (splash, blast) ignore weapon % bonuses [DATA] — [calculator](https://danieljbuckley.github.io/hades2-calculator/index.html)
- One duo (Golden Rule) was deliberately changed to a multiplicative global bonus in Patch 4 [DEV] — [16 Jul 2024](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/6000566704284759128)

**Rarity in H1 [DATA]** — [teemo.dev boon reference](https://teemo.dev/game-design/hades/systems/boons-and-gods-reference/)

| | Common | Rare | Epic | Heroic |
|---|---|---|---|---|
| Normal boon | x1.0 | x1.3–1.5 | x1.8–2.0 | x2.3–2.5 |
| Boon that needs another boon | x1.0 | x1.3–1.5 | x2.0–2.5 | x2.5–2.7 |

- Heroic never drops directly. It needs a replacement offer on an Epic boon or one of a few special effects.

**Levels (Pom of Power) in H1 [DATA]**
- Most boons gain +40%, +28%, +19.6%, +13.7% of the base value, then +10% for every later level — [teemo.dev](https://teemo.dev/game-design/hades/systems/boons-and-gods-reference/)
- Weak-looking boons get faster growth: some start at +60% or +80% per level — [teemo.dev](https://teemo.dev/game-design/hades/systems/boons-and-gods-reference/)
- Example, Tempest Flourish: 70, 98, 118, 132, 142, 149% for levels 1–6 — [teemo.dev damage math](https://teemo.dev/game-design/hades/systems/damage-and-build-math/)
- Zeus' Lightning Strike: 10, 14, 17, 19, 20 for levels 1–5 — [gamerofpassion](https://gamerofpassion.com/hades-boons/)
- Rarity only multiplies the first level, and levelling never changes rarity. Duo, legendary, Hermes and Chaos boons cannot be levelled — [teemo.dev](https://teemo.dev/game-design/hades/systems/boons-and-gods-reference/)

**Levels in H2**
- Most boons gain little from extra levels. Zeus' Blitz and Poseidon's waves gain most because they have flat bonuses [DATA/OPINION] — [Lee Reamsnyder guide](https://www.leereamsnyder.com/hades-2-build-guide)

**Duo and legendary boons**
- H1 has 126 standard, 28 duo and 12 legendary boons [DATA] — [teemo.dev](https://teemo.dev/game-design/hades/)
- Duos need specific slots from both gods. Example: Merciful End needs an attack or special boon from Athena and from Ares. Offer chance is 12%, only when you qualify [DATA] — [gamerofpassion](https://gamerofpassion.com/hades-boons/)
- Examples of legendary conditions: Artemis' Fully Loaded needs two of three named boons [DATA] — [Fextralife](https://hades.wiki.fextralife.com/Boons)
- H2: the calculator lists 36 duos and 7 legendaries with fixed values. It simplifies the conditions to one boon from each god for a duo [DATA] — [calculator](https://danieljbuckley.github.io/hades2-calculator/index.html)
- Supergiant raised the conditions of three H1 boons so they would not appear so early in a run [DEV] — [Patch 042, 17 Mar 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3893864668628715652)
- When every god pair got a duo, Supergiant slightly cut the base duo chance because there were many more of them [DEV] — [Blood Price notes, 23 Jun 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3384966595888900267)

**Arcana cards (H2), early access May 2024 values [DATA, outdated]** — [Shacknews](https://www.shacknews.com/article/139815/hades-2-arcana-cards-list-how-to-unlock)
- Each card costs 0–6 Grasp from a limited budget. The base budget is 30 — [vow guide](https://www.ofzenandcomputing.com/all-vows-in-hades-2-guide/)
- Examples: Furies, 2 Grasp, +20% damage to foes in your cast circle. Origination, 3 Grasp, +25% to foes with two curses. Huntress, 3 Grasp, +30% attack and special while magick is not full. Strength, 5 Grasp, +30% damage and -30% damage taken at 30% life or less. Eternity, 4 Grasp, one extra life.
- Zero-cost cards unlock through a layout condition instead. The April 2026 state may differ, because several costs were rearranged [DEV] — [Patch 3, 26 Jun 2024](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/5842939267306502875)
- All cards together can give up to +100% global damage [DATA] — [Lee Reamsnyder guide](https://www.leereamsnyder.com/hades-2-build-guide)

### Inferences
- Rare is worth roughly one level: x1.3–1.5 against +40%. Epic is worth about three to four levels (100% + 40 + 28 + 20 = 188%).
- With additive stacking, a sixth +50% bonus (from +250% to +300%) raises total damage by only 14%. The pool limits itself without a hard cap.
- Crit, "damage twice" effects and extra hits are outside the pool. These are the values to test most carefully.

### Gaps
- No verified rarity multipliers or level formula for H2.
- Current Arcana values (2026) could not be confirmed.

## 3. How does the game steer random offers, and how many upgrades does a run give?

### Takeaway
Offers are random only inside strict limits: at most four main gods per run, a preview of the reward on each door, a good first reward, and a keepsake that lets the player choose one god. A full H1 run gives two hammers and roughly 20 run upgrades (own estimate).

### Cited Findings

**Offer chances, H1 v1.38 [DATA]** — [teemo.dev](https://teemo.dev/game-design/hades/systems/boons-and-gods-reference/) and [gamerofpassion](https://gamerofpassion.com/hades-boons/) agree

| Offer | Rare | Epic | Duo/Legendary |
|---|---|---|---|
| Normal god boon | 10% | 5% | 12% if you qualify |
| Hermes | 6% | 3% | 1% |
| Mini-boss or challenge gate | 90% (100% in Tartarus mini-boss rooms) | 25% | 10% |

- The last row comes only from [gamerofpassion](https://gamerofpassion.com/hades-boons/)
- Permanent upgrades add up to +40% Rare and either +20% Epic or +10% duo/legendary — [teemo.dev](https://teemo.dev/game-design/hades/systems/boons-and-gods-reference/)
- God keepsake: +10/15/20% Rare, +10% Epic, +10% duo/legendary for that god, and the next boon door is guaranteed to be that god — [teemo.dev](https://teemo.dev/game-design/hades/systems/boons-and-gods-reference/), [door rules](https://teemo.dev/game-design/hades/systems/chamber-reward-routing-and-door/)

**Limits and guarantees, H1 [DATA]**
- At most 4 main gods per run; a fifth only through a keepsake. Three choices per offer — [gamerofpassion](https://gamerofpassion.com/hades-boons/)
- Exchange offers (replace the boon in a filled slot): 10% chance — [gamerofpassion](https://gamerofpassion.com/hades-boons/). They raise rarity by one step and keep the level — [teemo.dev](https://teemo.dev/game-design/hades/systems/boons-and-gods-reference/)
- The first room always gives a hammer or a god boon — [teemo.dev rooms](https://teemo.dev/game-design/hades/systems/rooms-rewards-and-heat-reference/)
- At most 2 hammers per run: one from the first two regions, the second usually in Elysium. If you only had one, the last region can offer another. At most 2 Hermes boons — [teemo.dev rooms](https://teemo.dev/game-design/hades/systems/rooms-rewards-and-heat-reference/)
- The game steers the share of permanent-currency doors towards a target (45% in region 1, 40% in region 2, 33% in region 3). If recent results drift away, it corrects them. Later regions therefore give more run upgrades — [teemo.dev rooms](https://teemo.dev/game-design/hades/systems/rooms-rewards-and-heat-reference/)
- Reward rooms per region: 13, 8, 10 and 5 — [teemo.dev rooms](https://teemo.dev/game-design/hades/systems/rooms-rewards-and-heat-reference/)
- Shop prices: boon 150, hammer 200, level-up 100 Obols — [teemo.dev rooms](https://teemo.dev/game-design/hades/systems/rooms-rewards-and-heat-reference/)

**H2**
- After boons from four different gods, no new main gods appear. Chaos, Hermes, Selene, Artemis, Athena and Dionysus do not count [DATA] — [Lee Reamsnyder guide](https://www.leereamsnyder.com/hades-2-build-guide)
- Patch 2 allowed one more god per night "as in the previous game" and made one more boon or major reward likely in the first region [DEV] — [4 Jun 2024](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/5742731639349105637)
- Patch 3 raised the minimum number of boons after region 1 and made many duos and some legendaries more frequent [DEV] — [26 Jun 2024](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/5842939267306502875)
- A max-rank card raises the Epic chance from 1 in 20 to 1 in 5 [DATA] — [Lee Reamsnyder guide](https://www.leereamsnyder.com/hades-2-build-guide)
- A search result from the H2 wiki table shows the same base odds as H1: Rare 10%, Epic 5%, Duo 12%, Legendary 10% [DATA, not opened directly] — [Hades Wiki](https://hades.fandom.com/wiki/Boons/Hades_II)

**Developer changes to offers, H1 [DEV]**
- Exchange offers and Call boons were made rarer — [Patch 039, 28 Jan 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2597949245066272359)

### Inferences
- Estimate for one full H1 run: (12 x 0.55) + (7 x 0.60) + (9 x 0.67) + 5 = about 22 run-only rewards, bosses not counted. This includes boons, hammers, level-ups, hearts and money, before shop purchases.
- The four-god limit does more for build quality than rarity does: it makes prerequisites and duos reachable.

### Gaps
- No official or measured number of boons per run. One fan page says about 10 boons in a 30-minute run without a source — [game-mechanics](https://saschb2b.github.io/game-mechanics/games/hades/boons-and-gods).
- The exact weights between boon, hammer, level-up and heart doors are unknown.

## 4. How do enemy and boss HP scale, how long do fights take, and what do Heat and Fear add?

### Takeaway
In H1, normal enemies grow about 4 to 5 times from region 1 to 3, and boss HP grows from about 4,400 to 34,000. The difficulty systems add mostly damage, speed, numbers and new boss moves; extra enemy health is only +30% at most in both games.

### Cited Findings

**H1 normal enemies, v1.38290 [DATA]** — [teemo.dev enemies](https://teemo.dev/game-design/hades/systems/enemies-and-bosses-reference/)

| Region | Examples: health (elite armor on top) |
|---|---|
| 1 Tartarus | Numbskull 30 (50), Witch 80 (120), Thug 160 (480), Lout 210 (310) |
| 2 Asphodel | Gorgon 150 (280), Bloodless 310 (250), Bone-Raker 400 (325), Skull-Crusher 420 (1,200) |
| 3 Elysium | Strongbow 450 (350), Greatshield 650 (550), Brightsword 700 (400), Longspear 850 (500) |
| 4 Styx | Snakestone 850 (650), Satyr 1,300 (1,100), Gigantic Vermin 1,600 (1,400) |

**H1 bosses [DATA]** — [teemo.dev](https://teemo.dev/game-design/hades/systems/enemies-and-bosses-reference/) and [gamerofpassion](https://gamerofpassion.com/hades-bosses/) agree

| Boss | HP | With Extreme Measures |
|---|---|---|
| Megaera / Alecto / Tisiphone | 4,400 / 4,600 / 5,200 | 4,800 / 4,900 / 5,600 |
| Bone Hydra | 6,000 plus side heads (820 each) | same HP |
| Theseus + Asterius | 9,000 + 14,000 = 23,000 | 12,000 + 16,000 |
| Hades | 2 x 17,000 = 34,000 | 3 x 22,000 (61,600 effective) |

- Megaera has short invulnerability at 75%, 50% and 25% health, so strong builds cannot skip her phases — [teemo.dev](https://teemo.dev/game-design/hades/systems/enemies-and-bosses-reference/)
- Supergiant treats these limits as intended: it fixed cases where boss damage limits between phases could be bypassed [DEV] — [Patch 043, 24 Mar 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2698159409992734118)

**H2 bosses, build 23661331, data of 6 Dec 2026 [DATA]** — [justgameguides](https://justgameguides.com/game/hades-II/enemies)
- Underworld route: Hecate 6,050, Scylla 7,750, Cerberus 21,500, Chronos 20,000
- Chronos refills his health once, so about 40,000 in total [DATA] — [Game Vault wiki](https://hades-2.game-vault.net/wiki/Category:Guardian) (read through search results only)
- Surface route: Polyphemus 8,400, Eris 16,000, Heracles 34,000 and Prometheus 33,000, Typhon 65,000
- Normal enemies, examples: Erebus 60–290, Oceanus 65–615, Fields 125–890, Tartarus 225–1,000, Olympus 590–1,450, Summit 250–2,800
- Cerberus has 31,500 in his harder "Unrivaled" version — [Rogue Ranker](https://rogueranker.com/cerberus-hades-2/) (search result)

**Time**
- A successful H1 run takes about 30 minutes according to a reviewer [OPINION] — [Kotaku](https://kotaku.com/hades-ii-the-kotaku-review-2000628064); 20 to 40 minutes on [teemo.dev](https://teemo.dev/game-design/hades/)
- The optional region timer is 9, 7 or 5 minutes in both games [DATA] — H1: [gamerofpassion](https://gamerofpassion.com/hades-pact-of-punishment/); H2: [justgameguides](https://justgameguides.com/game/hades-II/vows)
- One player poll puts the first clear at about 20–40 runs [OPINION] — [Reddit poll copy](https://lr.eu.psf.lt/r/HadesTheGame/comments/jx0cds/data_chart_how_many_runs_did_it_take_to_clear_the) (search result)

**H1 Pact of Punishment, max 63 Heat, v1.38 [DATA]** — [gamerofpassion](https://gamerofpassion.com/hades-pact-of-punishment/)

| Condition | Effect per rank | Heat per rank |
|---|---|---|
| Hard Labor (5 ranks) | +20% enemy damage | 1 |
| Calisthenics (2) | +15% enemy health | 1 |
| Jury Summons (3) | +20% enemies | 1 |
| Forced Overtime (2) | +20% enemy speed | 3 |
| Extreme Measures (4) | new boss moves, one region per rank | 1, 2, 3, 4 |
| Benefits Package (2) | special perks for armored enemies | 2, 3 |
| Lasting Consequences (4) | -25% healing | 1 |
| Approval Process (2) | one fewer choice in offers | 2, 3 |
| Tight Deadline (3) | 9, 7, 5 minutes per region | 1, 2, 3 |

**H2 Oath of the Unseen, max 67 Fear, build of Dec 2026 [DATA]** — [justgameguides](https://justgameguides.com/game/hades-II/vows)
- Pain: enemy damage +20/60/100% for 1, 2, 2 Fear (the middle value from [this guide](https://www.ofzenandcomputing.com/all-vows-in-hades-2-guide/))
- Grit: enemy health +10/20/30% for 1 Fear each
- Frenzy: enemy speed +20/40% for 3 Fear each
- Rivals: harder boss versions, 2, 3, 3, 4 Fear
- Hordes: +20/40/60% more enemies; Void: less Grasp for cards (18/12/6/0) — [guide](https://www.ofzenandcomputing.com/all-vows-in-hades-2-guide/)
- Changed by Supergiant: penalties from two vows are now added instead of multiplied [DEV] — [Patch 4](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/6000566704284759128)

**Easier option**
- H1 God Mode: 20% less damage taken, +2% per death, up to 80% [DATA] — [Inverse](https://inverse.com/gaming/hades-god-mode-interview), cap from [teemo.dev](https://teemo.dev/game-design/hades/)
- Kasavin: the team did not want weaker enemies; they made the player a little tougher instead [DEV] — [Inverse](https://inverse.com/gaming/hades-god-mode-interview)

### Inferences
- H1 boss HP in ratio to the first boss: 1 / 1.4 / 5.2 / 7.7. The jump comes in region 3, when the player usually has a working build and a second hammer.
- If a boss fight should last 60 s, Megaera needs about 73 damage per second and Hades about 570. That is about 8 times more player damage within one run (own arithmetic, not a measured time).
- Price per rank shows what the designers see as hard: speed costs 3 points, health and damage cost 1.

### Gaps
- No measured fight lengths were found, for rooms or bosses.
- Charon's end threshold differs between the two H1 sources (11% against 20%).
- One page ([brokenbuilds](https://brokenbuilds.gg/hades-ii/guides/fear)) gives every vow three ranks at 1 Fear each. It contradicts the others and should be ignored.

## 5. What did the patch notes change most often, why, and what did Supergiant say about balancing?

### Takeaway
Supergiant changes many things in small steps, roughly as many buffs as nerfs, and corrects itself within days. Too-strong ideas are often moved or reworked instead of simply reduced. The reason given is mostly general: player feedback, voluntary gameplay data, and interesting choices.

### Cited Findings

**How often (own count of words in the official Steam notes)**

| Game and period | "increased" | "reduced" | "reworked" |
|---|---|---|---|
| H1, Dec 2019 – Dec 2020 | 160 | 155 | 9 |
| H2, May 2024 – Apr 2026 | 179 | 215 | 66 |

- Source: all posts in the [Steam news feed for H1](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=1145360&count=300&maxlength=0&feeds=steam_community_announcements) and [for H2](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=1145350&count=300&maxlength=0&feeds=steam_community_announcements)
- The count includes non-balance lines (prices, visual effects) and weaker enemies, so "reduced" is not the same as "player nerf". H1 patches before December 2019 are not in the feed.
- H1 v1.0 alone: 37 "increased", 28 "reduced". H2 v1.0: 36 and 35.

**Typical H1 changes [DEV]**
- **Fast rollback:** the Long Winter Update (21 Jan 2020) raised shop prices and cut the Nemesis sword's crit chance. One day later both were taken back after feedback — [21 Jan](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3690071589859860255), [22 Jan](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2597949245045033847)
- **Growth instead of base value:** many changes touch only how a boon grows with rarity or levels — [Patch 042](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3893864668628715652), [v1.0](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3819572206267800157)
- **Trading one value for another:** Deadly Strike got less crit chance and more damage — [21 Jan 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3690071589859860255)
- **Repeated nerfs of one combo:** Merciful End was reduced in January 2020 and again in v1.0, and its conditions were adjusted — [21 Jan 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3690071589859860255), [v1.0](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3819572206267800157)
- **Weapon buff, then a small correction:** the bow was buffed in v1.0, then its special was cut on 13 October 2020, with the Chiron aspect and one hammer raised to offset it — [13 Oct 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3853351107568483328)

**Before/after numbers, H1 (rebuilt).** Old values: [RPG Site guide](https://www.rpgsite.net/feature/10254-hades-infernal-arms-weapon-aspects-guide-every-weapon-aspect-and-upgrade-unlock). Final values: [teemo.dev](https://teemo.dev/game-design/hades/systems/weapons-and-aspects-reference/). The official notes confirm only the direction.

| Aspect | Before | After | Patch that fits |
|---|---|---|---|
| Rail, Eris | +12–60% | +15–75% damage | [v1.0](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3819572206267800157); [1 Dec 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3856733252025299436) then shortened its duration |
| Fists, Talos | +8–40% | +10–50% | [13 Oct 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3853351107568483328) |
| Bow, Zagreus | +2–10% | +3–15% crit | [1 Dec 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3856733252025299436) |
| Bow, Chiron | 3–7 | 4–8 arrows | [13 Oct 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3853351107568483328) |
| Shield, Zagreus | 5–10% less damage taken | +3–15 base damage | [2 Jul 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3444639924520454354) (rework) |

**Typical H2 changes [DEV]**
- Patch 2 (weapons): attacks and charged moves faster, many conditions relaxed, Momus and Eos aspects reworked. Several hammers that boosted one move were replaced by ones that boost all attacks — [4 Jun 2024](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/5742731639349105637)
- Patch 3 (boons): many boons got more from level-ups, and more than ten were cut and replaced — [26 Jun 2024](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/5842939267306502875)
- Weak weapons were reworked several times. The Umbral Flames were changed in Patch 2 and revamped in June 2025, then adjusted in Patches 10 and 11 and v1.0 — [Unseen Update](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1802354289729251), [Patch 11](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1806064758583505)
- New content was released strong and then trimmed. The Supay flames lost Rush bonus damage in two patches in a row — [Patch 10](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1803527891710568), [Patch 11](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1806064758583505)
- An uncapped bonus had to be capped: Plasma can no longer give more than +100% move and strike speed, because higher values caused various issues — [Patch 11](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1806064758583505)
- After release, mostly buffs: Post-Launch Patch 1 has 15 "increased" and 6 "reduced" — [31 Oct 2025](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1815034432912036)

**What Supergiant said [DEV]**
- They love making balance changes and always look for ways to make choices as interesting as possible. They waited for feedback and data before the first H2 balance patch — [13 May 2024](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/5768625435410806143)
- They collect anonymous gameplay data that players volunteer — [13 May 2024](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/5768625435410806143)
- Every community-inspired change gets a megaphone icon in the notes — [Patch 2](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/5742731639349105637)
- Kasavin (December 2025): popular boons were not simply nerfed; their idea moved elsewhere. Smithy Sprint (sprint 1 s, pay 10 magick, explosion) became a simpler boon with a recharge, and the old idea went to the Black Coat's Nyx aspect — [Shazoo summary of the PC Gamer interview](https://shazoo.ru/2025/12/16/176951/razrabotciki-hades-2-rasskazali-kak-nerfiat-sposobnosti-bez-ubiistva-bildov)
- The replacement of Smithy Sprint is confirmed in the [Olympic Update notes](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/6212244583172695508)
- Kasavin also said some truly powerful combinations should stay possible because they lead to memorable breakthrough runs — reported from [GamesRadar](https://www.gamesradar.com/games/hades/hades-2-lead-says-the-best-boons-from-early-access-werent-killed-just-reskinned-we-think-its-important-not-to-be-too-precious-about-these-things/) (search excerpt; the page text was cut off)
- Amir Rao said H1 reached even clear rates with all weapons — [PC Gamer](https://www.pcgamer.com/a-journey-through-early-access-helped-make-hades-a-masterpiece) (search excerpt; no numbers given)
- Rao said in 2024 he was a little worried about the Hephaestus boons in H2 — [VideoGamer, citing Game Informer](https://www.videogamer.com/news/hades-2-devs-are-worried-about-hephaestus-boons-expect-a-nerf-soon) (search excerpt; the page no longer opens)

### Inferences
- Useful rhythm for a small team: change many values a little, wait a few days, undo what players clearly dislike.
- Equal clear rate per weapon is a better goal than equal DPS. The goal is reported for H1, but only as one sentence.

### Gaps
- Official before/after numbers: not published for either game.
- Reasons for single changes are almost never given beyond "to compensate" or community feedback.
- No GDC talk about balance was found. The Noclip series ([Developing Hell](https://80.lv/articles/full-hades-documentary-from-noclip-is-now-available), six parts; a sequel about H2 started in [September 2026](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1844751498225060)) exists only as video. I found no transcript, so nothing here is quoted from it.

## 6. What do players praise and criticise about balance?

### Takeaway
H1 is liked for making every weapon playable, with a few aspects seen as too strong or too weak. H2 is praised for depth, and criticised in early access for situational boons, magick costs and tanky enemies. All of this is opinion from small samples.

### Cited Findings

**H1 [OPINION]**
- Players in one tier-list thread see the Zeus shield and Arthur sword as very strong, and call Guan Yu's spear the one badly balanced aspect because of its health penalty — [Steam thread](https://steamcommunity.com/app/1145360/discussions/0/3805029995431919284)
- One player argues that balance at 15 Heat or lower matters more for most people than results at extreme Heat — [same thread](https://steamcommunity.com/app/1145360/discussions/0/3805029995431919284)
- Finding one specific legendary boon can take many hours — [Steam thread](https://steamcommunity.com/app/1145360/discussions/0/3194739612553386561)

**H2 early access [OPINION]**
- May 2024: the Momus staff was called absurdly strong. It added 20 or more flat damage to a special with 10 base damage. Others named the Pan blades as even stronger — [Steam thread](https://steamcommunity.com/app/1145350/discussions/0/4358998952356375920)
- May 2024: enemies feel spongy when the build is weak — [Steam thread](https://steamcommunity.com/app/1145350/discussions/2/5796774472377300574)
- February 2025: new bosses (Typhon, Eris) called too tanky, while others blamed weak builds — [Steam thread](https://steamcommunity.com/app/1145350/discussions/0/599645206077247079)
- Players accepted the first larger nerf surprisingly well — [PC Gamer headline, 4 Jun 2024](https://www.pcgamer.com/games/roguelike/hades-2s-latest-patch-drops-the-nerf-hammer-on-everyones-favorite-overpowered-build-but-players-are-surprisingly-cool-with-it) (article text was cut off)

**H2 v1.0 [OPINION]**
- Kotaku lists uneven weapon movesets as a negative and finds the slow axe risky in later regions — [Kotaku](https://kotaku.com/hades-ii-the-kotaku-review-2000628064)
- October 2025: several players find it easier than H1, one finds it harder — [Steam thread](https://steamcommunity.com/app/1145350/discussions/0/600767061860353731)
- An experienced player cleared 62 Fear on both routes with every aspect, and says the right boon matters more than a rare one — [Lee Reamsnyder guide](https://www.leereamsnyder.com/hades-2-build-guide)

### Inferences
- The Momus case shows the flat-damage problem clearly: +20 on a base of 10 is +200% before any percentage bonus is applied.
- "Spongy" complaints are about weak builds. A minimum number of damage upgrades early in the run (as in H2 Patches 2 and 3) addresses this better than lower enemy HP.

### Gaps
- No representative survey exists. Reddit could not be read directly.
- Little usable player discussion about the state after April 2026 was found.
