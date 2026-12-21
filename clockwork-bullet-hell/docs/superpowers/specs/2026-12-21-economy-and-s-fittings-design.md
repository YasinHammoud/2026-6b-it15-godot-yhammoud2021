# Economy and S fittings: design

Approved by Yasin, Dec 21, 2026. Short design (small change).

## Why
Cogs come in far too fast: a winning run banks ~300 cogs, a full shop costs ~50, a watch 40-100. Yasin wants every cog to be a choice: buy now, save for a stronger shop later in the run, or bank it for a watch. S fittings must be game-changing (snowballing, chain reactions), never plain stat boosts, and a one-run S fitting must never cost more than a permanent watch.

## Goals
1. **Shop prices ~2x, cog drops unchanged.** Tick refill 10, Brass Shield 20, repair kit 28. Fittings by grade: D 15, C 20, B 28, A 40, S a random price 80-110 each run (rolled when the shop deals).
2. **Watch prices:** Silver 250-350, Gold 500-700, each watch placed by strength (builder's call, see below).
3. **S fittings** (grade S, no tuned version: the stopped clock skips them):
   - Shrapnel Wheel: every hit (wall or enemy) breaks the shot into 3 shards; each shard breaks again with 60% chance, at most 3 generations; at most 60 shards on screen.
   - Strike Hammer: the ability strikes again 1.5 s later at half strength; each echo has a 50% chance to echo again, at most 4 echoes.
   - Fusee: a full spring keeps winding and stores up to 2 more uses (3 in all). The HUD shows how many are stored.
4. Ticking Lure drops from S to A.
5. All numbers in `.tres`; texts in English and natural German.

## Non-goals
- Fitting combos (Yasin: 5-6 cheap combos, no S, after his playtest of the 12 new fittings): roadmap item only.
- Changing cog drops, the death bank share (50%), or the Master's Watch (no cog cost).

## Approaches
- **Picked:** numbers in the existing data files (shop room pedestals, grade table, watch unlocks, fitting `.tres`) plus three small code changes for the S effects and a random S price. One sensible way; anything else only adds code.

## Builder's calls (Claude)
- Watch prices: Gearheart (the only Silver) 250. Gold: Drafting Watch, Mainspring Heart, Runaway Gear 550; Gauntlet Watch, Orrery, Vitruvian Gyro 600; Castle Chime, Floodgate 650.
- The three S fittings lose their tuned versions (the old tuned extras are dropped: Fusee's hit block, Strike Hammer's bullet freeze, Shrapnel's 5 shards).
- Fusee's stored count on the wordless HUD: a small number next to the stored gauge.
