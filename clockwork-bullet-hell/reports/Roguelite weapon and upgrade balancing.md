# Balance the choices, not the damage

Enter the Gungeon, Hades and The Binding of Isaac do not make every option equally strong. They let weapons differ, control how bonuses pile up, steer the random offers, and stop strong builds from skipping bosses. In Clockwork Bullet Hell the three guns are already close: without a watch they deal 4.00, 4.55 and 4.20 damage per second. The large gap measured earlier comes mostly from the Gearheart, whose 12 doubled shots are worth three times as much on the crossbow as on the pistol. The real problems are in the fittings: a few do nothing in common situations, one cheap pair beats almost everything measured, and one weak fitting fills the early offers. Play today's build before changing anything, because the weaker Encore and the 50% larger boss health together double an Encore player's boss time. Then repair the dead cases, then trim the outliers, and touch boss health last. Every suggested change and starting number in this report is my own conclusion, not something a source recommends for your game.

**How to read the evidence.** *Developer* means a statement or patch note from the makers. *Wiki data* means community or datamined numbers. *Player opinion* is a small sample. *Own calculation* is arithmetic from the notes or from this report. Facts about your game come from [current_game.md](../research_notes/Roguelite%20weapon%20and%20upgrade%20balancing/current_game.md) and [measured_without_watch.md](../research_notes/Roguelite%20weapon%20and%20upgrade%20balancing/measured_without_watch.md).

## Five lessons explain why these games work

