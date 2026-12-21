# 12 new fittings: design

Yasin, Dec 21, 2026: 12 new fittings, 4 per slot, built as drafted in chat. Needs the hidden grades (2026-12-21-fitting-grades-design.md) first.

## Why
Runs need far more variety (roguelite); fittings must change how you play, not add numbers. Ideas were taken from another game's passives, reworked; no names or effects copied whole.

## Goals
- 12 fittings that can be found in treasure rooms, the shop, the bell prize and boss rewards (same pools as the current six).
- 3 siege fittings (⚔) show up only from floor 2 on (`min_stage = 2`); 9 clock-piece fittings everywhere.
- Each has a tuned version (stopped clock), a grade, a codex lore line, German texts, a proper 16x16 icon.

| Slot | Fitting | Effect | Tuned adds | Grade |
|---|---|---|---|---|
| Balance | ⚔ Petard | Using the watch drops a bomb where you stand; it blows up 1 s later. | The blast also clears enemy bullets. | B |
| Balance | Rewind Spring | Using the watch fills your magazine, and that magazine fires twice as fast. | Those shots pierce. | B |
| Balance | Ticking Lure | Using the watch drops a loud ticking clock; enemies shoot at it for 2 s instead of you. | Lasts 3 s. | S |
| Balance | Coin Escapement | Using the watch turns nearby enemy bullets into cogs (at most 5 a use). | Wider reach. | D |
| Barrel | Remontoire | The watch winds by itself whenever you go 2 s without shooting. | Twice as fast while standing still. | C |
| Barrel | ⚔ Mantlet | Enemy bullets hitting walls or cover close to you wind your watch. | Each also loads a bullet. | B |
| Barrel | Brass Hoard | The more cogs you carry, the faster your watch winds (up to +50%). | Picking up a cog winds a little. | C |
| Barrel | Close Gear | Killing an enemy up close winds your watch a lot. | Close kills also load 2 bullets. | B |
| Gear Train | ⚔ Fletched Rounds | A shot that kills an enemy flies on to the closest next one. | It flies on twice. | A |
| Gear Train | Chain Drive | A brass chain joins two shots fired in a row and hurts anything it touches. | The chain also stops enemy bullets. | A |
| Gear Train | Shrapnel Wheel | Shots that hit a wall break into 3 small shards. | 5 shards. | C |
| Gear Train | Orbit Cam | Shots that miss circle you once and block an enemy bullet. | They circle twice. | B |

Tuned effects, grades, numbers and the Coin Escapement cap are Claude's calls (Yasin approved the effects only); Yasin checks them in the playtest.

## Non-goals / anti-goals
- Nothing that fights beside the player or copies them (Master's Watch clone stays special). The lure and chain are objects, not helpers.
- Bosses ignore the Ticking Lure (Claude's call: boss fights shouldn't be skipped with a decoy).
- No visible grade.

## Approaches
- **Picked:** numbers on `FittingData` read through `FittingSlots.best()` like the existing fittings; new behaviour in small new scripts (watch_slot.gd is already 225 lines), effect objects as placed scenes with PNG sprites.
- One script per fitting: rejected, the existing pattern is shared numbers so fittings work on every watch.

## Left to the builder
Exact radii, speeds and wind amounts within the table's meaning, kept in `.tres`.
