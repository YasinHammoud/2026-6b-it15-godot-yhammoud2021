# Fitting pairs (synergies): design

Yasin, Dec 22, 2026: "do all and build now", from the interview in chat.

## Why
Wearing two matching fittings should open a strategy neither has alone, so a run gives you something to hunt for.

## Goals
Seven pairs. Every pair adds something new, also where the two already work together. No S fittings. Six are Balance + Barrel, so every watch can wear them; one is Gear Train + Gear Train, so only Gold can.

| Pair | Bonus |
|---|---|
| Crown Wheel + Cannon Differential | Split shots bounce up to 3 times; each bounce makes them bigger and hit harder. Normal shots still bounce once. |
| Grasshopper Lever + Grace Note | Bullets you leap through fly back at the enemies. |
| Coin Escapement + Brass Hoard | The bullets first shoot at the nearest enemies, then drop as cogs. |
| Petard + Close Gear | Bomb kills count as close kills, and each drops a smaller bomb. Small bombs drop no more. |
| Thirteenth Bell + Paddle Wheel | Walking in a fight adds shots to the next ring, 13 up to 26. |
| Ticking Lure + Mantlet | The clock swallows bullets that hit it, each winds the watch, and it explodes at the end, stronger the more it swallowed. |
| Rewind Spring + Windlass Ratchet | Empty the fast magazine without a pause and the next reload is instant. |

A tuned fitting counts the same as the normal one (same `id`).

## Builder's calls (Claude)
- All numbers, in `data/fittings/pairs/*.tres`.
- How the player learns of a pair: the HUD flashes both names when it comes together, the pause screen lists the bonus, and a fitting on the floor shows the bonus if it would complete a pair with what you wear.
- Returned bullets, coin shots, bombs and the clock's blast never wind the watch by damage.
- Coin shots without an enemy to aim at drop as cogs at once. The number of cogs stays the same.

## Non-goals
- Pairs that mix a Gear Train fitting with a Balance or Barrel one (Silver): not in this batch.
- Better odds for the second half of a pair.
- New art or sounds.
