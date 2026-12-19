# Stage 3: The Castle Clock (design and build order)

Approved by Yasin in chat on Dec 19, 2026 ("Yes, run with it"). Story and lore: `docs/GDD.md`.

## Why
The oldest and calmest floor, after al-Jazari (1206): it must play differently from the Siege Loft, not be a reskin.
Not wanted: religious imagery, genies, bazaar props, anything electric.

## What was picked
- **Water (approach picked):** blocks walking, not shots. You cross at gaps in the channels; enemies can fire at you
  from the other side. The other approach, water as decoration, was cheaper but would play like stage 2.
- **Look:** dark teal and cream geometric tiles, bronze, arches, quiet water.
- **Rooms:** 9 fight rooms, start, shop, treasure, rest, 2 boss rooms.
- **Enemies:** Water Bearer (slow lines of droplets), Hour Figure (walks and strikes on the `TowerClock` beat;
  changed Dec 19, its door was too much like the Cuckoo), Lantern Keeper (orbiting lights fly off as bullets), Clock Scribe (GDD: Castle Scribe; its pen sweeps a line of
  bullets). About 25% guests: Cuckoo and Cog Turret.
- **Elephant Clock:** walks slowly, chimes bullet rings; then aimed shots from the rider; then a thirteenth chime
  with a double ring. Added Dec 19 (too easy without it): from phase 2 every chime throws a ball that rolls on and rings
  with the clock until you break it.
- **Musical Boat:** drifts along a central pool, four players with one pattern each: duet, trio, all four. Its notes only move on the
  beat and hang still in between; an encore turns every note in the air at the player.
- **Rewards:** each boss drops a part and its own fitting. Bosses never get weaker.

## How (Claude's calls)
- Water is its own physics layer 6 ("water"): the player and walking enemies collide with it, bullets, sight lines
  and flyers don't. `WaterChannel` (any `size`, at least 32x32) is placed under a room's `Obstacles`, so the nav bake,
  spawn spots, drops and the room checker already keep off it.
- Stage 3 is `stage_3.tscn` + `main_3.tscn`, built like stage 2, with its own recipe and enemy pool.

## Build order (Yasin can playtest after each step)
- [x] 1. Tiles, water, rooms and the climb from stage 2. Guests only, boss rooms empty (their stair opens at once).
  Proof: the room checker has no errors; a test shows water stops the player, lets a bullet through and bends an
  enemy's path to the crossing; the stage runs in a window.
- [x] 2. The four enemies, with spawn rules, test arena rows and codex pages.
- [x] 3. The Elephant Clock, its part and fitting.
- [x] 4. The Musical Boat, its part and fitting.

## Watch for
- A dash must not carry the player over water.
- Enemies, cogs and pickups must never land in water.
- Every door must be reachable on foot.
- Bullets must stay readable over teal floor and water (no bright blue in the water).
