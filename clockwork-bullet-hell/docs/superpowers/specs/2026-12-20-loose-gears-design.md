# The Loose Gears (floor 1 boss): design

Dec 20, 2026. Concept picked by Yasin; built on Yasin's "build the next boss" without a separate approval of these details.

## Idea
Three gears from a clock that is gone, still looking for their place. One health bar, three bodies. You watch where they are heading, because they only shoot when two of them meet.

## The fight
140 health. Numbers are in `data/bosses/loose_gears.tres`. The small gear is fast, the big one slow. Touching one costs 1 tick.

| | Phase 1 | Phase 2 (60%) | Phase 3 (25%) |
|---|---|---|---|
| Two gears meet | grind 0.5 s, then 14 bullets | 18 bullets | grind 0.45 s, then two rings of 16 |
| They look for each other again after | 2.5 s | 2.2 s | 1.8 s |
| Charge at the player | none | one gear, 0.5 s warning | two gears, 0.45 s warning |

A hit on any gear counts. All three leave together.

## Different from other bosses
The Elephant Clock's balls are extras that you can break. Here the boss itself bounces, can't be broken up, and attacks only by meeting.

## Rewards
The Loose Tooth (German: Wackelzahn). No watch uses it yet.

## The Da Vinci Tank
Moves to floor 2 (Da Vinci bosses only there): 220 health (was 150), faster shots, rams in every phase with shorter warnings (0.65, 0.55, 0.45 s), and from phase 2 a ring of bullets bursts from the wall it hits. Before this it had stopped ramming in its last phase by mistake.