**1. Different weapons need different partners.** In Hades a rail shot deals 10 damage and a perfect bow shot 70 (wiki data, [weapon reference](https://teemo.dev/game-design/hades/systems/weapons-and-aspects-reference/)). A flat bonus of +10 therefore doubles the rail shot but adds only 14% to the bow shot, while a bonus of +50% adds 5 damage to one and 35 to the other (own calculation). The same upgrade slot becomes a different decision for each weapon. The danger is that flat bonuses run away on fast weapons. Hades II limits this by time or by damage dealt: one splash can trigger only once per 0.15 seconds, and one lightning effect counts damage taken instead of hits (wiki data, [calculator](https://danieljbuckley.github.io/hades2-calculator/index.html)).

**2. The first bonus should feel big and the fifth should not.** Isaac puts ordinary damage upgrades under a square root (wiki data, [Damage](https://bindingofisaacrebirth.wiki.gg/wiki/Damage)), so the first +1 is worth about 48% and the fifth about 10% (own calculation). Hades adds its damage bonuses together instead of multiplying them (wiki data, [damage guide](https://docs.google.com/document/d/1eWrbcMIPSAkFhfDHOtOKEmcYxGfHE5ctP2hBehXUEU4/export?format=pdf)). In both games, true multipliers are the exceptions that decide how strong a run gets.

**3. Offers are random only inside limits.** Hades allows at most four main gods per run (wiki data, [boon guide](https://gamerofpassion.com/hades-boons/)), which keeps combinations reachable. Gungeon raises the chance of an item that completes your first synergy, meaning a named combination bonus. That boost is between 1.8 and 6 times, and after the first synergy it almost disappears (wiki data, [Synergies](https://enterthegungeon.wiki.gg/wiki/Synergies)). Gungeon also downgrades about 80% of further top-tier rewards once you own one top-tier find (wiki data, [Quality](https://enterthegungeon.wiki.gg/wiki/Quality)). Isaac makes selected strong items rare without weakening them, through a lower weight in their pool (wiki data, [Item Pool](https://bindingofisaacrebirth.wiki.gg/wiki/Item_Pool)).

**4. Boss protection should not punish weak builds.** Gungeon limits boss damage to 30 per second on floor 1 and 78 on floor 5 (wiki data, [Bosses](https://enterthegungeon.wiki.gg/wiki/Bosses)). I found no first-hand developer reason for that cap. Some players like the pacing, and others say it wastes strong guns (player opinion, [Steam thread](https://steamcommunity.com/app/311690/discussions/0/1743346190274433318)). Isaac's late bosses use a soft limit that reduces only the damage above a threshold (wiki data, [Damage Scaling](https://bindingofisaacrebirth.wiki.gg/wiki/Damage_Scaling)). Hades makes its first boss briefly untouchable at 75%, 50% and 25% health (wiki data, [enemy reference](https://teemo.dev/game-design/hades/systems/enemies-and-bosses-reference/)). All three slow down only strong builds, while extra health hits weak builds hardest.

**5. Repair the bottom as seriously as you trim the top.** Isaac's designer Edmund McMillen says Repentance was rebalanced for fewer broken runs and also fewer bad runs (developer, [GameGrin](https://gamegrin.com/articles/edmund-mcmillen-interview)), and that he never wants to hand out an item that does nothing (developer, [Cubed3](https://www.cubed3.com/features/interviews/edmund-mcmillen-discusses-the-binding-of-isaac-repentance)). Supergiant took back two unpopular Hades changes after one day (developer, [21 January](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3690071589859860255) and [22 January 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2597949245045033847)). Quick reversals are part of the method.

## The guns are close; the Gearheart separates them

The table shows damage per second against one unmoving boss, with no misses and one 60-second run each. Differences under about 10% mean nothing.

| | Pistol | Crossbow | Encore (new) |
|---|---|---|---|
| On paper, with reloads | 4.03 | 4.55 | 4.21 |
| Measured without using a watch | 4.00 | 4.55 | 4.20 |
| Measured with the Gearheart | 5.40 | 9.05 | 8.37 |
| Gain from the watch | +35% | +99% | +99% |

**Leave the three guns alone for now.** They differ by at most 14% on a perfect target, and they already have separate jobs: the pistol is steady, the crossbow pierces, and the Encore pays off in one aimed burst. What nobody has measured is how often a real player hits with each gun. That matters most for the Encore, whose notes can miss a target that moves before the release.

**The Encore needs your hands before it needs new numbers.** It lost 25% without a watch (5.60 to 4.20) and 20% with the Gearheart (10.5 to 8.37). Because bosses gained 50% health on the same day, an Encore player without a watch now needs **about twice as long per boss**, while the other guns need 1.5 times as long (own calculation). If it feels weak in play, take half a step back: a reload of 1.4 seconds instead of 1.6 gives about 4.5 damage per second on paper, level with the crossbow.

**The Gearheart is the better thing to change.** Its 12 charges add 12 damage on the pistol, 24 on the Encore and 36 on the crossbow for the same winding. Counting charges in damage fixes this: give each use 24 extra damage, which means **24 pistol shots, 12 Encore notes or 8 bolts**. The watch then suits every gun, and the crossbow keeps its own strengths.

## Fittings need fewer dead cases and fewer outliers

| Gain on one target, pistol / crossbow / Encore | Without a watch | With the Gearheart |
|---|---|---|
| Tiller Latch (A) | +33 / +33 / +33% | +38 / +33 / +41% |
| Cannon Differential (B) | +38 / +38 / +49% | +31 / +19 / +27% |
| Final Demand (lender) | +25 / +59 / +50% | +30 / +60 / +59% |
| Double Entry (lender) | 0 / 0 / +100% | 0 / 0 / +56% |
| Chain Drive (A) | 0 / +16 / 0% | +26 / +8 / +14% |
| Crown Wheel (B) | 0 / +27 / 0% | +8 / +27 / +11% |
| Orbit Cam (B) | 0 / +46 / 0% | not measured |
| Shrapnel Wheel (S) | 0 / 0 / 0% | 0 / 0 / 0% |
| Rewind Spring + Windlass Ratchet | not measured | +42 / +49 / +80% |

This test favours plain damage. Fittings that need groups, walls, kills or dashes look weaker here than they are. The crossbow and the Encore were also already at the Gearheart's ceiling, so **these results cannot show that Windlass Ratchet, Strike Hammer, Fusee or Grace Note are weak**.

**Use Tiller Latch as your measuring stick.** It gives about one third more damage on every gun, so call that the value of a good damage fitting. A fitting that depends on a situation can beat it there, as long as it still does something elsewhere.

### Four fittings need a floor under them

**Shrapnel Wheel** costs 80 to 110 cogs and adds nothing against a lone boss, because its shards ignore the enemy they came from. Keep its strength in groups and add a small boss effect that counts damage, so that the pistol gains no advantage from its fire rate. For every 12 gun damage one enemy takes, shards deal 3 damage to it. That is +25% for all three guns on paper, still below Tiller Latch. The shard damage must not count towards the next 12, or the effect feeds itself.

**Strike Hammer** appears to do nothing with the Master's Watch. The first echo stops because the watch is away, although the watch has code for gaining time from an echo. This was only read in the code and never tested, so confirm it in the arena first. If it is real, let the echo through. Each echo would then add 4 seconds to the copy's 8, and I would cap the total bonus at 8 seconds.

**Petard** deals 6 damage, but the weakest enemy native to floors 2 and 3 has 7 health. At **14 damage** it kills three of the six native floor 2 enemies outright (Mirror Sentry, Screw and Chariot), which also wakes up its pair with Close Gear. Check it with Pocket Bellows, which winds after only 30 damage and could throw bombs too often.

**Paddle Wheel** winds 2.5% per second as a B fitting. The C fitting Windlass Ratchet reaches about 4% per second while shooting. Raise Paddle Wheel to **4%**, so that a free use takes 25 seconds of walking instead of 40.

### Four outliers need a check, not a ban

**Rewind Spring + Windlass Ratchet** costs 48 cogs, works on every watch from floor 1, and gains far more than its parts. On the Encore the two alone give +11% and +8%, and together +80%. Slay the Spire's team accepts overpowered combinations when they are rare and hard to reach (developer, through a third-party [talk summary](https://podwise.ai/episodes/1459444)), and this one is neither. Measure it first with a watch that does not double shots. If it still gains more than about 50%, make the next reload **half as long instead of instant**. The rhythm of emptying the magazine without a pause stays.

**Double Entry** doubles the Encore's damage, because notes fired backwards return when the Encore releases. That discovery is worth keeping. Let backward Encore notes deal 1 damage instead of 2, which brings the gain to about +50% on paper.

**Pommel Weight** was not measured. On paper, constant dashing gives the crossbow 2.6 times its damage, against 1.4 times for the pistol. If a test confirms this, let the weight prime only **once every 2 seconds**. The crossbow gain then falls to roughly +65% and the pistol's to about +25% (own calculation).

**Final Demand** can stay. It favours small magazines, it costs 3 of the player's 12 maximum ticks until the floor boss dies, and a run normally meets the lender once. That is a real choice with a real price.

One result is good news. **Orbit Cam and Crown Wheel are secretly crossbow fittings.** The likely reason, from reading the code, is that bolts pierce the boss, reach the wall and come back for a second hit. No description mentions this, yet it opens a strategy. Keep it, and change Orbit Cam's text, which only mentions shots that miss.

## Offers should give choices the player can use

A full run gives about 11 chances for only 2 to 4 slots, so another random find is worth little. What matters is whether an offer asks an interesting question.

**Stop dealing fittings the player already wears.** Treasure, boss and shop offers are dealt when the floor loads, so they can show a worn fitting and turn "pick 1 of 2" into no choice. The bell and the lender already avoid this by dealing late. Deal the others when the player first enters the room or when the boss dies.

**Coin Escapement appears too often.** It is the only D fitting, so it takes the whole D share and shows up in about 41% of floor 1 treasure rooms. Move half of the D share to C:

| Floor | Odds now, D/C/B/A/S | Suggested | Coin Escapement in a treasure room |
|---|---|---|---|
| 1 | 30/30/22/13/5 | 15/45/22/13/5 | 41% to about 23% |
| 2 | 20/25/25/20/10 | 10/35/25/20/10 | 27% to about 15% |
| 3 | 10/20/30/25/15 | 5/25/30/25/15 | 13% to about 7% |

**Help the first pair, then step back.** Six of your seven pairs use both the Balance and the Barrel slot, so a run holds only one of those six. Once the player wears one half, give the other half **three times the normal weight within its grade** until a pair is complete. In a grade with four fittings, its share rises from 25% to 50%. Your pairs design deliberately left out better odds, so this reverses an earlier decision of yours. Fix Rewind Spring + Windlass Ratchet first, or the boost will mostly spread that pair.

The pair Thirteenth Bell + Paddle Wheel stays nearly unreachable even then, because each half comes from a different floor 3 boss and a floor has only one boss. Putting Paddle Wheel into the treasure and shop pools from floor 2 would solve it, at the cost of making it less of a trophy.

## Boss health should wait for your playtest

Average boss health is now 197, 345 and 460 on the three floors, and 600 at the top. That is three times as much at the top as on floor 1. Two Gear Train fittings worth +33% each multiply damage by about 1.8, so a Gold watch roughly follows this growth with help from its other slots. A **Brass watch has no Gear Train slot**, so its damage hardly grows. With the pistol, the time for perfect hits rises from 49 seconds to 149 (own calculation).

Gungeon has the same weak spot. Its starter pistol needs about 43 seconds for a floor 1 boss and 169 for the first phase of the last one (own calculation from [wiki data](https://enterthegungeon.wiki.gg/wiki/Bosses)), and PC Gamer's reviewer found shooting bosses with the starter gun infuriating (player opinion, [review](https://www.pcgamer.com/uk/enter-the-gungeon-review)). **Your risk is therefore the plain build on floor 3, not the strong build.**

I found no reliable standard for how long a roguelite boss should last, so judge repetition instead of seconds. If a plain build sees a boss's last phase repeat all its attacks three times or more, the fight has nothing new left to say. In that case, lower floor 3 and the top from +50% to **+25% over yesterday's values**: about 375, 375, 400 and 500 health for Elephant Clock, Musical Boat, Water Wheel and Master Mechanism. Leave floor 1 as it is.

If strong builds skip phases instead, do not add health or a damage cap. The Master Mechanism already stops damage at each phase border, and the other bosses could do the same. One huge shot then never jumps over a phase, the player's build keeps its strength, and the boss never gets weaker.

## Change these in this order

Change one row at a time and note the old value, the new value and the reason. Repeat each arena test three times, because the current numbers come from single runs.

| # | Change (all my own suggestions) | Starting number | What to measure or play |
|---|---|---|---|
| 1 | Change nothing yet; play today's build | Three climbs, one per gun | Time per boss, and how often the last phase repeats |
| 2 | Deal offers late and leave out worn fittings | 0 worn fittings offered | Note every offer and pick; no offer may contain a worn fitting |
| 3 | Test Strike Hammer with the Master's Watch, then fix it if it is broken | +4 s per echo, at most +8 s | Does the copy stay longer after an echo? |
| 4 | Give Shrapnel Wheel a boss effect | 3 damage per 12 dealt | Lone boss: about +25% on every gun. Also test four enemies near walls |
| 5 | Trim Rewind Spring + Windlass Ratchet if needed | Next reload 50% shorter | Tempo Regulator or Pocket Bellows; act above about +50% |
| 6 | Count Gearheart charges by gun | 24 / 8 / 12 shots (pistol / crossbow / Encore) | Free uses only, no overwinding; gains should be close |
| 7 | Rebalance early offers | D share halved, moved to C | Coin Escapement in about 1 of 4 floor 1 treasure rooms |
| 8 | Raise the weak fittings | Petard 14 damage, Paddle Wheel 4% | Do you now pick them? Does Petard's pair trigger on floor 2? |
| 9 | Trim the gun-specific peaks | Backward Encore notes 1 damage; Pommel Weight every 2 s | Double Entry about +50%; Pommel Weight with constant dashing, before and after |
| 10 | Help the first pair | 3 times the weight, until one pair | How many runs complete a pair, and which one |
| 11 | Adjust boss health only if row 1 shows a problem | +25% on floor 3 and the top | Same gun and watch as in row 1 |

Three fittings need a test before any change. Measure **Chain Drive** on a group, because it gives two guns nothing on a lone target without a watch. Play **Fusee** by saving three uses for one hard boss phase. If you rarely hold more than one use, make it an A fitting for 40 cogs. Look at how often you skip **Ticking Lure**, since bosses ignore it although it costs as much as Tiller Latch's grade.

## Conclusion

Your slots already do the work that Isaac's square root and Hades' added bonuses do. Only the strongest value of each kind counts, and nobody can wear more than two shot-changing fittings, so you do not need a new stacking system. Bonuses of different kinds do still multiply without a cap (on paper up to 72 damage for one bolt), but that peak needs two lender fittings and a Gold watch, which is rare enough to leave alone. The one habit to adopt is to **count in damage or time whenever an effect must be fair to all guns, and to count in shots only when you want it to favour one**. The Gearheart, the Shrapnel Wheel and Pommel Weight all come down to that choice.

The biggest unknown is not in any table: how often a real player hits, dodges and stops shooting. Your first three climbs with today's build will tell you more than another round of arena numbers.
