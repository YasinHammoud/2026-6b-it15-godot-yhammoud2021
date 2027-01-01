# General methods for balancing weapons and upgrades in roguelites

Labels: **[DEV]** = developer statement (first-hand, or quoted by press). **[DATA]** = measured numbers or documented game values. **[OPINION]** = designer-teacher, critic or press view. Anything under "Inferences" is this researcher's own reasoning, not sourced fact.

Reading note: most pages were read through an extraction tool that quotes and paraphrases. Schreiber's Level 3 article was also checked against its raw text. Items marked "(search extract only)" come from a search result because the page itself was blocked or cut off; treat their wording as unconfirmed.

## Which methods do developers use, and what are their limits?

### Takeaway
The best supported workflow is layered: a cost curve or time-to-kill target for the first numbers, playtests for feel, and run data or bots to find outliers. No source treats one method as sufficient, and Slay the Spire's developers say even their large data set was read with judgment.

### Cited Findings

**Power budget / cost curve**
- [OPINION, designer-teacher] Add up an object's costs and its benefits and make them equal. If benefits exceed costs it is "above the curve"; fix it by adding cost or removing benefit. — [Schreiber, Game Balance Concepts Level 3](https://gamebalanceconcepts.wordpress.com/2010/07/21/level-3-transitive-mechanics-and-cost-curves/)
- [OPINION] Build it up: price items that do one thing first, then combinations. A combined effect may be worth more than, less than or exactly the sum of its parts, depending on the game. — [Schreiber, Level 3](https://gamebalanceconcepts.wordpress.com/2010/07/21/level-3-transitive-mechanics-and-cost-curves/)
- [OPINION] For weapons, Schreiber's exercise uses damage per second (damage x shots per second) as the central resource, and relates accuracy, range and special abilities to it. He admits that things like accuracy need "fudged" numbers. — [Schreiber, Level 3](https://gamebalanceconcepts.wordpress.com/2010/07/21/level-3-transitive-mechanics-and-cost-curves/)
- [OPINION] When thorough testing is impossible, err on the weak side: a weak object is only ruined itself, while "a sufficiently overpowered object ruins the balance of the entire game." — [Schreiber, Level 3](https://gamebalanceconcepts.wordpress.com/2010/07/21/level-3-transitive-mechanics-and-cost-curves/)

**Time-to-kill target adjusted for risk (strongest example for weapons)**
- [DEV] Dead Cells used an internal "two second combat rule". Sébastien Bénard: "When we decided on this two second rule it helped balance every weapon." — [PlayStation LifeStyle, quoting a Gamasutra stream](https://www.playstationlifestyle.net/2018/08/17/dead-cells-weapons-were-balanced-by-a-2-second-rule)
- [DEV] The target moves with risk: about 2 seconds for a normal sword, about 4 for the safe bow, about 1 for a risky close-range weapon. — [PlayStation LifeStyle](https://www.playstationlifestyle.net/2018/08/17/dead-cells-weapons-were-balanced-by-a-2-second-rule)
- [DEV] Reason given: a level can mean killing 50 to 70 enemies, and with permadeath longer fights would be more frustrating. — [PlayStation LifeStyle](https://www.playstationlifestyle.net/2018/08/17/dead-cells-weapons-were-balanced-by-a-2-second-rule)
- [DEV] Limit: kill time alone missed how players used bows. Unlimited ammo let them stay far away and keep firing. The first ammo fix overcorrected and left bows "a little too inefficient against the game's bosses", so a second fix followed. — [Game Developer](https://gamedeveloper.com/design/how-watching-people-play-i-dead-cells-i-incorrectly-influenced-its-designers)

**Pick-rate and win-rate data (Slay the Spire)**
- [DEV] The two most important metrics were how often a card is picked when offered and how often it is in a winning deck. Too low a pick rate means it is "basically not a card in our game at that point"; too high a win rate signals overpowered. — [Game Developer](https://gamedeveloper.com/design/how-i-slay-the-spire-i-s-devs-use-data-to-balance-their-roguelike-deck-builder)
- [DEV] Limit: "The numbers are really useful but they're not telling us how things feel." The team looked for patterns and judged intuitively instead of applying a formula. — [Game Developer](https://gamedeveloper.com/design/how-i-slay-the-spire-i-s-devs-use-data-to-balance-their-roguelike-deck-builder)
- [DEV, via third-party talk summary] Survivorship trap: the card Madness looked very strong because players usually got it late, in runs that were already going well. Two "super playtesters" also skewed the averages. — [Podwise summary of the GDC 2019 talk](https://podwise.ai/episodes/1459444)
- [DEV] Early Access gave more data in one hour than the whole prototype phase, and weekly patches made mistakes cheap to reverse. — [Game Developer](https://gamedeveloper.com/design/how-i-slay-the-spire-i-s-devs-use-data-to-balance-their-roguelike-deck-builder)
- [DEV] For Slay the Spire 2, changes come from "a mix of player feedback, collected metrics, and our own design philosophies." — [GosuGamers, quoting Mega Crit](https://www.gosugamers.net/entertainment/news/78157-slay-the-spire-ii-devs-tell-players-balance-changes-aren-t-final-after-game-gets-review-bombed)
- [OPINION] Metrics show what happened, not why. They suit local tuning, not finding a fundamentally better design. Decide the question before collecting. — [Schreiber, Level 8](https://gamebalanceconcepts.wordpress.com/2010/08/25/level-8-metrics-and-statistics/)

**Bots and simulation (small-team examples)**
- [DATA, one small developer] A simple greedy bot played 120 seeded runs per change (6 decks x 20 seeds) in about 2.5 minutes. Average ante reached: 4.11 at baseline, 3.31 with one hand fewer, 3.98 with targets 20% higher, 4.26 with one extra discard. — [Godot Forum post](https://forum.godotengine.org/t/tuning-a-card-roguelike-with-a-bot-120-seeded-runs-per-change-and-the-number-that-mattered-most/146538)
- [DATA] The most useful output was where runs ended: 55 of 118 losses were at ante 4, a clear wall. — [Godot Forum post](https://forum.godotengine.org/t/tuning-a-card-roguelike-with-a-bot-120-seeded-runs-per-change-and-the-number-that-mattered-most/146538)
- [DEV] Limits stated by the author: the bot plays worse than a planning human, and it answers "easier or harder, and where", not whether it is fun. — [Godot Forum post](https://forum.godotengine.org/t/tuning-a-card-roguelike-with-a-bot-120-seeded-runs-per-change-and-the-number-that-mattered-most/146538)
- [DEV] A solo developer tuned towards a champion rate of about one third for a strong team, and also tracked the stage where runs failed, because equal win rates can hide different difficulty shapes. — [Solo Dev Stack](https://solodevstack.com/blog/balancing-a-roguelike-with-a-bot-that-plays-1000-games)

**Feel and expert feedback**
- [DEV] Balatro was tuned by feel ("it's better to just do it by feel"): when testers or the community notice something clearly wrong, it is patched and reassessed. Most fixes are "changing a number (cost, rarity, chip bonus, mult bonus, etc)". — [Rogueliker interview](https://rogueliker.com/balatro-interview/)
- [DEV] "A single well-reasoned post is a lot more useful than lots of players saying 'nerf this'." (Giovannetti) — [Game Developer](https://gamedeveloper.com/design/how-i-slay-the-spire-i-s-devs-use-data-to-balance-their-roguelike-deck-builder)

### Inferences
- For a team without thousands of players, pick rate is useful sooner than win rate: every offer produces a data point, but each run produces only one win or loss.
- Statistical warning (own calculation): at a true win rate near one third, 120 runs still have about +/- 8 percentage points of 95% uncertainty, and 30 runs about +/- 17. Small win-rate differences between items are noise. Neither bot author reports uncertainty.
- Bots that cannot dodge like a human are weak evidence for an action game. They suit damage output, kill times and economy better than overall difficulty.
- Compare an item's win rate only with runs that reached the same floor, to avoid the Madness trap.

### Gaps
- The GDC talk video/slides were not read; no numeric pick-rate or win-rate thresholds were found. Do not quote any.
- No first-party evidence was found of a commercial action roguelite balancing with bots.

## How are stacking, diminishing returns, caps, on-hit effects and chain reactions handled?

### Takeaway
Risk of Rain 2 is the clearest documented model: linear stacking for ordinary stats, hyperbolic stacking for chances that must never reach 100%, and a proc coefficient per attack so that fast weapons do not automatically win with on-hit effects.

### Cited Findings

The Risk of Rain 2 values below are from the community-run wiki, documenting game behaviour. They are not developer explanations.

- [DATA] Linear: `1 + a*x`. Soldier's Syringe gives +15% attack speed per stack, so +150% at 10. — [RoR2 Wiki, Item Stacking](https://riskofrain2.wiki.gg/wiki/Item_Stacking)
- [DATA] Hyperbolic: `1 - 1/(1 + a*x)`. Tougher Times (a = 0.15) gives 60% block at 10 stacks and never reaches 100%. The wiki's reason: linear stacking would lead to permanent invulnerability or permanent stun. — [RoR2 Wiki, Item Stacking](https://riskofrain2.wiki.gg/wiki/Item_Stacking)
- [DATA] Exponential, with a matching price: each Shaped Glass doubles damage and halves health. — [RoR2 Wiki, Item Stacking](https://riskofrain2.wiki.gg/wiki/Item_Stacking)
- [DATA] The proc coefficient multiplies an item's effect, trigger chance, duration or a combination. — [RoR2 Wiki, Proc Coefficient](https://riskofrain2.wiki.gg/wiki/Proc_Coefficient)
- [DATA] Example: the fast Auto-Nailgun has 0.6, so a 10% bleed chance becomes 6%. The slow Supercharged Railgun has 3.0. Guaranteed bleed takes 17 daggers on the nailgun and 4 on the railgun. — [RoR2 Wiki, Proc Coefficient](https://riskofrain2.wiki.gg/wiki/Proc_Coefficient)
- [DATA] It is not a strict "fast = low" rule: Commando's rapid Double Tap is 1.0. — [RoR2 Wiki, Proc Coefficient](https://riskofrain2.wiki.gg/wiki/Proc_Coefficient)
- [DATA] Chain control: damage over time (bleed, burn) and several item effects have coefficient 0, so they never trigger anything else. — [RoR2 Wiki, Proc Coefficient](https://riskofrain2.wiki.gg/wiki/Proc_Coefficient)
- [DEV] In patch 1.2.4 Squid Polyp went from base damage 20 to 4, damage coefficient 1 to 5 and proc coefficient 1 to 0.1. That keeps direct damage (20 x 1 = 4 x 5) and cuts on-hit effects. The notes say the aim was to lower a specific risk "without completely removing it". — [RoR2 Wiki, patch 1.2.4 notes](https://riskofrain2.wiki.gg/wiki/PC_Patch_v1.2.4)
- [DEV] In the same patch the developers explain that Defense Nucleus proved too strong, so they changed its trigger, then forgot to compensate and had to buff what it spawns. — [RoR2 Wiki, patch 1.2.4 notes](https://riskofrain2.wiki.gg/wiki/PC_Patch_v1.2.4)
- [DEV] Captain was limited to 2 active beacons, a count cap that "keeps the power of the item under control". — [RoR2 Wiki, patch 1.2.4 notes](https://riskofrain2.wiki.gg/wiki/PC_Patch_v1.2.4)
- [DEV, search extract only] A patch note called Ben's Raincoat "a very binary item, resulting in unsatisfying stacking behavior". — [SteamDB, RoR2 patch 1.2.3](https://steamdb.info/patchnotes/8537997)
- [DATA] Rogue Legacy 2 cut the maximum stacks of Boxer's Combo from 100 to 20 (no reason stated). — [Cellar Door Games v0.4.1 notes](https://www.cellardoorgames.com/roguelegacy2-patch/v041)
- [OPINION, community wiki, search extract only] Additive bonuses are not truly "diminishing": each adds the same absolute amount but a smaller relative one. Warframe's wiki prefers "opportunity cost". — [Warframe Wiki](https://wiki.warframe.com/w/Multiplicative_Stacking)

### Inferences
- Own arithmetic: four +25% bonuses give x2.00 if added and x2.44 if multiplied; eight give x3.00 versus x5.96. The gap is small early and large late, so test full late-run builds.
- A practical default: add all bonuses of one kind together (one "bucket"), and multiply only between a few named buckets, such as damage, fire rate and critical hits. Every new bucket is a large balance decision.
- For on-hit effects, budget by triggers per second: `hits per second x chance x coefficient`. Multi-pellet shots and piercing count as extra hits. A starting coefficient is `reference fire rate / weapon fire rate`, then adjusted by feel.
- Chain safety: if one trigger causes on average `r` new triggers, total triggers approach `1 / (1 - r)`. At r = 0.5 that is 2; at r = 1 or more it never ends. Simple protection: secondary effects get coefficient 0 or very low, and one effect cannot trigger itself in the same chain.
- Whenever a cap exists, show it to the player. Otherwise upgrades beyond the cap are silent dead picks.

### Gaps
- No first-hand Hopoo explanation of why proc coefficients were chosen was found. Whether RoR2 items can re-trigger themselves in a chain was not confirmed.
- No detailed first-party article on additive versus multiplicative design in a roguelite was found.

## Should single-player roguelites allow overpowered combinations?

### Takeaway
Mostly yes, provided they are rare or need work. Developers intervene when a strong option is common, crowds out its neighbours, or removes play itself (infinite combos, slow grinding).

### Cited Findings
- [DEV, via third-party talk summary] Slay the Spire: overpowered combos are acceptable if rare and hard to reach, because no other player is harmed. The goal is "a diversity of strategies and play styles", not equal power. — [Podwise summary](https://podwise.ai/episodes/1459444)
- [DEV, via third-party talk summary] The line: "If we just had a common card that was way too powerful and you just saw it in every run, that's clearly no good." Slow, grindy strategies such as endless healing were removed because they are boring. — [Podwise summary](https://podwise.ai/episodes/1459444)
- [DEV] "Going infinite is the number one thing we try to make really rare", because it makes playing trivial. — [Game Developer](https://gamedeveloper.com/design/how-i-slay-the-spire-i-s-devs-use-data-to-balance-their-roguelike-deck-builder)
- [DEV] Balatro: an item is a problem when "it's just too good and cannibalises all the adjacent strategies", or so bad there is little reason to take it. — [Rogueliker interview](https://rogueliker.com/balatro-interview/)
- [DEV] Vampire Survivors, the permissive end: "I don't care for balance that much: it's a singleplayer game." (Luca Galante) — [PC Gamer](https://www.pcgamer.com/vampire-survivors-creator-didnt-have-a-vision-when-he-started-making-the-game-that-allowed-him-to-quit-his-job). He focused on making weapons feel different (search extract only, same article).
- [DEV] Risk of Rain 2: "the game is all PVE so our balance comes more from how the items make players feel." — [Game Developer](https://www.gamedeveloper.com/disciplines/how-moving-from-2d-to-3d-shaped-the-design-of-i-risk-of-rain-2-i-)
- [DEV, search extract only] Dead Cells: too powerful weapons go against the core experience, which is partly based on weapon variety. — [SteamDB, Dead Cells patch notes](https://steamdb.info/patchnotes/3933388)
- [DEV] Dead Cells wants variety without duds: "We don't want the player to find themselves in a situation where they feel that the weapons they've got suck." — [Game Developer](https://www.gamedeveloper.com/design/designing-each-of-the-50-weapons-in-i-dead-cells-i-to-feel-distinctive)
- [Press report] Removing beloved combos has a cost: Slay the Spire 2's first beta balance pass targeted infinites and was met with review bombing. Mega Crit answered that "no change is necessarily permanent". — [GosuGamers](https://www.gosugamers.net/entertainment/news/78157-slay-the-spire-ii-devs-tell-players-balance-changes-aren-t-final-after-game-gets-review-bombed)

### Inferences
- Useful test for a strong combination: (1) How often does it appear? (2) Did the player have to give something up or play well for it? (3) Must the player still aim, dodge and decide? Fix it if the answers are "often", "no" or "no".
- Fix the reliability of a broken combination (rarity, requirements, trigger rate) before removing its peak.
- Single strong items are more dangerous than strong pairs, because they show up without any build decision.

### Gaps
- Nuclear Throne: no first-hand Vlambeer statement on weapon balance was found in two searches. Its article on absurd weapons concerns special builds made for a YouTuber, not the real game: [PC Gamer](https://pcgamer.com/nuclear-throne-developer-takes-weapon-design-to-the-extreme). Do not cite it as balance philosophy.
- Galante's full remarks could not be read; only the headline quote is confirmed.

## How are situational, defensive and economy items balanced against pure damage?

### Takeaway
Price an item by how often its effect is useful, raise the payoff when conditions are strict, and offer choices of similar worth. Direct developer evidence on rarity, prices and 1-of-3 offers was thin, so most practical rules here are inference.

### Cited Findings
- [OPINION] A restricted benefit is never a cost; it is always worth slightly more than zero, but possibly very little (a sword against rare snakes). — [Schreiber, Level 3](https://gamebalanceconcepts.wordpress.com/2010/07/21/level-3-transitive-mechanics-and-cost-curves/)
- [OPINION] An item offering a choice of two benefits must cost at least as much as the better one. Two roughly equal options are more interesting than an obviously strong and an obviously weak one. — [Schreiber, Level 3](https://gamebalanceconcepts.wordpress.com/2010/07/21/level-3-transitive-mechanics-and-cost-curves/)
- [OPINION] An option that is equal or worse in every situation ("dominated") adds nothing. Look for these first, and look again after each change. — [Schreiber, Level 9](https://gamebalanceconcepts.wordpress.com/2010/09/01/level-9-intransitive-mechanics/)
- [DEV] Dead Cells ties extra damage to conditions: one sword always crits when the player is below half health ("a risk and a big reward"), and a dagger crits from behind. — [Game Developer](https://www.gamedeveloper.com/design/designing-each-of-the-50-weapons-in-i-dead-cells-i-to-feel-distinctive)
- [DEV] Risk of Rain 2's Monster Tooth drops healing orbs instead of simply giving health per kill, because the simpler version "cuts out a lot of the design and player choice". — [Game Developer](https://www.gamedeveloper.com/disciplines/how-moving-from-2d-to-3d-shaped-the-design-of-i-risk-of-rain-2-i-)
- [DEV] Risk of Rain 2 prices economy through time: "There is always a balancing act to take time gathering more items to power up or racing against the timer." — [Game Developer](https://www.gamedeveloper.com/disciplines/how-moving-from-2d-to-3d-shaped-the-design-of-i-risk-of-rain-2-i-)
- [DEV] Cost and rarity are direct tuning knobs in Balatro, alongside the effect's numbers. — [Rogueliker interview](https://rogueliker.com/balatro-interview/)

### Inferences
- Rough value of a conditional item: `bonus x share of fight time the condition is true`, plus a premium if the condition is risky or takes skill. A +60% bonus active one third of the time averages about +20%.
- Compare defence to damage through the same kill-time lens: damage shortens exposure to danger, defence allows more mistakes. A purely numeric comparison undervalues defence for weak players and overvalues it for strong ones.
- An economy item should pay back within the remaining run. Its value falls floor by floor, so it should appear early, be cheaper later, or have a small immediate benefit.
- Offers of 2-3 make situational items acceptable, because a useless one can be skipped. This works only if the options are not all situational. Mixing roles in an offer (damage, defence, utility) hides small imbalances; offering two items of the same role exposes them.
- Rarity limits how often something appears, but does not weaken it once found. Use rarity for complexity and build-changing effects, and price for raw power.

### Gaps
- No first-hand developer source on rarity weights, shop price formulas or why 1-of-3 is chosen was found in one targeted search.
- Schreiber and Romero's book has a chapter on situational balance, but its text was not available: [Routledge](https://www.routledge.com/Game-Balance/Schreiber-Romero/p/book/9781315156422).

## What is known about buffing vs nerfing, change size, boss health and bullet sponges?

### Takeaway
Make bold changes while exploring and expect a second correction. Buff weak options by default, but nerf what crowds out everything else. Judge boss health by fight length across weak and strong builds, because long fights are reported as tedious, not hard.

### Cited Findings

**Size of changes**
- [DEV] Soren Johnson on Sid Meier's rule "double it or cut it by half": iterations are limited, so small steps waste them. A weak unit should get double strength, not a 5% lower cost. — [Designer Notes](https://www.designer-notes.com/?p=119)
- [DEV] Important caveat from the same article: the new value probably is not right. The aim is to explore the range, not to find the final number in one step. — [Designer Notes](https://www.designer-notes.com/?p=119)
- [DEV] The Dead Cells bow shows such an overshoot and second correction. — [Game Developer](https://gamedeveloper.com/design/how-watching-people-play-i-dead-cells-i-incorrectly-influenced-its-designers)
- [DEV] Slay the Spire: expect knock-on effects when changing one card of a strategy, and "you'd rather make the changes early and see how it works out". — [Game Developer](https://gamedeveloper.com/design/how-i-slay-the-spire-i-s-devs-use-data-to-balance-their-roguelike-deck-builder)

**Buff or nerf**
- [DEV, search extract only] Dead Cells update 24: "70 items are being buffed with 21 slightly nerfed", so that weaker items become viable. — [Destructoid](https://www.destructoid.com/dead-cells-update-24-weapon-meta-balance/)
- [DEV, headline only] Helldivers 2's balance lead called "don't nerf, only buff" "a horrible idea". The search extract gives the reasons as power creep and weapons that lose their distinct disadvantages. Co-op game, not a roguelite. — [GamesRadar](https://gamesradar.com/helldivers-2-balance-lead-says-the-dont-nerf-only-buff-approach-is-a-horrible-idea-as-the-community-reacts-to-top-weapon-nerfs)
- [DEV, headline only] Conflicting view from the same studio: its creative director agreed that nerfing is "an unimaginative way of tweaking a game". — [GamesRadar](https://gamesradar.com/games/third-person-shooter/as-the-first-big-helldivers-2-patch-of-arrowheads-60-day-plan-wins-back-divers-the-shooters-creative-director-agrees-that-nerfing-is-an-unimaginative-way-of-tweaking-a-game)

**Boss health and sponges**
- [DEV] Slay the Spire's Awakened One: strength gain was slowed and damage raised to compensate, so the boss kept its threat while its growth was less punishing. — [Game Developer](https://gamedeveloper.com/design/how-i-slay-the-spire-i-s-devs-use-data-to-balance-their-roguelike-deck-builder)
- [OPINION, designer-teacher] Raising enemy hit points, attack or numbers is the cheap way to add challenge, compared with better behaviour. — [Schreiber, Level 7](https://gamebalanceconcepts.wordpress.com/2010/08/18/level-7-advancement-progression-and-pacing/)
- [OPINION, critic Elise Avery] More damage against equally larger health "feels exactly the same as doing less damage to less health". She praises Slay the Spire for raising enemy health only slowly, so build choices stay noticeable. — [The Escapist](https://escapistmagazine.com/?p=118020)
- [DEV, search extract only; game not identified, page blocked] One developer lowered a final boss's health because some builds made the fight drag on: it "wasn't difficult at that point, just tedious". Weak evidence; likely among the SteamDB patch notes such as [this one](https://steamdb.info/patchnotes/9498255), but not confirmed.

### Inferences
- "Double or halve" is for finding the right range. After overshooting, step half-way back, and use small steps only once the item already feels right.
- Change one side at a time. If all bosses gain health and one top weapon is weakened together, the effect on ordinary weapons cannot be separated.
- Raising boss health for everyone to counter one strong build punishes average builds most. Example (own numbers): with 50% more health, a build that needed 90 seconds now needs 135, while one that needed 30 needs 45. Fix the outlier first.
- Set a boss window, not a single time: a minimum for a lucky build (all phases are seen) and a maximum for a plain, unlucky build (no repetition). The values must come from playtests; no sourced standard was found.
- If a boss is too easy, prefer pattern density, shorter pauses or new combinations over health. If strong builds skip phases, a short transition at phase changes is an alternative to more total health.

### Gaps
- No reliable general number for ideal boss fight length in roguelites was found.
- Destructoid, GamesRadar and SteamDB pages were blocked or truncated; check wording before quoting them directly.

## Practical set for a very small team

### Takeaway
A synthesis of the findings above into a cheap routine. This section is inference throughout, with the supporting source named where one exists.

### Cited Findings
- The building blocks are sourced: risk-adjusted kill time ([Dead Cells](https://www.playstationlifestyle.net/2018/08/17/dead-cells-weapons-were-balanced-by-a-2-second-rule)), cost curve ([Schreiber](https://gamebalanceconcepts.wordpress.com/2010/07/21/level-3-transitive-mechanics-and-cost-curves/)), pick and win rate ([Slay the Spire](https://gamedeveloper.com/design/how-i-slay-the-spire-i-s-devs-use-data-to-balance-their-roguelike-deck-builder)), proc coefficient ([RoR2 Wiki](https://riskofrain2.wiki.gg/wiki/Proc_Coefficient)), bold steps ([Johnson/Meier](https://www.designer-notes.com/?p=119)), seeded bot runs ([Godot Forum](https://forum.godotengine.org/t/tuning-a-card-roguelike-with-a-bot-120-seeded-runs-per-change-and-the-number-that-mattered-most/146538)).

### Inferences
1. Choose a kill-time target for a normal enemy with a normal gun. Allow safe guns longer and risky guns less.
2. Put each gun in a sheet: damage per second including reload, real hit share, hits per second, range/risk, and kill time for one enemy, a group and a boss.
3. Pick one ordinary upgrade as the unit (for example, one plain damage bonus) and value every other upgrade against it. Treat situational ones as bonus x uptime.
4. Write down stacking rules once: which bonuses add, which multiply, what is capped. Give each gun an on-hit coefficient, and give secondary effects none or almost none.
5. Test the extremes: worst plausible build and best plausible build at each boss, not only the average.
6. Record per run: offers, picks, floor and cause of death, boss fight duration. Read pick rate first; treat win rate as a hint.
7. Fix in this order: items never picked, items always picked, fights that are too long, then fine-tuning.
8. Change one thing boldly, replay, then correct. Keep a short log of old value, new value and reason.
9. Leave rare, earned, still-playable overpowered runs alone.

### Gaps
- None of these sources tests this combined routine as a whole.
