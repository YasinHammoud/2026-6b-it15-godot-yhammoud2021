# Rooms with a job: design

Yasin, Dec 25, 2026: the rooms look plain; add decorations and different kinds of rooms that change only the looks. Picked "Rooms with a job": each room is a place, like a library, foundry or gear room.

## Why
Fight rooms are one repeating floor and a bare wall, and all fight rooms on a floor share the same tiles. A room should tell you what the master used it for.

## Goals
- 26 of the 37 fight rooms get one of 12 looks, 4 per floor. The other 11 stay basic (Yasin, Dec 25: "keep some of the basic rooms"), so a decorated room stays special.
- You can name the room's job at a glance, also in the middle of a fight.
- Fights play exactly as before.

| Floor | Look | Large floor piece | Top wall | Flat clutter at the edges |
|---|---|---|---|---|
| 1 | Gear room | iron grate with dark gears under it | big wheels in an iron frame, loose clock face, ropes and weights | oil stains, chain |
| 1 | Workbench room | worn work mat with chalk marks | bench, tool board, boxes with small movements | wood shavings, paper |
| 1 | Plan library | long faded carpet | bookshelves, scroll racks, pinned drawings | loose sheets |
| 1 | Casting room | sand bed with gear moulds | cold brick hearth, bellows, ladles | soot, sand |
| 2 | Armoury | painted drill circle | pike and shield racks, banners | straw, rope |
| 2 | Timber store | plank walkway | stacked beams, saws, hoist | sawdust, offcuts |
| 2 | Model workshop | wing plan drawn on the floor | small flying models, canvas rolls | canvas scraps, string |
| 2 | Map room | large campaign map | maps, plan cabinet, compass | rolled maps |
| 3 | Water garden | pale stone border and star inlay | arches with plants, spouts | leaves, wet stone |
| 3 | Music room | round carpet | drums, flutes and strings in niches | cushion marks, sheets |
| 3 | Astronomers' room | star chart inlay | astrolabes, star globe, instrument shelf | chart sheets |
| 3 | Lantern hall | lamp-shaped tile mosaic | rows of hanging bronze lamps | worn tiles, wax |

Changed from the chat: "boiler room" became the casting room, because the GDD allows pre-industrial machines only.

## Which room gets which look
- Floor 1: gear room 03, 06, 13, 15; workbench 07, 14; library 05, 09; casting 02, 04. Basic: 01, 08, 10, 11, 12.
- Floor 2: armoury 01, 03; timber 07, 09; models 04, 11; maps 05, 08. Basic: 02, 06, 10.
- Floor 3 (every room has water): water garden 04, 05; music 07, 08; astronomers 06, 11; lantern hall 03, 09. Basic: 01, 02, 10.
- Which rooms stay basic is Claude's call, about a third per floor.
- Rooms with the same look get their pieces in different places and numbers, so they are not copies.

## Rules
- **Tall things belong to the top wall.** That wall is 48 px deep and already solid, so benches, shelves and racks stand inside it. Everything on the open floor is drawn flat, because decorations have no collision and must never look like cover.
- **Door spots stay free,** also closed ones: one can hold the crack to a secret room.
- **Bullets and pickups win.** Decorations use dark, muted palette colours, never the reserved bullet colours, and no small shiny things on the floor (the rare floor tiles were switched off for that).
- **Hazards win.** No floor piece under a pendulum's path or a steam vent if it hides the warning.
- **The era fits:** pre-industrial machines only, no religious imagery. Floor 3 follows al-Jazari and stays quiet: water and bronze.
- References are for ideas only, never copied into the game.

## Non-goals
- No change to walls, cover, doors, room sizes, spawns, hazards or room choice.
- No new rooms, tile sheets, moving decorations or sounds.
- Start, shop, treasure, rest, bell, lender, secret and boss rooms stay as they are for now.

## Approaches
- **Picked: separate decoration PNGs placed by hand in each room scene** under a `Decor` node, like the workshop's rug and shelves. Visible in the editor, easy for Yasin to move or redraw one by one. Costs the most placing work.
- A tile sheet per look: changes the whole floor and wall quickly, but means 12 full sheets and still nothing larger than a tile.
- Decorations scattered by code: least work, but breaks the "real placed scenes" rule and looks random instead of like a place.

## How it is built
- PNGs in `assets/sprites/decor/<look>/`, in Yasin's palette, sizes in `assets/README.md`. Claude draws careful first versions; Yasin can replace any file.
- `Sprite2D`s, floor pieces above the floor tiles and below hazards, wall pieces above the wall tiles. No scripts, no collision.
- The room checker gets rules for this: no collision under `Decor`, nothing over a door spot, everything inside the room.

## Order
1. Gear room look in room 03 only. Yasin plays it.
2. The rest of floor 1, after Yasin's OK and with their changes.
3. Floor 2, then floor 3.

## Checks
Room checker on every changed room, a headless smoke run, and a screenshot of every room looked at by Claude. For room 03 also a screenshot during a fight, to see that bullets and pickups stay clear.

## References
- [Venice clock tower machinery](https://torreorologio.visitmuve.it/en/layout-and-collections/): iron frame, wheels, loose clock face, grates (gear room)
- [Clockmaker's workshop, painting](https://commons.wikimedia.org/wiki/File:Uhrmacherwerkstatt_-_Paul_Segisser_-_Augustiner_M_Freiburg.png) and [movements in wall boxes, Bursa](https://commons.wikimedia.org/wiki/File:Bursa_Geyve_Han_Clockmaker_in_2018_9831.jpg) (workbench room)
- [Al-Jazari's castle clock](https://commons.wikimedia.org/wiki/File:Clock_of_al_Jazari_before_1206.jpg): arches, bands of lamps, musicians (floor 3)
- [Leonardo flying machine model](https://commons.wikimedia.org/wiki/File:Leonardo_flying_machine.JPG) (model workshop) and [an astrolabe](https://commons.wikimedia.org/wiki/File:Islamic_Astrolabe_(28417763470).jpg) (astronomers); no good armoury or timber store pictures turned up, those are from general knowledge

## Left to the builder
Exact pieces, sizes and positions within the table and the rules.
