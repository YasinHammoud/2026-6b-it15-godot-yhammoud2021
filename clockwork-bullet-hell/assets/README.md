# Art assets

All art in the game is plain PNG files in this folder. The current files are
placeholders. To swap in your own art, **overwrite the PNG with the same name**
and Godot will pick it up. No code or scene changes are needed.

- Pixel art, nearest filtering is already on (project setting). Base resolution 640x360.
- Transparent background (PNG with alpha).
- Sizes below are what the placeholders use. You can change a size. Sprites are
  centred on their pivot unless the table says otherwise, so keep the pivot where it says.
- Collision shapes are separate from the art. If you make something much bigger or smaller,
  resize its `CollisionShape2D` in the scene too.

## Palette (`assets/palette/`)

47 colours. 32 come from Yasin's own PNGs (player, floor, wall, brass gun, bullets), tidied:
near-duplicates merged, two added (`FFFFFF` shine, `D88F72` skin shadow). The "From older art"
row keeps 6 key colours of the placeholder art (ivory watch faces, umber and iron blacks,
gunmetal, pewter, velvet purple) plus velvet dark `3D2150` and light `7D4A94`, moss dark `3C4536` and light `84917A` (added Dec 17 for the enemy art). Plaster `948061` and light `A8936F` (neutrals row) and terracotta dark `563229`, mid `6B3F31` and light `84523E` (wood and floor row) were added Dec 17 for the stage 2 tiles. Rows: neutrals, brass, wood and floor, brick and cloth, skin,
older art, enemy bullets, player bullets. Each row has 8 slots; the dark dots are free slots to
grow into (add a colour to the matching row in `palette.gpl` and `palette.hex`).
- `palette.gpl`: GIMP palette, loads in Aseprite, GIMP, Krita, Pixelorama, LibreSprite.
- `palette.hex`: one hex colour per line (Lospec style).
- `palette_swatch.png`: the swatch, one row per group.
- The bullet rows are **reserved**: keep those reds/oranges and blues off characters, floors and walls so bullets always pop.

## Size table (decided Dec 2026: 640x360)

The screen stays 640x360 (scaled 2x/3x/4x/6x to 720p/1080p/1440p/4K). Draw new art at these
sizes and show it at scale 1. Hitboxes are set separately and stay smaller than the art.

| Thing | Canvas | Notes |
|---|---|---|
| Tiles (floor, wall) | 16x16 | Everything on the room grid is a multiple of 16. Doors are 32 wide. |
| Player | 32x32 | Figure about 16 wide and 26 tall, feet near the bottom. Hitbox stays about 6 px radius. |
| Held gun | 16-20 long, 6-10 high | Pointing right, grip at the left. |
| Small enemy (hopper, mine, soldier) | 20-24 | About as big as the player or a bit smaller. |
| Medium enemy (turret, cuckoo, ballista, mortar) | 24-32 | |
| Big enemy | 32-48 | |
| Boss | 64-128 | Mainspring and Da Vinci Tank can grow to about 96. |
| Enemy bullet | 8-12 | Bright, outlined, only the reserved bullet colours. Current 11 px is right. |
| Player bullet | 6-10 | Lighter centre so it reads on the brown floor. |
| Long shots (bolt) | up to 16 long | |
| Pickups | 12-16 | |
| Props (chest, bench, pedestal, stations) | 24-32 | |
| Pillars and cover | 16, 32 or 48 per side | Match the wall art. |

## Room tile sheet (`assets/sprites/tiles/`)

Rooms are painted from one tile sheet so walls don't repeat one texture everywhere.
Draw `tiles_sheet.png` on the 128x80 template `tiles_template.png` (8x5 slots of 16x16);
`tiles_template_guide.png` names every slot and `tiles_assembly_guide.png` shows how the pieces
fit in a room. Paint over the tinted slots; leave spare slots empty.

- **Row 1, floor (F1-F8):** F1 is the main tile and F1-F4 are used most, so keep them calm and
  without a mark that repeats on a grid. F5-F8 are rare details (crack, grate, gear plate, stain).
- **Row 2, wall face upper (FACE UP 1-3, end L, end R):** the front of the top wall and of inner
  walls, seen from the front. Plain bricks, no pipe. The ends are where a face stops at a door.
- **Row 3, wall face base (BASE pipe 1-2, valve, end L, end R):** the bottom row of a wall face,
  where it meets the floor. **The pipe goes here only**, so it runs once along the wall's foot.
- **Row 4, wall top (TOP horiz 1-2, TOP vert 1-2, END left/right/up/down):** the cap of a wall
  seen from above: the top wall's top edge, the side walls and the bottom wall. The ENDs finish a
  wall run at a door gap.
- **Row 5, corners and shadow (CORNER TL/TR/BL/BR, SHADOW under face, SHADOW L/R):** the four
  outer corners and an optional dark strip on the floor under a wall face and along side walls.
- A top wall is three tiles high: TOP cap, FACE UP, BASE. Side and bottom walls show only the cap.

Rooms use it now: `scenes/rooms/room_tileset.tres` points at `tiles_sheet.png`, and every room,
inner wall, pillar and cover wall is painted from it (`scripts/rooms/room_tiles.gd` names the slots).
The `tiles_sheet.png` in the repo is Claude's Dec 17 version: dark oak planks (rare: crack, floor grate,
brass gear inlay, oil stain), warm stone block walls (face 2 cracked, face 3 mossy) with a brass pipe and a
rust-red valve along the foot, and dark stone wall caps with a brass inlay line. The older placeholder made
from the scale-test tiles is kept as `tiles_sheet_old.png` (not used). Draw over `tiles_sheet.png` (or
replace the file) keeping the slot layout and the game picks it up as is.
Slots, left to right as listed above. The ENDs and face ends are named after the side of the run they
finish: END left is the left end of a horizontal run (the gap is to its left), END down the bottom
end of a vertical run. SHADOW L/R lie on the floor next to the left/right wall. Rare floor tiles are switched off for now (`RARE_CHANCE` 0 in `room_tiles.gd`). Pillars are 2x2 tiles (cap row + BASE row), cover walls one row of caps. Stage 2 (Siege Loft) rooms use `tiles_sheet_siege.png`, which has the same slot layout. Stage 3 (Castle Clock) rooms use `tiles_sheet_castle.png`, also the same layout; its valve slot is a bronze water spout.

## Scale test (`assets/sprites/scale_test/`)

Only used by `scenes/dev/scale_test.tscn`: `player.png` (32x32 canvas, figure 16x26),
`floor_tile.png` and `wall_tile.png` (16x16), Yasin's first versions.

## Animations (sprite sheets)

An animated thing is **one PNG sheet**: each row is an animation, each column a frame, no gaps, every frame the canvas size from the table above. Row 0 = idle, row 1 = walk (later: shoot, hurt, death). 4 frames per row for now.
- To swap art: draw the sheet in Pixil with the same frame size and layout and overwrite the PNG.
- More or fewer frames: change `hframes`/`vframes` on the `Body` Sprite2D and the keys in the `Anim` AnimationPlayer (Animation panel).
- Timing lives in the `Anim` node: idle 0.3 s per frame, walk 0.12-0.14 s.

## Sprites (`assets/sprites/`)

| File | Size | Pivot | Used by | Notes |
|---|---|---|---|---|
| `player/player_sheet_v2.png` | 192x96 (6x3 frames of 32x32) | centre | `scenes/player/player.tscn` (Body, `Anim`), `scenes/effects/dash_ghost.tscn` | Redrawn Dec 18 after Yasin's `player.png` (bowler, goggles, red tie): a man in his mid-twenties, calm look, no moustache (Yasin: not angry, not old, not a kid), with a light sage coat so it stands out from the brown floor. Row 0 idle (6, with a blink), row 1 walk (6), row 2 dash: 3 frames to the side (low lunge), 3 frames for up/down (crouch). Faces left, flips toward the mouse or the dash. Hitbox stays a 6 px radius circle at the centre; the reload bar sits above the head. |
| `player/player_sheet.png` | 128x64 (4x2 frames of 32x32) | centre | unused | The older sheet with the brown coat, kept. |
| `player/player.png` | 32x32 (figure 16x26) | centre | (source for the sheet) | Yasin's temporary character from the scale test. Not used by the game any more. |
| `player/shield.png` | 24x24 | centre | `scenes/player/player.tscn` (Shield) | Ring around the player while a Brass Shield is active. |
| `player/reload_bar_under.png` | 16x3 | top-left | `scenes/player/player.tscn` (ReloadBar) | Empty reload bar, shown above the player only while reloading (75% opacity). |
| `player/last_note.png` | 14x11 | centre | `scenes/player/player.tscn` (LastNote) | Claude, Dec 19: brass note and ivory "!" over the player's head while the Encore has one shot left. |
| `player/reload_bar_fill.png` | 16x3 | top-left | `scenes/player/player.tscn` (ReloadBar) | Fill; cropped from the right as the reload progresses. |
| `guns/brass_wheellock.png` | 24x16 | top-left (`centered` off), barrel centre 4 px from the top | `scenes/guns/gun.tscn` | Start gun (Claude, Dec 17): a brass wheel-lock pistol with an oak grip and a small gear lock. Pointing **right**, grip at the left. Shown at scale 1 with `offset` (3, -4); the `Muzzle` marker is at x=27 (the right edge). The game flips it when aiming left. |
| `guns/crossbow.png` | 24x16 | top-left (`centered` off), barrel centre 4 px from the top | `data/guns/crossbow.tres` (gun sprite) | Claude, Dec 17: compact oak hand crossbow with a brass latch and band, a small brass prod at the front and a bolt loaded. Same layout as `brass_wheellock.png` (pointing **right**, grip at the left, shown with `offset` (3, -4)). |
| `guns/encore.png` | 24x16 | top-left (`centered` off), barrel centre 4 px from the top | `data/guns/encore.tres` (gun sprite) | Claude, Dec 19: oak grip, the Peg Drum with ivory pegs as the body, a brass horn for a barrel. Same layout as `crossbow.png`. |
| `guns/brass_pistol.png` | 32x21 | left edge, 4 px from top | (not used any more) | Yasin's start gun drawing, kept. To use it again: point `scenes/guns/gun.tscn` back at it with Sprite2D `scale` 0.75 and `offset` (4, -4).
| `enemies/cog_turret.png` | 32x32 | centre | `scenes/enemies/cog_turret.tscn` (Body) | Brass cog with an ivory face and iron bore, seen from above. Slowly spins in game. |
| `enemies/spring_hopper.png` | 80x40 (4x2 frames of 20x20) | centre | `scenes/enemies/spring_hopper.tscn` (Body, `Anim`) | Steel dome with one eye on a brass spring. Row 0 idle (bob, blink), row 1 walk (hop: crouch, stretch, air, land). Does not spin. Hitbox radius is 7 px. |
| `enemies/steam_mortar.png` | 28x28 | centre | `scenes/enemies/steam_mortar.tscn` (Body) | Iron drum with brass bands and three steam pipes, seen from above. Spins very slowly. Hitbox radius is 13 px. |
| `enemies/cuckoo_house.png` | 24x24 | centre | `scenes/enemies/cuckoo.tscn` (Body) | Timber-framed clock house with a shingle roof and a clock in the gable, always shown. Bullets pass through while the bird is hidden. Hitbox radius is 10 px. |
| `enemies/cuckoo_bird.png` | 12x8 | centre | `scenes/enemies/cuckoo.tscn` (Bird) | Brass bird, shown only while it is out (then it can be hit). Sits 2 px below the house centre, in front of the door. |
| `enemies/spring_mine.png` | 20x20 | centre | `scenes/enemies/spring_mine.tscn` (Body) | Resting mine: iron disc with a brass coil, seen from above. Hitbox radius is 7 px. Also the small-enemy placeholder in the Enemy Tools. |
| `enemies/spring_mine_wound.png` | 20x20 | centre | `scenes/enemies/spring_mine.tscn` (`wound_texture`) | Shown while it winds up before the burst (the sprite also shakes): brighter, tighter coil and brass spikes. |
| `enemies/mine_blast_radius.png` | 64x64 | centre | `scenes/enemies/spring_mine.tscn` (BlastRadius) | Circle filling the whole image; scaled to the blast radius and shown (fading in) during the wind-up. |
| `enemies/ballista.png` | 24x24 | centre | `scenes/enemies/ballista.tscn` (Body) | Oak crossbow on an iron turntable, seen from above. Draw it pointing **right**; it turns to aim. Hitbox radius is 10 px. |
| `enemies/ballista_aim.png` | 64x2 | left-centre | `scenes/enemies/ballista.tscn` (AimLine) | Telegraph line, stretched along x up to the first wall. Blinks just before the shot. |
| `enemies/windup_soldier.png` | 96x48 (4x2 frames of 24x24) | centre | `scenes/enemies/windup_soldier.tscn` (Body, `Anim`) | Tin soldier, velvet coat. Row 0 idle, row 1 walk. Squashes a little while winding. Hitbox radius is 7 px. |
| `enemies/windup_key.png` | 10x6 | centre | `scenes/enemies/windup_soldier.tscn` (Key) | Brass key on its back, 11 px above the centre (9 on the Tin Beetle), behind the body. Spins slowly, fast while winding. Also used by the Tin Beetle. |
| `enemies/tin_beetle.png` | 88x44 (4x2 frames of 22x22) | centre | `scenes/enemies/tin_beetle.tscn` (Body, `Anim`) | Moss-green tin beetle, front view, its key behind the shell. Row 0 idle, row 1 walk (legs in two tripods). Does not spin. Hitbox radius is 7 px. |
| `enemies/table_galleon.png` | 128x128 (4x4 frames of 32x32) | centre | `scenes/enemies/table_galleon.tscn` (Body, `Anim`) | Stage 1, Claude (Dec 25). Golden table ship from above, **bow to the right** (turns to where it goes, clean rotate): plank deck, velvet stern, three ivory sails, five small guns a side. Rows: idle, rolling (fuller sails), port guns out (up in the picture), starboard guns out: the warning, the muzzles blink gold. Hitbox radius is 11 px. |
| `enemies/aerial_screw.png` | 128x64 (4x2 frames of 32x32) | centre | `scenes/enemies/aerial_screw.tscn` (Body, `Anim`) | Stage 2, Claude placeholder (Dec 17). Da Vinci's flying screw: two-tier ivory linen screw with velvet seams on a brass mast over a small wooden platform. Both rows turn the seams (the screw spins); row 1 bobs the other way. Grows a little while winding up. Drawn above cover (`z_index` 2). Hitbox radius is 10 px. |
| `enemies/organ_gun.png` | 40x40 | centre | `scenes/enemies/organ_gun.tscn` (Body) | Stage 2 big enemy, Claude placeholder (Dec 17). Wooden cart from above: wheels at top and bottom, tow bar on the left, iron turntable in the middle. Does not turn. Hitbox radius is 13 px. |
| `enemies/organ_gun_barrels.png` | 32x32 | centre | `scenes/enemies/organ_gun.tscn` (Barrels) | Bank of five iron barrels in a brass frame, **pointing right**, muzzles about 13 px from the centre. Turns to aim (clean rotate), pulls back while winding up. |
| `enemies/pavise_automaton.png` | 112x56 (4x2 frames of 28x28) | centre | `scenes/enemies/pavise_automaton.tscn` (Body, `Anim`) | Stage 2, Claude placeholder (Dec 17). Steel automaton in a velvet tabard with an ivory face plate, front view. Row 0 idle (bob), row 1 walk (legs). Crouches while planting the shield. Keep it plainer than the Mechanical Knight boss. Hitbox radius is 9 px. |
| `enemies/pavise_shield.png` | 32x32 | centre | `scenes/enemies/pavise_automaton.tscn` (Shield) | Tall wooden pavise with a velvet stripe and brass boss on the **right edge** of the canvas (it faces right); the sprite turns round the body towards the player (clean rotate). Flashes when it blocks. |
| `enemies/scythed_chariot.png` | 128x64 (4x2 frames of 32x32) | centre | `scenes/enemies/scythed_chariot.tscn` (Body, `Anim`) | Stage 2, Claude placeholder (Dec 17). Small cart, side view facing right (flips by direction): wooden box with a velvet banner, brass ram head, iron wheel with two steel scythe blades turning with it. Row 0 idle (slow turn), row 1 walk (fast turn). Hitbox radius is 10 px. |
| `enemies/chariot_arrow.png` | 24x9 | left-centre (offset 4,-4, scale 2x1) | `scenes/enemies/scythed_chariot.tscn` (Arrow), `scenes/enemies/mirror_sentry.tscn` (Arrow) | Ivory and brass arrow pointing right; shown while the chariot aims its charge, blinks once it locks. Not red: red stays for bullets. |
| `enemies/mirror_sentry.png` | 112x56 (4x2 frames of 28x28) | centre (placed 5 px lower, so the mirror is the middle) | `scenes/enemies/mirror_sentry.tscn` (Body, `Anim`) | Stage 2, Claude placeholder (Dec 20, 2nd pass). Da Vinci's burning mirror as a head: brass ring, steel glass with a glint, wooden fork, velvet collar, three legs. Row 0 idle (bob), row 1 walk (legs). Brightens before and during the beam. Hitbox radius is 9 px. |
| `enemies/mirror_sentry_line.png` | 64x1 | left-centre | `scenes/enemies/mirror_sentry.tscn` (Line) | Stand-in. Harmless warning line, stretched along x up to the first wall; the arrow on it is `chariot_arrow.png`. Not red. |
| `enemies/mirror_sentry_beam.png` | 64x14 | left-centre | `scenes/enemies/mirror_sentry.tscn` (Beam) | Stand-in. The burning beam, stretched along x up to the first wall; it hurts 7 px to each side of its middle. Bullet oranges, white core. |
| `enemies/drum_major.png` | 112x56 (4x2 frames of 28x28) | centre | `scenes/enemies/drum_major.tscn` (Body, `Anim`) | Stage 2, Claude placeholder (Dec 20, 2nd pass). A toy soldier whose body is the drum: black shako with a velvet plume, pewter face, velvet drum with ivory cord and brass hoops, steel legs. Row 0 idle (bob), row 1 walk. Hitbox radius is 10 px. |
| `enemies/drum_major_sticks.png` | 72x28 (2x1 frames of 36x28) | centre | `scenes/enemies/drum_major.tscn` (Sticks) | Its arms with the drumsticks, drawn over the body: down, then raised (the warning before a beat). |
| `enemies/drum_major_reach.png` | 220x220 | centre | `scenes/enemies/drum_major.tscn` (Reach) | Stand-in. Thin ring on the floor: enemies inside attack more often. Fills the whole image, scaled to `boost_radius` (110 px). |
| `enemies/rocket_hare.png` | 96x120 (4x5 frames of 24x24) | centre | `scenes/enemies/rocket_hare.tscn` (Body, `Anim`) | Stage 2, Claude (Dec 25). Ivory tin hare on brass rollers after Fontana, side view facing right (flips): riveted plate, winding hole, velvet collar, long ears. Rows: idle (ears, blink), walk (ears back, wheels turn), warning (crouched, ears flat), tumble (thrown), down (on its back, wheels up). Hitbox radius is 7 px. |
| `enemies/rocket_hare_rocket.png` | 72x9 (3 frames of 24x9) | centre | `scenes/enemies/rocket_hare.tscn` (Rocket) | Its steel rocket tube **pointing right**: cold, fuse lit (the warning), flame. Turns to the player before it fires (clean rotate). Gold and ivory fire, never bullet orange. |
| `enemies/water_bearer.png` | 112x56 (4x2 frames of 28x28) | centre | `scenes/enemies/water_bearer.tscn` (Body, `Anim`) | Stage 3, Claude placeholder (Dec 19, 3rd pass, built on the first look Yasin liked best). Wind-up human shape with machine parts: brass face, lit eyes in a dark slot, hinged jaw, metal hands and feet; ivory turban, teal robe with a gear window, brass key, hand to the right (flips). Row 0 idle (bob), row 1 walk. Hitbox radius is 9 px. |
| `enemies/water_bearer_jar.png` | 12x12 | centre | `scenes/enemies/water_bearer.tscn` (Jar) | Clay jar with an ivory band, upright; tips over while it pours. |
| `enemies/hour_figure.png` | 112x56 (4x2 frames of 28x28) | centre | `scenes/enemies/hour_figure.tscn` (Body, `Anim`) | Stage 3, Claude placeholder (Dec 19, 3rd pass, built on the first look Yasin liked best). Wind-up human shape with machine parts: brass face, lit eyes in a dark slot, hinged jaw, metal hands and feet; ivory turban, brown robe with a clock face on the chest. Row 0 idle, row 1 walk. Hitbox radius is 10 px. |
| `enemies/hour_figure_hammer.png` | 24x24 | centre (the grip) | `scenes/enemies/hour_figure.tscn` (Hammer) | Iron hammer **pointing up** from the centre of the canvas; raised in the wind-up, swung down on the strike (clean rotate). |
| `enemies/lantern_keeper.png` | 112x56 (4x2 frames of 28x28) | centre | `scenes/enemies/lantern_keeper.tscn` (Body, `Anim`) | Stage 3, Claude placeholder (Dec 19, 3rd pass, built on the first look Yasin liked best). Wind-up human shape with machine parts: brass face, lit eyes in a dark slot, hinged jaw, metal hands and feet; velvet hood and robe with a gear window, brass key. Row 0 idle, row 1 walk. Hitbox radius is 9 px. |
| `enemies/lantern_keeper_lamp.png` | 8x8 | centre | `scenes/enemies/lantern_keeper.tscn` (Lights, six of them) | Brass and ivory oil lamp, harmless while it circles. Not red: it turns into a red shot when it flies off. |
| `enemies/clock_scribe.png` | 40x40 | centre | `scenes/enemies/clock_scribe.tscn` (Body) | Stage 3, Claude placeholder (Dec 19, 3rd pass, built on the first look Yasin liked best). Wind-up human shape with machine parts: brass face, lit eyes in a dark slot, hinged jaw, metal hands and feet; ivory turban, brown robe with a gear window, a page in its lap, seated on a round ivory and brass dial. Does not turn. Hitbox radius is 13 px. |
| `enemies/clock_scribe_pen.png` | 48x7 | centre | `scenes/enemies/clock_scribe.tscn` (Pen) | Reed pen **pointing right** on the right half of the canvas; turns round the centre (clean rotate) and points at the bullet it writes. |
| `enemies/candle_clock.png` | 160x160 (4x4 frames of 40x40) | centre | `scenes/enemies/candle_clock.tscn` (Body) | Stage 3, Claude placeholder (Dec 20, 2nd pass). Al-Jazari's candle clock: brass and teal base with lit eyes and a gear window, ivory candle with hour marks, brass falcon on a perch. Rows are the candle's height (new, then shorter and shorter: how fast it shoots), columns the flickering flame (gold and ivory, never bullet orange). Hitbox radius is 13 px. |
| `enemies/peacock_fountain.png` | 128x96 (4x3 frames of 32x32) | centre | `scenes/enemies/peacock_fountain.tscn` (Body) | Stage 3, Claude placeholder (Dec 20, 2nd pass). Al-Jazari's peacock on its basin: teal bird with a brass crest, beak and gear window, moss green tail with gold and velvet eyes. Rows are the tail (closed, half open, open = the warning), columns the idle bob and the water. Hitbox radius is 10 px. |
| `enemies/moving_egg.png` | 80x60 (4x3 frames of 20x20) | centre | `scenes/enemies/moving_egg.tscn` (Body, `Anim`) | Stage 3, Claude (Dec 25). Al-Rammah's burning egg from above, **pointing right** (turns to where it goes, clean rotate): two pewter pans on a riveted brass seam, two eyes, two wooden tail rods, gold and ivory flame. Rows: idle, moving (bigger flame), burst (the pans gape and glow: the warning). Hitbox radius is 7 px. |
| `enemies/pump_pair.png` | 112x112 (4x4 frames of 28x28) | centre | `scenes/enemies/pump_pair.tscn` (Body, `Anim`) | Stage 3, Claude (Dec 25). One cylinder of al-Jazari's twin pump: pewter boiler with brass bands and a nozzle, pointing right (mirrored in code). Rows: idle, walk, draw (the valve is open: takes double damage), push (2 frames of the pressed-down lid as the warning, 2 of the push). Hitbox radius is 10 px. |
| `enemies/pump_pair_link.png` | 16x5, repeats along x | left end | `scenes/enemies/pump_pair.tscn` (`Link`) | Claude, Dec 25: the leather hose between the two pumps; the light bits run towards the pump that pushes. |
| `enemies/trebuchet.png` | 192x144 (4x3 frames of 48x48) | centre | `scenes/enemies/trebuchet.tscn` (Body, `Anim`) | Stage 2, Claude (Dec 25). A-frame on two wheels, seen from the front; its weight is a crate of stones that peers through a slit. Rows: idle, walk, then single frames: click 1, click 2, click 3 (the crate climbs, the stone lies in the sling), arm swung through. Hitbox radius is 15 px. |
| `enemies/trebuchet_stone.png` | 48x12 (4 frames of 12x12) | centre | `scenes/bullets/trebuchet_stone.tscn` (`Stone`) | Claude, Dec 25: the thrown stone, turning. |
| `enemies/trebuchet_mark.png` | 120x40 (3 frames of 40x40) | centre | `scenes/bullets/trebuchet_stone.tscn` (`Mark`) | Claude, Dec 25: where the stone will land, ivory and gold (never bullet red). The ring closes with each click, the last frame has the cross. |
| `bullets/player_shot_v2.png` | 11x5 | centre | `scenes/bullets/player_bullet.tscn` | Brass pistol shot (Claude, Dec 17, 2nd pass): blue comet, white core, tapering streak, dark outline, pointing right, scale 1. Rotated to face its flight. Hitbox radius 2.5. The first pass `player_shot.png` is kept. |
| `bullets/player_shot_charged_v2.png` | 13x7 | centre | `scenes/bullets/player_bullet.tscn` (`charged_texture`) | Gearheart shot: bigger violet comet with brass gear teeth; pierces, double damage. First pass `player_shot_charged.png` kept. |
| `bullets/enemy_shot_v2.png` | 9x9 | centre | `scenes/bullets/enemy_bullet.tscn` | Every enemy and boss shot: round red orb, orange core, white glint, dark outline (smaller than before, Yasin 12-17). Tinted blue while time is slowed. Hitbox radius 3.0. First pass `enemy_shot.png` kept. |
| `bullets/egg_spark.png` | 44x11 (4 frames of 11x11) | centre | `scenes/bullets/egg_spark.tscn` | Claude, Dec 25: the spark a Moving Egg leaves on the floor, in bullet colours but star-shaped, because it lies still. Two frames flicker, then a smaller one, then an ember that no longer hurts. Hitbox radius 3.0. |
| `bullets/enemy_note.png` | 17x23 | centre (the orb) | `scenes/bullets/enemy_note.tscn` | Claude, Dec 19: the Musical Boat's shot, a red and orange eighth note; only the orb in the middle hurts (radius 3). Always upright. |
| `bullets/enemy_note_glow.png` | 19x19 | centre | `enemy_note.tscn` (Glow) | Ivory and orange ring round the orb, fades in before the encore. |
| `bullets/ballista_bolt_shot_v2.png` | 17x5 | centre | `scenes/bullets/ballista_bolt.tscn` | Oak bolt with a brass band, iron head and red-orange fletching, pointing right, scale 1. First pass `ballista_bolt_shot.png` kept. |
| `bullets/giant_bolt.png` | 40x9 | centre | `scenes/bullets/giant_bolt.tscn` | Claude, Dec 17: Giant Crossbow siege bolt pointing right: iron head, oak shaft, brass bands, red-orange fletching. |
| `bullets/player_bolt.png` | 13x5 | centre | `scenes/bullets/player_bolt.tscn` | Claude, Dec 17: crossbow gun shot, slim player-blue bolt with a white head, violet fletching, dark outline, pointing right. |
| `bullets/player_note.png`, `player_note_charged.png` | 13x17 | centre (the orb) | `scenes/bullets/player_note.tscn` | Claude, Dec 19: Encore gun shot, player-blue eighth note with a white core; the charged one is violet and brass. Always upright. |
| `bullets/shard.png` | 7x5 | centre | the Shrapnel Wheel fitting's shards | Claude, Dec 21: small player-blue splinter with a white tip, pointing right, smaller than `player_shot_v2`. Rotate to face its flight. |
| `bullets/ballista_bolt.png` | 26x7 | centre | (only `scenes/dev/scale_test.tscn`) | Yasin's original, kept. Point the bullet scene back at it (with the old scale) to use it again. |
| `bullets/player_bullet.png` | 15x15 | centre | (only `scenes/dev/scale_test.tscn`) | Yasin's original, kept. Point the bullet scene back at it (with the old scale) to use it again. |
| `bullets/player_bullet_charged.png` | 13x13 | centre | (only `scenes/dev/scale_test.tscn`) | Yasin's original, kept. Point the bullet scene back at it (with the old scale) to use it again. |
| `bullets/enemy_bullet.png` | 11x11 | centre | (only `scenes/dev/scale_test.tscn`) | Yasin's original, kept. Point the bullet scene back at it (with the old scale) to use it again. |
| `watches/pocket_bellows_blast.png` | 64x64 | centre | `scenes/watches/pocket_bellows_blast.tscn` | Gust ring with swirl streaks; scaled up to the blast radius and faded out. |
| `watches/tempo_regulator_pulse.png` | 64x64 | centre | `scenes/watches/tempo_regulator.tscn` | Blue clock-dial ring; pulses once per second around the player while time is slowed. |
| `watches/gearheart_burst.png` | 32x32 | centre | `scenes/watches/gearheart.tscn` | Violet gear burst on the player when Gearheart is used. |
| `watches/mainspring_heart_burst.png` | 32x32 | centre | `scenes/watches/mainspring_heart.tscn` | Blue spiral burst; grows and fades when Mainspring Heart fires its ring. |
| `watches/gyro_drone.png` | 32x16 (2 frames of 16x16, hframes 2) | centre | `scenes/watches/vitruvian_gyro.tscn` | Claude, Dec 17: tiny gold ornithopter companion drone from above, nose up; frame 0 wings spread, frame 1 wings raised. Small player-blue glint on the hub. |
| `watches/gauntlet_blade.png` | 24x12 | centre | `scenes/watches/gauntlet_watch.tscn` (Blade) | Claude, Dec 20: steel gauntlet fist with a brass guard and a short blade pointing **right**; held out in front of you during the lunge. |
| `watches/gauntlet_streak.png` | 16x6 | left middle, repeats sideways | `scenes/watches/gauntlet_watch.tscn` (Streak) | Claude, Dec 20: brass motion streak along the lunge's path, fades after it. |
| `watches/gauntlet_cut.png` | 12x12 | centre | `scenes/effects/gauntlet_cut.tscn` | Claude, Dec 20: ivory slash with brass sparks where a bullet or enemy is cut. |
| `watches/runaway_gear.png` | 32x32 | centre | `scenes/watches/runaway_gear.tscn` (Body/Sprite, clean_rotate) | Claude, Dec 20: chipped brass gear, one tooth gone, inner rim and dark hub; spins as it rolls. |
| `watches/gear_grind.png` | 10x10 | centre | `scenes/effects/gear_grind.tscn` | Claude, Dec 20: brass and ivory sparks where the gear grinds a bullet or hits a wall. |
| `watches/drafting_wall.png` | 36x64 (3 frames of 12x64, hframes 3) | centre | `scenes/watches/drafting_watch.tscn` (Wall, clean_rotate) | Claude, Dec 20: four riveted brass plates standing upright, a ruler edge with ink marks on the left; frames: whole, cracked, badly cracked. |
| `watches/drafting_ruler.png` | 4x64 | centre | `scenes/watches/drafting_watch.tscn` (Ruler) | Claude, Dec 20: the ivory ruler line traced before the wall stands, ink ticks every 4 px. |
| `watches/floodgate_wave.png` | 48x96 (2 frames of 24x96, hframes 2) | centre; the scene shifts it 12 px back so the front sits on the node | `scenes/watches/floodgate.tscn` (Wave, clean_rotate) | Claude, Dec 20: river-teal wave drawn moving **right**, ivory foam on its wavy front, thinning out behind; the two frames ripple. |
| `watches/floodgate_foam.png` | 16x16 | centre | `scenes/effects/floodgate_foam.tscn` | Claude, Dec 20: teal and ivory foam bubbles where the wave breaks on a wall. |
| `watches/castle_chime_wave.png` | 160x160 | centre | `scenes/watches/castle_chime.tscn` (Wave) | Claude, Dec 19: gold and ivory chime ring with two dashed inner rings; scaled so its edge is the reach of the chime, fades at the end. |
| `watches/masters_copy.png` | 192x96, 6x3 frames of 32x32 | centre | `scenes/watches/masters_watch.tscn` (Body) | Claude, Dec 19, final version (Yasin liked the first one): the player's sheet cast in polished brass, lit round eyes, a hinged jaw, the watch ticking in its chest, a wind-up key turning on its back. Same rows as `player_sheet_v2.png` (idle, walk, dash). |
| `watches/masters_copy_fold.png` | 384x32, 12 frames of 32x32 | centre | `scenes/watches/masters_watch.tscn` (Fold) | 0-5 rises out of a brass disc, hat first (5 = standing, eyes dark, empty chest), 6-11 falls apart into gears and its hat. |
| `bosses/mainspring.png` | 64x64 | centre | `scenes/bosses/mainspring.tscn` (Body) | Brass barrel with ratchet teeth around a coiled steel mainspring and an arbor 'eye'. Spins, faster in later phases (the saw teeth show the direction). Hitbox is a 26 px radius circle. |
| `bosses/davinci_tank_hull.png` | 56x56 | centre | `scenes/bosses/davinci_tank.tscn` (Body) | Da Vinci's round war machine seen from above: plank cone, brass band, iron-plated rim, lookout cupola. Drawn over the cannons. Does not rotate. Hitbox is a 28 px radius circle. |
| `bosses/davinci_tank_cannons.png` | 88x88 | centre | `scenes/bosses/davinci_tank.tscn` (Turret/Cannons) | Ring of 8 iron cannons with brass muzzles pointing outward (first one to the right). The turret turns; volleys leave from the muzzles at 40 px. |
| `bosses/ram_warning.png` | 96x12 | left-centre (offset 78,0) | `scenes/bosses/davinci_tank.tscn` (RamWarning) | Brass chevrons pointing right; rotated to the ram direction and shown only while the tank winds up. |
| `bosses/toolmaker.png` | 480x144 (4x2 frames of 120x72) | centre | `scenes/bosses/toolmaker.tscn` (Body, `hframes` 4, `vframes` 2) | Claude, Dec 20: living oak workbench from the front: tool board with clock and turning gears, vice, anvil, candle, drawers and a face with gear teeth. Row 0 idle (blinks), row 1 walk. Arms are separate, shoulders at (-52, 1) and (51, 1). |
| `bosses/toolmaker_arm.png` | 12x13 | left-centre | `toolmaker.tscn` (Hammer/Beam, Tongs/Beam) | One link of the brass scissor arm; tiles to the right, so both ends must match. |
| `bosses/toolmaker_hammer.png` | 32x36 | centre | `toolmaker.tscn` (Hammer/Tool/Maul) | Iron hammer head with brass bands, face down, short handle at the top. |
| `bosses/toolmaker_tongs.png` | 60x26 (2 frames of 30x26) | centre | `toolmaker.tscn` (Tongs/Tool/Claw) | Tongs pointing **right**: closed, open. |
| `bosses/toolmaker_gear.png` | 112x28 (4 frames of 28x28) | centre | `scenes/bosses/bench_gear.tscn`, `toolmaker.tscn` (Held) | Thrown steel gear with a brass hub, 4 steps of one tooth. |
| `bosses/toolmaker_plate.png` | 104x34 (2 frames of 52x34) | centre | `toolmaker.tscn` (Yard plates) | Iron floor plate it builds on: dark, and with its corners lit while building. |
| `bosses/toolmaker_builds.png` | 84x56 (3x2 frames of 28x28) | centre | `scenes/bosses/half_built.tscn` | Half-built helpers in 3 steps, brass wire filled in from below. Row 0 Tin Beetle, row 1 Spring Hopper. Redo it when those two change. |
| `bosses/ball_tower.png` | 64x80 | centre | `scenes/bosses/ball_tower.tscn` (Body) | Claude, Dec 25: miniboss of floor 1. Tapering tower with gears inside, four turns of brass track, plinth with the ball cup. `ball_tower.gd` runs the balls along the drawn track (`TOP` to `BOTTOM`), so keep it in place when redrawing. |
| `bosses/ball_tower_bell.png` | 54x12 (3 frames of 18x12) | centre | `ball_tower.tscn` (Bell) | Rest, swung left, swung right. |
| `bosses/ball_tower_ball.png` | 48x12 (4 frames of 12x12) | centre | `ball_tower.tscn` (Ball1, Ball2) | Teal crystal ball, the shine rolls round. |
| `bosses/siege_tower.png` | 256x80 (4 frames of 64x80) | centre | `scenes/bosses/siege_tower.tscn` (Body) | Claude, Dec 25: miniboss of floor 2. Timber tower with iron corners, battlements and velvet pennants; the frames only turn the wheels. |
| `bosses/siege_tower_flap.png` | 90x40 (3 frames of 30x40) | centre | `siege_tower.tscn` (Flap) | Shut, ajar (rattles), open with its mainspring showing and the ramp down. |
| `bosses/siege_tower_slits.png` | 68x12 (2 frames of 34x12) | centre | `siege_tower.tscn` (Slits) | Dark, and glowing (a row comes). |
| `bosses/combination_chest.png` | 72x56 | centre | `scenes/bosses/combination_chest.tscn` (Body) | Claude, Dec 25: miniboss of floor 3. Teal chest with brass bands on clawed legs, a lock plate with two eyes. |
| `bosses/combination_chest_lid.png` | 64x68 (2 rows of 64x34) | centre | `combination_chest.tscn` (Lid) | Shut; thrown open with velvet inside and the gear works showing. |
| `bosses/combination_chest_dial.png` | 42x21 (2 frames of 21x21) | centre | `combination_chest.tscn` (Dial1 to Dial4, clean rotate) | Ivory dial, notch pointing **right**: dark, and glowing (the volley comes). |
| `bosses/combination_chest_portrait.png` | 76x72 | - | codex | The chest put together, shut. Redo it when a part changes. |
| `enemies/overwound_spring.png` | 16x20 | bottom (offset 0, -8) | `scenes/enemies/parts/overwound_spring.tscn`, codex | Claude, Dec 25: broken spring that sticks out of every overwound enemy, on its `SpringSpot`. |
| `bosses/loose_gear_big.png` | 912x76 (12 frames of 76x76) | centre | `scenes/bosses/loose_gears.tscn` (Big/Wheel) | Claude, Dec 20: steel gear, 16 teeth, brass band, ivory hub (the eye). The 12 frames are a quarter turn, light stays top left, so teeth and spokes must repeat every quarter. Teeth reach 34 px. |
| `bosses/loose_gear_mid.png` | 696x58 (12 frames of 58x58) | centre | (Mid/Wheel) | Claude, Dec 20: brass, 12 teeth, 26 px. |
| `bosses/loose_gear_small.png` | 504x42 (12 frames of 42x42) | centre | (Small/Wheel) | Claude, Dec 20: copper, 8 teeth, 18 px. Also the stand-in for the governor beside the boss bar (`ui/hud/governor_gauge.tscn`) until Yasin draws one. |
| `bosses/loose_gear_eye_big.png`, `_mid`, `_small` | 12x12, 10x10, 8x8 | centre | (Eye) | Claude, Dec 20: pupil, moves in the hub towards the player. |
| `bosses/loose_gear_sparks.png` | 128x32 (4 frames) | centre | (Sparks) | Claude, Dec 20: where two gears grind. Also on the governor gauge. |
| `bosses/loose_gears.png` | 112x92 | centre | `data/bosses/loose_gears.tres` | Claude, Dec 20: codex picture. |
| `bosses/ornithopter.png` | 192x80 (2 frames of 96x80, hframes 2) | centre | `scenes/bosses/ornithopter.tscn` (Body) | Claude, Dec 17: Da Vinci's flapping machine from above, nose **up**: oak hull with iron ribs, brass crank gears in the middle, ribbed canvas batwings on wooden spars, canvas tail fan. Frame 0 wings spread, frame 1 wings raised (flap). |
| `bosses/ornithopter_gust.png` | 768x32 (8 frames of 96x32, hframes 8) | centre | `scenes/bosses/ornithopter.tscn` (Gust/Streak1..3) | Claude, Dec 18: animated wind blowing **right**, loops: one long ribbon that ends in a curl and two short ones, ivory with plaster tails. |
| `bosses/ornithopter_bomb.png` | 12x12 | centre | `scenes/bosses/ornithopter_bomb.tscn` | Claude, Dec 17: round iron bomb with a brass cap and a lit fuse spark (spark uses the reserved orange on purpose; `art_check` flags it). |
| `bosses/bomb_warning.png` | 48x48 | centre | `scenes/bosses/ornithopter_bomb.tscn` | Claude, Dec 17: thin dashed blast-radius ring, 2 px, reserved red/orange (on purpose, telegraph), empty inside. |
| `bosses/giant_crossbow_carriage.png` | 112x64 | centre | `scenes/bosses/giant_crossbow.tscn` (Body) | Claude, Dec 17: wheeled oak siege carriage from above: plank deck, heavy beams with iron bands and corner plates, 4 iron-tyred wheels, brass turntable in the middle, rope windlass with cranks at the back (top). Does not rotate. |
| `bosses/giant_crossbow_bow.png` | 384x128 (4 frames of 96x128) | centre | `giant_crossbow.tscn` (Bow/Sprite, `hframes` 4) | Claude, Dec 17, draw frames Dec 18: the crossbow from above pointing **right** (rotates to aim): oak tiller, laminated prod at x~70-80 with iron tips at about (+22, -58) / (+22, +58) from the centre. Frame 0 string slack and no bolt, 1-2 string coming back, 3 fully drawn to the brass latch at x~30 with the giant bolt loaded. |
| `bosses/giant_crossbow_bow_glow.png` | 384x128 (4 frames of 96x128) | centre | `giant_crossbow.tscn` (Bow/Glow, `hframes` 4) | Claude, Dec 18: 2 px ivory and gold outline around each bow frame, fades in during the wind-up. Redo it when the bow changes. |
| `bosses/mechanical_knight.png` | 224x256 (4x4 frames of 56x64) | centre | `scenes/bosses/mechanical_knight.tscn` (Body, `hframes` 4, `vframes` 4) | Claude, Dec 20: Da Vinci's robot knight from the front: steel and brass, visor, turning gear in the chest, velvet skirt and plume. Row 0 idle, row 1 walk, row 2 entrance (kneels dark, kneels lit, rises, stands), row 3 furious walk (phase 4: wide eyes, glowing gear, steam). Sword and shield are separate. |
| `bosses/knight_sword.png`, `knight_sword_glow.png` | 84x18 | the knight's middle is 2 px right of the left edge | `scenes/bosses/mechanical_knight.tscn` (Sword/Blade, Glow) | Claude, Dec 20: points **right**, tip at 79 px; the glow version fades in as the warning. |
| `bosses/knight_trail.png` | 504x168 (3 frames of 168x168) | centre | `scenes/bosses/mechanical_knight.tscn` (Sword/Trail) | Claude, Dec 20: wedge the blade leaves behind, ends at angle 0; mirrored for the other way round. |
| `bosses/knight_shield.png` | 24x52 | centre (drawn 20 px out) | `scenes/bosses/mechanical_knight.tscn` (Shield) | Claude, Dec 20: shield from above, its outside to the **right**. |
| `bosses/water_wheel.png` | 108x108 | centre | `scenes/bosses/water_wheel.tscn` (Body/Wheel) | Claude, Dec 20: wooden wheel with bronze rims, 8 paddles; looks the same after every eighth of a turn. |
| `bosses/water_wheel_portrait.png` | 132x132 | centre | `data/bosses/water_wheel.tres` `portrait` | Claude, Dec 20: wheel, buckets and stand in one picture for the codex. |
| `bosses/wheel_bucket.png` | 36x20 (2 frames of 18x20) | centre, drawn 6 px lower | `scenes/bosses/water_wheel.tscn` (Body/Buckets) | Claude, Dec 20: bronze bucket, full and empty; hangs upright, tips by rotation. |
| `bosses/wheel_stand.png` | 132x84 | centre | `scenes/bosses/water_wheel.tscn` (Stand) | Claude, Dec 20: the two legs in front of the wheel, axle at (65, 20). |
| `bosses/wheel_splash.png` | 480x20 (4 frames of 120x20) | centre | `scenes/bosses/water_wheel.tscn` (Splash) | Claude, Dec 20: foam where the wheel dips in. |
| `bosses/river_water.png` | 96x32 | top-left, repeats | `scenes/bosses/river_band.tscn` (Water) | Claude, Dec 20: shallow water, shown at 60% so the floor shines through. |
| `bosses/river_foam.png` | 128x48 | top-left, repeats | `scenes/bosses/river_band.tscn` (Foam) | Claude, Dec 20: foam lines that run with the current. |
| `bosses/river_shore.png` | 64x8 | top-left, repeats sideways | `scenes/bosses/river_band.tscn` (ShoreTop, ShoreBottom) | Claude, Dec 20: edge of a band, the dry side up. |
| `bosses/river_arrows.png` | 96x24 | top-left, repeats sideways | `scenes/bosses/river_band.tscn` (Arrows) | Claude, Dec 20 (redrawn for the fix): 4 arrows pointing **right and down** (1 down for 2 across), the way the water flows next; flipped both ways for up and left. |
| `effects/splash_warning.png` | 64x28 | centre | `scenes/bosses/water_wheel.tscn` (River/Splash/Warning) | Claude, Dec 20: half-transparent dark, wet patch under the player before the dry-floor splash lands. |
| `effects/water_splash.png` | 288x48 (4 frames of 72x48) | centre, feet at y 36 (shown 12 px up) | `scenes/bosses/water_wheel.tscn` (River/Splash/Splash) | Claude, Dec 20: the dry-floor splash: gush, impact, ring spreading, ring fading. |
| `bosses/knight_cart_wreck.png` | 84x64 | centre | `scenes/bosses/mechanical_knight.tscn` (Cart/Wreck) | Claude, Dec 20: what is left of the cart in phase 4, lies flat on the floor. |
| `bosses/knight_cart_wheel.png` | 24x24 | centre | `scenes/bosses/mechanical_knight.tscn` (Cart/WheelA, WheelB) | Claude, Dec 20: wheel that rolls off when the cart breaks. |
| `bosses/knight_cart.png` | 252x64 (3 frames of 84x64) | centre | `scenes/bosses/mechanical_knight.tscn` (Cart/Sprite) | Claude, Dec 20: self-propelled cart from above, driving **right**, 3 wheel steps. |
| `bosses/elephant_clock.png` | 448x104 (4 walk frames of 112x104) | centre | `scenes/bosses/elephant_clock.tscn` (Body/Sprite, `hframes` 4) | Claude, Dec 19, after al-Jazari's elephant clock: riveted grey elephant walking **right** (the Body mirrors to the left), velvet cloth with a clock face, gear window, castle with the scribe, teal dome with the falcon, serpent on the left, rider with one metal arm. Frame 0 is standing still. |
| `bosses/elephant_clock_glow.png` | 448x104 (4 frames) | centre | `elephant_clock.tscn` (Body/Glow) | 2 px ivory and gold outline round each walk frame; fades in before the thirteenth chime. Redo it when the elephant changes. |
| `bosses/elephant_clock_ball.png` | 7x7 | centre | `elephant_clock.tscn` (Body/BallPath/Ball) | Brass ball: rolls from the falcon down the serpent onto the cymbal as the warning. |
| `bosses/elephant_clock_cymbal.png` | 18x18 | centre | `elephant_clock.tscn` (Body/Cymbal) | Brass cymbal at (-40, 0); swells before a chime, shakes after it. The rings start here. |
| `bosses/elephant_clock_mallet.png` | 26x26 | centre (the grip) | `elephant_clock.tscn` (Body/Mallet) | Rider's mallet **pointing up** from the centre (clean rotate). |
| `bosses/chime_ball.png` | 72x18 (4 rolling frames of 18x18) | centre | `scenes/bosses/chime_ball.tscn` (Sprite, `hframes` 4) | Claude, Dec 19: brass bell ball with a slot that turns as it rolls. Hitbox radius 8. Keep it brass, not red: it is not a bullet. |
| `bosses/chime_ball_glow.png` | 26x26 | centre | `chime_ball.tscn` (Glow) | Ivory and gold ring round the ball; fades in before it rings. |
| `bosses/musical_boat_hull.png` | 256x72 (2 frames of 128x72) | centre | `scenes/bosses/musical_boat.tscn` (Body/Hull, `hframes` 2) | Claude, Dec 19, after al-Jazari's boat of automatic musicians: curved wooden hull with brass prow heads and a window on the peg cylinder; the frames turn the pegs and the waterline on every beat. Drawn in front of the players. |
| `bosses/boat_drummer.png`, `boat_flutist.png`, `boat_harpist.png`, `boat_tambourine.png` | 52x30 (2 frames of 26x30) | centre | `musical_boat.tscn` (the four players, `hframes` 2) | Wind-up musicians in the stage 3 enemy look (brass face, lit eyes, gear window), frame 0 ready, frame 1 playing. |
| `bosses/musical_boat.png` | 128x84 | centre | `data/bosses/musical_boat.tres` (`portrait`) | Hull and players together, only for the codex. Redo it when they change. |
| `tiles/tiles_sheet.png` | 128x80 | - | `scenes/rooms/room_tileset.tres` | Room tile sheet: floor, walls, corners, shadows (see "Room tile sheet"). Placeholder for now. |
| `tiles/tiles_sheet_siege.png` | 128x80 | - | `scenes/rooms/room_tileset_siege.tres` (stage 2 rooms) | Stage 2 "Siege Loft" tile sheet, same slot layout as `tiles_sheet.png`: muted terracotta floor tiles (rare: crack, worn tile, straw, timber board patch), plaster walls in dark timber frames with a sill beam, a wall lantern and a rope coil, dark timber caps with iron joint plates. |
| `tiles/tiles_sheet_castle.png` | 128x80 | - | `scenes/rooms/room_tileset_castle.tres` (stage 3 rooms) | Claude, Dec 19: Castle Clock tile sheet, same slot layout: dark slate and teal star tiles, sandstone walls with arched niches (lattice, hanging lamp), a teal and bronze tile band along the foot, carved caps with a bronze inlay. |
| `tiles/water_sheet.png` | 192x48 (4 frames of 48x48) | - | `scenes/rooms/water_tileset.tres` (`water_channel.tscn`) | Claude, Dec 19: water basin as a 3x3 tile block with a stone rim (corners, sides, middle), 4 ripple frames left to right. Kept teal-green so the blue bullets stand out. |
| `assets/ui/codex/floor_3.png` | 16x32 | - | `data/codex/floor_3.tres` | Codex picture for floor III, cut from the castle tile sheet. |
| `bosses/mechanism_dial.png` | 528x528 | centre | `scenes/bosses/master_mechanism.tscn` (Dial/Floor) | Claude, Dec 19: the tower clock's dial as a floor. Thirteen places; the hole left of XII is the empty thirteenth. The numerals are separate. |
| `bosses/mechanism_numerals.png` | 432x52 (12x2 frames of 36x26) | centre | `master_mechanism.tscn` (Strike/Numerals), `falling_numeral.tscn` | XII, I to XI. Row 0 dark, row 1 lit (bullet colours: it is about to fire). |
| `bosses/mechanism_barrel.png` | 532x96 (7 frames of 76x96) | centre | `master_mechanism.tscn` (Body) | The pin barrel with its two combs: frames 0-3 turning, 4 standing open and silent, 5 and 6 the door ajar and half open. |
| `bosses/mechanism_mask.png` | 144x46 (4 frames of 36x46) | centre | `master_mechanism.tscn` (Body/Mask) | The old master's face in brass: calm, speaking, awake, dead. |
| `bosses/mechanism_rail.png` | 1620x552 (3 frames of 540x552, each cut in a far and a near half) | centre | `master_mechanism.tscn` (Dial/Rail) | Claude, Dec 19: brass rail that rises round the dial in phase 2. The near half is drawn in front of the player. |
| `bosses/clone_eyes.png` | 9x4 | centre | `master_mechanism.tscn` (Body/Eyes) | Two lit eyes in the dark doorway before the duel. |
| `assets/ui/boss_intro/edges.png` | 640x360 | top-left | `scenes/bosses/boss_intro.tscn` | Claude, Dec 20: dithered dark edges round the boss. |
| `assets/ui/boss_intro/rule.png` | 320x11 | centre | `scenes/bosses/boss_intro.tscn` | Claude, Dec 20: brass line with a cog under the boss's name, grows from the middle. |
| `assets/ui/boss_intro/mote.png` | 2x2 | centre | `scenes/bosses/boss_intro.tscn` | Claude, Dec 20: a speck of drifting dust. |
| `bosses/mechanism_lamp.png` | 20x9 (2 frames of 10x9) | centre | `master_mechanism.tscn` (Ghost/Lamp) | Red lamp, off and on: it is recording. |
| `bosses/mechanism_hand_long.png`, `mechanism_hand_short.png` | 244x23, 156x27 | left centre | `master_mechanism.tscn` (Dial/Hands) | The clock hands, pointing right at rotation 0; their width is their reach. |
| `bosses/mechanism_fall_mark.png` | 48x48 | centre | `falling_numeral.tscn` | Where a numeral lands (warning colours). |
| `bosses/mechanism_pin_line.png` | 486x7 | centre | `master_mechanism.tscn` (PinRows/Line) | Where the pin rows start (warning colours), one dot per pin, 18 px apart. |
| `bosses/master_mechanism.png` | 76x96 | centre | `data/bosses/master_mechanism.tres` (`portrait`) | Barrel and mask together, only for the codex. |
| `bosses/clone_sheet.png` | 192x96 (6x3 frames of 32x32) | centre | `clone_duelist.tscn`, `clone_afterimage.tscn`, `master_mechanism.tscn` (Ghost) | The player's sheet as a brass copy in a velvet coat, recoloured from `player_sheet_v2.png`. Redo it when that changes. |
| `bosses/clone_end.png` | 352x32 (11 frames of 32x32) | centre | `clone_duelist.tscn` (`end_sheet`) | Claude, Dec 19: the beaten clone: hit, sagging, arm low, arm up, arm highest, looks at its hands, going down, kneels, chest open with the gear, last flicker, gone. Made from `clone_sheet.png`. |
| `player/player_take_gear.png` | 160x32 (5 frames of 32x32) | centre | `clone_duelist.tscn` (Taker) | Claude, Dec 19: the player kneels, reaches, holds the gear, stands up with it. Made from `player_sheet_v2.png`; redo it when that changes. |
| `props/left_lantern.png`, `left_satchel.png`, `left_boot.png` | 14x15, 21x15, 15x13 | centre | `top_start_room.tscn` (Props) | Claude, Dec 19: things of earlier visitors. |
| `props/missing_gear.png` | 11x11 | centre | `data/codex/ending.tres` (icon) | Claude, Dec 19: the missing gear on its own. |
| `tiles/tiles_sheet_top.png` | 128x80 | - | `scenes/rooms/room_tileset_top.tres` (the top) | Claude, Dec 19: the original clockwork look seen from inside the clock, same slot layout: dark walnut parquet, iron wall windows on a gear, a pendulum or wood slats, a toothed brass rack along the foot (valve slot: a pinion running on it), iron caps with a minute track like the dial's rim. |
| `assets/ui/codex/story_book.png` | 24x32 | - | `data/codex/summary.tres` | Claude, Dec 20: closed book with a dial on it, the codex page with the whole story. |
| `assets/ui/codex/floor_top.png` | 16x32 | - | `data/codex/floor_top.tres` | Codex picture for the top: a slice of the dial with the numeral I. |
| `rooms/floor_tile.png` | 64x64 | top-left | (not used any more) | The old floor, before the tile sheet. |
| `rooms/wall_tile.png` | 16x16 | top-left | (not used any more) | The old wall, before the tile sheet. |
| `rooms/door_locked.png` | 32x16 | centre | `scenes/rooms/door.tscn` | Door gap seen from above: stone posts at both ends, a barred oak gate with a brass lock plate between. Rotated for side and bottom doors, so the top of the image faces out of the room. |
| `rooms/door_open.png` | 32x16 | centre | `scenes/rooms/door.tscn` | Same posts with the gate gone; only a brass threshold rail. The player walks through. |
| `rooms/pillar.png` | 24x24 | centre | (not used any more) | Pillars are painted from the tile sheet. |
| `pickups/tick_refill.png` | 12x12 | centre | `scenes/pickups/tick_refill.tscn` | Restores 1 tick: little pocket-watch face with one lit tick. Bobs up and down in game. |
| `pickups/power_spring.png` | 12x12 | centre | `scenes/pickups/power_spring.tscn` | Damage boost: compressed brass coil between iron plates. |
| `pickups/brass_shield.png` | 12x12 | centre | `scenes/pickups/brass_shield.tscn` | Blocks the next hit: brass buckler with an iron boss. |
| `pickups/brass_cog.png` | 8x8 | centre | `scenes/pickups/brass_cog.tscn`, HUD has a text counter | Currency dropped by enemies: tiny brass cog. Bobs and flies to the player. |
| `pickups/repair_kit.png` | 12x12 | centre | `scenes/pickups/repair_kit.tscn`, shop pedestal icon | Restores 3 ticks: brass oil can. |
| `rooms/shopkeeper.png` | 192x44 (4 frames of 48x44) | centre, drawn 8 px up | `scenes/rooms/shopkeeper.tscn` (`hframes` 4, `Anim` idle) | Claude, Dec 25: clockwork merchant with a pocket-watch head and clock-hand moustache, ruff, velvet coat and leather apron, tossing a cog before his drawer stall with a striped awning. Solid (blocks walking and bullets). |
| `rooms/shop_pedestal.png` | 20x20 | centre | `scenes/rooms/shop_pedestal.tscn` (Base) | Stone column with a brass top plate that an item for sale floats on; price tag below. |
| `rooms/treasure_chest.png` | 24x18 | centre | `scenes/rooms/treasure_chest.tscn` | Oak chest with brass bands and a clockwork dial lock. |
| `rooms/treasure_chest_open.png` | 24x18 | centre | `scenes/rooms/treasure_chest.tscn` (`open_texture`) | Same chest open: lid flipped back, brass glints inside. |
| `rooms/stopped_clock.png` | 96x72 (3 frames of 32x72) | centre | `scenes/rooms/stopped_clock.tscn` | Tall oak clock with a brass dial and an empty middle for the hand. Frame 0: pendulum hangs still, 1 and 2: it swings. |
| `rooms/secret_crack.png` | 96x16 (3 frames of 32x16) | centre | `scenes/rooms/secret_crack.tscn` (in `room_base.tscn`) | Claude, Dec 20: crack in front of a secret room: hairline, after 1 shot, after 2 shots. Turned like a door: the top of the image faces out of the room. |
| `rooms/secret_dial.png` | 64x64 | centre | `scenes/rooms/secret_1.tscn` | Claude, Dec 20: old clock face with a thirteenth hour scratched in by hand and a broken hand. |
| `rooms/secret_straps.png` | 108x34 | centre | `scenes/rooms/secret_2.tscn` | Claude, Dec 20: three pinned drawings: an arm in straps, a chest harness, cables up to a dial. |
| `rooms/secret_cables.png` | 40x112 | centre | `scenes/rooms/secret_2.tscn` | Claude, Dec 20: cable bundle from a coil on the floor up through the ceiling. |
| `rooms/secret_chair.png` | 96x128 | centre | `scenes/rooms/secret_3.tscn` | Claude, Dec 20: the chair of `master_chair.png`, empty, with open cuffs and loose cables. Redo it when that chair changes. |
| `rooms/wave_bell_frame.png` | 64x58 | centre | `scenes/rooms/wave_bell.tscn` (Frame) | Claude, Dec 20: oak frame with iron braces for the bell room's bell. Its two posts are solid (`bell_post.tscn`). |
| `rooms/wave_bell.png` | 32x34 | 3 px below the top | `scenes/rooms/wave_bell.tscn` (Bell) | Claude, Dec 20: the brass bell with its clapper, swung by code (clean rotate). |
| `rooms/time_lender.png` | 128x42 (2 frames of 64x42) | centre | `scenes/rooms/time_lender.tscn` | Claude, Dec 20: clockwork clerk behind his counter. Frame 1: closed, he is gone, a cloth and a sign. |
| `rooms/stopped_clock_hand.png` | 3x9 | bottom | `scenes/rooms/stopped_clock.tscn` | The clock's only hand, turned by code. |
| `rooms/rest_bench.png` | 32x20 | centre | `scenes/rooms/rest_bench.tscn` | Watchmaker's bench with a vise, gears, a file and a lit brass lamp. |
| `rooms/rest_bench_used.png` | 32x20 | centre | `scenes/rooms/rest_bench.tscn` (`used_texture`) | Same bench after resting: tools boxed away, lamp off. |
| `rooms/stage_lift.png` | 32x32 | centre | (not used any more; replaced by `escapement_stair.png`) | Old lift hatch: brass frame, iron grate, gear hub, arrows pointing down. |
| `rooms/escapement_stair.png` | 192x48 (4 frames 48x48, hframes 4) | centre | `scenes/rooms/escapement_stair.tscn` (in every boss room under `Props/Lift`) | The way up to the next floor: a big brass escapement wheel in an iron housing. Frame 0 jammed (dull wheel, iron pallet fork wedged in its teeth, shown during the whole fight), 1-2 unjamming (fork lifts, wheel turns a notch, teeth fan out into steps), 3 open stair (curved brass steps climbing into a lamp-lit opening). |
| `pickups/sealed_case.png` | 16x16 | centre | `scenes/pickups/sealed_case.tscn` | Brass watch case with a rust-red wax seal, holding a codex folio (a watch blueprint); bobs slowly. Placed in rooms or thrown out by a treasure chest. |
| `rooms/gun_rack.png` | 32x32 | centre | `scenes/hub/workshop.tscn` (Props/GunRack) | Claude, Dec 17: dark oak wall rack with brass corners and pegs, holding a brass pistol (top) and the hand crossbow (bottom). |

## Hazards (`assets/sprites/hazards/`)

| File | Size | Pivot | Used by | Notes |
|---|---|---|---|---|
| `pendulum_pivot.png` | 14x14 | centre | `scenes/hazards/pendulum.tscn` (PivotCap) | Brass gear hub the pendulum hangs from. |
| `pendulum_rod.png` | 4x56 | centre | `scenes/hazards/pendulum.tscn` (Pivot/Arm) | Iron rod with brass collars, one arm long; stretched if `arm_length` isn't 56. |
| `pendulum_blade.png` | 28x16 | centre | `scenes/hazards/pendulum.tscn` (Pivot/Art) | Brass crescent blade with a steel edge. Hitbox 24x12. Tinted red while it hurts. |
| `steam_vent.png` | 36x36 | centre | `scenes/hazards/steam_vent.tscn` (Art) | Flush floor vent: dark iron rosette with 8 slots in a thin brass ring. Danger radius 18. |
| `steam_puff.png` | 160x40 (4 frames of 40x40) | centre | `scenes/hazards/steam_vent.tscn` (Steam, `Anim` "puff" 0.1 s per frame) | Rising steam column, looping; shown while the vent hurts at 60% opacity (Steam `self_modulate`). |

## Wristwatch HUD (`assets/ui/wristwatch/`)

**Every watch has its own design.** Each watch has a folder with the same six files:
`assets/ui/wristwatch/pocket_bellows/`, `tempo_regulator/` and `gearheart/`. The HUD
switches to that folder's art when you switch watches. Overwrite the PNGs in a folder
to redesign that watch. The six files directly in `assets/ui/wristwatch/` are the default,
used when a watch leaves a field empty.

You draw **one** design per watch, not one per HP: the same `tick_lit.png` / `tick_dim.png`
are reused for all 12 ticks, and the hour hand turns to point at the current HP.
A new watch gets its own folder; link the six PNGs in its `data/watches/<watch>.tres`
under "Wristwatch art".

| File | Size | Pivot | Notes |
|---|---|---|---|
| `face.png` | 64x64 | centre | Strap, case, bezel and dial. Leave the dial area plain: ticks and hands sit on top. |
| `tick_lit.png` | 3x6 | top centre | One full HP pip. Draw it as the 12 o'clock tick: the top edge is the outer rim and it reaches down toward the centre. The 12 tick sprites are placed and rotated in `ui/hud/hud.tscn`. |
| `tick_dim.png` | 3x3 | top centre | One empty HP pip. Same rules as `tick_lit.png`. |
| `tick_locked.png` | 5x5 | top centre | A tick the time lender keeps: crossed iron. Shared by all watches (Claude, Dec 20). |
| `hand_hour.png` | 2x14 | bottom centre | Points at the current HP. Draw it pointing **up**. Any size works; the pivot is kept at the bottom centre. |
| `hand_second.png` | 2x20 | bottom centre | Decorative ticking hand. Draw it pointing **up**. Any size works, like the hour hand. |
| `hub.png` | 5x5 | centre | Cap over the centre of the hands. |

**Dec 18 (Claude):** every watch now uses its own `face_v2.png`, `tick_lit_v2.png`, `tick_dim_v2.png`, `hand_hour_v2.png`, `hand_second_v2.png` and `hub_v2.png` in its folder (`pocket_bellows/`, `tempo_regulator/`, `gearheart/`, `mainspring_heart/`, `vitruvian_gyro/`), linked in its `.tres`. Pocket Bellows: brass case between leather bellows folds; Tempo Regulator: wooden metronome body, brass plinth, pendulum weight on top; Gearheart: silver gear-tooth case, dark open dial with gears; Mainspring Heart: gold heart case, velvet dial with a coiled spring; Vitruvian Gyro: canvas batwings and a rotor, parchment dial; Castle Chime (`castle_chime/`, Dec 19): gold case with a teal and gold tile ring, battlements and a falcon on top, serpents at the sides, ivory dial with cymbal rings, teal ticks. The old placeholder copies without `_v2` are kept.

**Dec 20 (Claude), boss-part watches:** each has its own silhouette. `orrery/` (`face`, `tick_lit`, `tick_dim`, `hand_hour`, `hand_second`, `hub`): brass case with a sun knob on top and two crossed orbits behind it whose ends stick out, a brass and a pewter planet on them; night-velvet dial with stars, a dotted orbit and a small planet. `gauntlet_watch/`: steel case with armour plates instead of a strap and two crossed swords behind it (tips up, brass hilts down), ivory dial with an engraved ring, steel ticks, a steel blade as hour hand and a dark red second hand. `runaway_gear/`: brass case with a notched bezel and a leather strap, a steel gear and a smaller brass gear (one tooth missing) meshing behind it, ivory dial with an engraved chipped gear. `drafting_watch/`: the Master Calipers straddle the brass case (steel hinge on top, curved legs hugging the case, tips turned in, a brass thumbscrew), drafting-paper dial with a dotted grid, an ink construction circle and a measured line; a pencil as hour hand and an ink line as second hand. `floodgate/`: a wooden bucket with two iron hoops behind the lower half, a steel bail handle over the top, water spilling over the left rim; a bronze riveted case, the dial always half full of water with a moving surface; a wooden hour hand and a teal second hand.

The outer end of each tick sits 22 px from the dial centre. If your dial is a different size,
move the `Tick01`..`Tick12` nodes in `ui/hud/hud.tscn`.

## Watch icons (`assets/ui/watches/`)

| File | Size | Pivot | Notes |
|---|---|---|---|
| `pocket_bellows_v2.png` | 16x16 | top-left | Redrawn Dec 17 (bellows); Yasin's `<name>.png` originals are kept next to each `_v2`. Shown in the HUD next to the active watch's name, at 32x32 on the watch cards (watch-select and Collectibles) and in the unlock banner. Locked watches show the same icon tinted almost black as a silhouette, so give it a clear outline shape. |
| `tempo_regulator_v2.png` | 16x16 | top-left | Same (brass pocket watch). |
| `gearheart_v2.png` | 16x16 | top-left | Same (gear with a velvet heart). |
| `mainspring_heart_v2.png` | 16x16 | top-left | Same (coiled spring in a velvet heart). |
| `vitruvian_gyro.png` | 16x16 | top-left | `data/watches/vitruvian_gyro.tres`. Claude, Dec 17: gold (tier 3) pocket watch with an ivory dial and a tiny rotor on top. |
| `castle_chime.png` | 16x16 | top-left | `data/watches/castle_chime.tres`. Claude, Dec 19: gold (tier 3) pocket watch with a teal castle wall and a falcon on top. |
| `gauntlet_watch.png` | 16x16 | top-left | `data/watches/gauntlet_watch.tres`. Claude, Dec 20: gold (tier 3) pocket watch with a steel blade and hilt across the ivory dial. |
| `runaway_gear.png` | 16x16 | top-left | `data/watches/runaway_gear.tres`. Claude, Dec 20: gold pocket watch with a chipped gear on the dial and a small steel gear at its shoulder. |
| `drafting_watch.png` | 16x16 | top-left | `data/watches/drafting_watch.tres`. Claude, Dec 20: gold pocket watch with a steel hinge on top and a ruler on the dial. |
| `floodgate.png` | 16x16 | top-left | `data/watches/floodgate.tres`. Claude, Dec 20: gold pocket watch with a bucket handle on top and the dial half full of water. |
| `masters_watch.png` | 16x16 | top-left | `data/watches/masters_watch.tres`. Claude, Dec 19: open gold pocket watch with its one new gear. The HUD set is in `wristwatch/masters_watch/` (`face`, `tick_lit`, `tick_dim`, `hand_hour`, `hand_second`, `hub`): a dark open dial with the works in sight, the bright gear is the one you set. |

## Watch spring and boss parts (`assets/ui/`)

| File | Size | Pivot | Used by | Notes |
|---|---|---|---|---|
| `wind_gauge_under.png` | 16x3 | top-left | `ui/hud/hud.tscn` (WindGauge) | Empty spring gauge under the watch icon (placeholder: copy of the reload bar). |
| `wind_gauge_fill.png` | 16x3 | top-left | same | Fills left to right as the spring winds; full = the ability is free. |
| `wind_gauge_full.png` | 18x5 | top-left | `ui/hud/hud.tscn` (WindFull) | Glowing bar over the gauge (1 px bigger on every side) while the spring is fully wound. |
| `last_enemy_arrow.png` | 13x13 | centre | `ui/hud/last_enemy_arrow.tscn` | Arrow to the last enemy of a room: a brass arrowhead without a shaft (Yasin's pick). Points right; the game turns it (Claude, Dec 22). |
| `run_end_tower.png` | 44x132 | top-left | `ui/hud/run_end_panel.tscn` | The tower on the win and death screen, 4 dark windows at y 39, 65, 91, 117 (Claude, Dec 22; placeholder). |
| `run_end_floor.png` | 12x15 | centre | same | Lit window laid over each floor that was reached. |
| `parts/turret_ring.png` | 16x16 | top-left | `data/parts/turret_ring.tres` | Boss part from The Da Vinci Tank, shown in the unlock banner (placeholder: copy of the Crown Wheel icon). |
| `parts/master_calipers.png` | 16x16 | top-left | `data/parts/master_calipers.tres` | Boss part from The Toolmaker: brass calipers (Claude, Dec 20). |
| `parts/loose_tooth.png` | 16x16 | top-left | `data/parts/loose_tooth.tres` | Boss part from The Loose Gears: a broken brass tooth (Claude, Dec 20). |
| `parts/lifting_bucket.png` | 16x16 | top-left | `data/parts/lifting_bucket.tres` | Boss part from The Water Wheel: half full bronze bucket (Claude, Dec 20). |
| `parts/knights_gauntlet.png` | 16x16 | top-left | `data/parts/knights_gauntlet.tres` | Boss part from The Mechanical Knight: steel glove (Claude, Dec 20). |
| `parts/coiled_mainspring.png` | 16x16 | top-left | `data/parts/coiled_mainspring.tres` | Boss part from The Mainspring, shown in the unlock banner (placeholder: copy of the Tempo Regulator icon). One PNG per boss part. |
| `parts/ornithopter_wing.png` | 16x16 | top-left | `data/parts/ornithopter_wing.tres` | Claude, Dec 17: boss part from The Ornithopter: folded pleated canvas batwing on a wooden spar. |
| `parts/bowstring.png` | 16x16 | top-left | `data/parts/bowstring.tres` | Claude, Dec 17: boss part from The Giant Crossbow: coiled thick bowstring with a brass loop. |
| `parts/falcon_ball.png` | 16x16 | top-left | `data/parts/falcon_ball.tres` | Claude, Dec 19: boss part from The Elephant Clock: polished brass ball with a slot. |
| `parts/peg_drum.png` | 16x16 | top-left | `data/parts/peg_drum.tres` | Claude, Dec 19: boss part from The Musical Boat: wooden cylinder with ivory pegs. |

## Watch fittings (`assets/ui/fittings/`)

| File | Size | Pivot | Used by | Notes |
|---|---|---|---|---|
| `<name>_icon.png` / `<name>.png` for `grasshopper_lever`, `strike_hammer`, `fusee`, `crown_wheel`, `windlass_ratchet`, `cannon_differential` | 16x16 | centre (pickup), top-left (HUD) | `data/fittings/<name>.tres` `icon` | One icon per fitting: on the floor (`fitting_pickup.tscn`, bobbing), on the shop pedestal and in its HUD slot. Redrawn Dec 17 as `<name>_icon.png` (what the .tres uses); Yasin's originals `<name>.png` are kept. |
| `feather_vane_icon.png` | 16x16 | centre (pickup), top-left (HUD) | `data/fittings/feather_vane.tres` `icon` | Claude, Dec 17: brass weather vane with a feather tail (shots curve toward enemies). No Yasin original. |
| `tiller_latch_icon.png` | 16x16 | centre (pickup), top-left (HUD) | `data/fittings/tiller_latch.tres` `icon` | Claude, Dec 17: brass crossbow trigger latch (nut and lever) under a bolt (every 6th shot is a heavy bolt). No Yasin original. |
| `paddle_wheel_icon.png` | 16x16 | centre (pickup), top-left (HUD) | `data/fittings/paddle_wheel.tres` `icon` | Claude, Dec 20: small wooden paddle wheel. |
| `pommel_weight_icon.png` | 16x16 | centre (pickup), top-left (HUD) | `data/fittings/pommel_weight.tres` `icon` | Claude, Dec 20: sword hilt with a heavy brass pommel. |
| `thirteenth_bell_icon.png` | 16x16 | centre (pickup), top-left (HUD) | `data/fittings/thirteenth_bell.tres` `icon` | Claude, Dec 19: brass bell (using the watch fires 13 shots all round). |
| `grace_period_icon.png`, `compound_interest_icon.png`, `penalty_clause_icon.png`, `advance_icon.png`, `double_entry_icon.png`, `final_demand_icon.png` | 16x16 | centre (pickup), top-left (HUD) | `data/fittings/<id>.tres` `icon` | Claude, Dec 20: the time lender's own: hourglass, stacks of coins, contract with a seal, tied purse, open ledger, sealed letter. Purple is his colour. |
| `petard_icon.png`, `rewind_spring_icon.png`, `ticking_lure_icon.png`, `coin_escapement_icon.png` | 16x16 | centre (pickup), top-left (HUD) | `data/fittings/<id>.tres` `icon` | Claude, Dec 21, Balance fittings (placeholders until Yasin redraws): iron petard bolted to a plank with a lit fuse (siege); flat mainspring with rewind arrows; ticking alarm clock; shot going in and a brass cog coming out of an escape wheel. |
| `remontoire_icon.png`, `mantlet_icon.png`, `brass_hoard_icon.png`, `close_gear_icon.png` | 16x16 | centre (pickup), top-left (HUD) | `data/fittings/<id>.tres` `icon` | Claude, Dec 21, Barrel fittings (placeholders): brass balance wheel with a steel hairspring (round, no teeth, so it reads apart from the windlass ratchet); slanted plank mantlet on two wheels with a prop behind and arrows stuck in (siege); pile of three brass cogs (the `pickups/brass_cog.png` shape); small gear in tight corner brackets. |
| `fletched_rounds_icon.png`, `chain_drive_icon.png`, `shrapnel_wheel_icon.png`, `orbit_cam_icon.png` | 16x16 | centre (pickup), top-left (HUD) | `data/fittings/<id>.tres` `icon` | Claude, Dec 21, Gear Train fittings (placeholders): round shot with a feather tail (siege); two shots on a brass chain; shot bursting into 3 shards against a stone wall; shot circling a brass cam on an orbit ring. Shots are steel, not the reserved bullet colours. |
| `grace_note_icon.png` | 16x16 | centre (pickup), top-left (HUD) | `data/fittings/grace_note.tres` `icon` | Claude, Dec 19: small brass note with a slash (dashing through bullets winds the watch). |
| `slot_frame.png` | 16x16 | top-left | `ui/hud/hud.tscn` (FittingIcons) | Empty open slot frame under the wristwatch; the fitting icon is drawn on top, so keep the middle 14x14 clear or dark. |
| `slot_glow.png` | 20x20 | centre on the frame | `ui/hud/hud.tscn` (FittingIcons/Glow) | Ivory and gold ring that pulses on the slot a fitting would go into (Claude, Dec 25). |
| `tuned_mark.png` | 7x7 | centre | HUD, pause screen, `fitting_pickup.tscn` | Small brass bead on the corner of a tuned fitting's icon. |
| `slot_closed.png` | 16x16 | top-left | same | The Gear Train slot on a Brass watch (closed). |

## Workshop (`assets/sprites/workshop/`)

| File | Size | Pivot | Used by | Notes |
|---|---|---|---|---|
| `bench_v2.png` | 48x32 | centre | `scenes/hub/workshop_station.tscn` (Bench in `workshop.tscn`) | Watchmaker's bench: crafting tier 2 and 3 watches (Claude, Dec 17: velvet mat, watch, vise, lamp). Yasin's `bench.png` kept. |
| `watch_rack_v2.png` | 36x32 | centre | `workshop.tscn` (Props/Rack) | Glass cabinet with 4 watches: pick the one watch for the run. Yasin's `watch_rack.png` kept. |
| `codex_lectern_v2.png` | 24x32 | centre | `workshop.tscn` (Props/Lectern) | Lectern with the open codex and a candle: every watch, hints and stats. Yasin's `codex_lectern.png` kept. |
| `rug.png` | 112x64 | centre | `workshop.tscn` (Decor/Rug, z -6) | Velvet rug with a brass border and gear, centre of the floor. |
| `wall_clock.png` | 24x28 | centre | `workshop.tscn` (Decor/WallClock, z -4) | Hangs on the top wall. |
| `wall_shelf.png` | 40x20 | centre | `workshop.tscn` (Decor/WallShelf, WallShelf2 flipped) | Shelf with jars, a gear and a spring on the top wall. Keep wall decor right of x 300: the HUD text covers the left. |
 workshop floor, walls and tower door reuse the room tiles.

## Room decorations (`assets/sprites/decor/<look>/`)

Looks only: "rooms with a job" (design: `docs/superpowers/specs/2026-12-25-room-looks-design.md`). `Sprite2D`s placed by hand
under a room's `Decor` node, no collision. Floor pieces are flat, dark and at `z_index` -8; wall pieces stand in the top wall
(up to 48 px high) at `z_index` -4. Pivot is always the centre. All drawn by Claude, Dec 25; Yasin can replace any file.

| File | Size | Used by | Notes |
|---|---|---|---|
| `armoury/banner.png` | 26x43 | `siege_01`, `siege_03` | Long cloth banner. |
| `armoury/crossbow_rack.png` | 76x40 | `siege_01`, `siege_03` | Three crossbows on a board. |
| `armoury/drill_circle.png` | 224x224 | `siege_01`, `siege_03` | Worn painted circle for sword drill. |
| `armoury/pike_rack.png` | 96x46 | `siege_01`, `siege_03` | Rack of pikes and halberds. |
| `armoury/rope_coil.png` | 30x24 | `siege_01`, `siege_03` | Rope coil, flat from above. |
| `armoury/shield_row.png` | 92x38 | `siege_01`, `siege_03` | Four painted shields. |
| `armoury/straw.png` | 44x20 | `siege_01`, `siege_03` | Loose straw. |
| `astronomers/astrolabe.png` | 42x46 | `castle_06`, `castle_11` | Large bronze astrolabe on the wall. |
| `astronomers/chart_sheets.png` | 42x24 | `castle_06`, `castle_11` | Charts on the floor. |
| `astronomers/instrument_shelf.png` | 84x46 | `castle_06`, `castle_11` | Shelf with small instruments. |
| `astronomers/quadrant.png` | 44x42 | `castle_06`, `castle_11` | Bronze quadrant. |
| `astronomers/star_chart.png` | 224x224 | `castle_06`, `castle_11` | Star chart inlay with rings. |
| `astronomers/star_globe.png` | 46x46 | `castle_06`, `castle_11` | Star globe in a stand. |
| `casting/bellows.png` | 56x42 | `room_02`, `room_04` | Leather bellows on a stand. |
| `casting/hearth.png` | 112x47 | `room_02`, `room_04` | Brick hearth with cold embers (muted brick tones, not bullet orange). |
| `casting/ladle_rack.png` | 64x40 | `room_02`, `room_04` | Iron ladles on a rail. |
| `casting/mould_shelf.png` | 72x44 | `room_02`, `room_04` | Cast gears and mould boxes. |
| `casting/sand_bed.png` | 256x128 | `room_02`, `room_04` | Casting sand in a timber frame with gear moulds. |
| `casting/sand_spill.png` | 44x18 | `room_02`, `room_04` | Spilled sand. |
| `casting/soot.png` | 56x24 | `room_02`, `room_04` | Flat soot mark, in front of a hearth. |
| `gear_room/chain.png` | 56x14 | `room_03`, `room_06`, `room_13`, `room_15` | Dropped chain, lies flat. |
| `gear_room/floor_grate.png` | 288x160 | `room_03`, `room_06`, `room_13`, `room_15` | Iron grate over a pit with dark gears. |
| `gear_room/floor_grate_small.png` | 96x80 | `room_03`, `room_06`, `room_13`, `room_15` | Small grate, also around a pillar. |
| `gear_room/loose_dial.png` | 40x40 | `room_03`, `room_06`, `room_13`, `room_15` | Old cracked dial with one hand left. |
| `gear_room/oil_stain.png` | 40x20 | `room_03`, `room_06`, `room_13`, `room_15` | Flat stain. |
| `gear_room/tower_movement.png` | 144x46 | `room_03`, `room_06`, `room_13`, `room_15` | Tower clock movement in an iron frame: wheels and a rope drum. |
| `gear_room/wall_wheels.png` | 80x44 | `room_03`, `room_06`, `room_13`, `room_15` | Loose wheels hung on the wall. |
| `gear_room/weights.png` | 32x46 | `room_03`, `room_06`, `room_13`, `room_15` | Two iron weights on ropes and pulleys. |
| `lantern_hall/big_lamp.png` | 36x46 | `castle_03`, `castle_09` | One large pierced lamp. |
| `lantern_hall/candle_niche.png` | 56x46 | `castle_03`, `castle_09` | Niche with candles. |
| `lantern_hall/lamp_mosaic.png` | 176x176 | `castle_03`, `castle_09` | Tile mosaic with a lamp. |
| `lantern_hall/lamp_row.png` | 120x40 | `castle_03`, `castle_09` | Row of hanging bronze lamps, dim. |
| `lantern_hall/wax.png` | 32x16 | `castle_03`, `castle_09` | Wax drops. |
| `lantern_hall/worn_tiles.png` | 64x48 | `castle_03`, `castle_09` | Patch of worn tiles. |
| `library/bookshelf.png` | 80x46 | `room_05`, `room_09` | Full bookshelf. |
| `library/bookshelf_ladder.png` | 80x46 | `room_05`, `room_09` | Bookshelf with a ladder. |
| `library/long_carpet.png` | 288x96 | `room_05`, `room_09` | Velvet carpet with gear stars. |
| `library/loose_sheets.png` | 44x26 | `room_05`, `room_09` | Three sheets on the floor. |
| `library/pinned_plans.png` | 72x36 | `room_05`, `room_09` | Drawings pinned to the wall. |
| `library/reading_desk.png` | 48x46 | `room_05`, `room_09` | Desk with an open book and a candle. |
| `library/scroll_rack.png` | 56x46 | `room_05`, `room_09` | Rolled plans in pigeonholes. |
| `maps/big_compass.png` | 42x42 | `siege_05`, `siege_08` | Compass rose on the wall. |
| `maps/campaign_map.png` | 288x176 | `siege_05`, `siege_08` | Large faded campaign map. |
| `maps/globe.png` | 42x46 | `siege_05`, `siege_08` | Globe on a stand. |
| `maps/plan_cabinet.png` | 68x46 | `siege_05`, `siege_08` | Cabinet with wide drawers for maps. |
| `maps/rolled_maps.png` | 46x22 | `siege_05`, `siege_08` | Rolled maps on the floor. |
| `maps/wall_map.png` | 92x40 | `siege_05`, `siege_08` | Framed wall map. |
| `models/air_screw.png` | 48x46 | `siege_04`, `siege_11` | Model of the aerial screw on a stand. |
| `models/canvas_rolls.png` | 68x46 | `siege_04`, `siege_11` | Rolls of canvas on a rack. |
| `models/canvas_scraps.png` | 46x24 | `siege_04`, `siege_11` | Canvas cuttings. |
| `models/glider_model.png` | 96x40 | `siege_04`, `siege_11` | Hanging glider model. |
| `models/string.png` | 44x14 | `siege_04`, `siege_11` | Loose string. |
| `models/wing_frame.png` | 88x40 | `siege_04`, `siege_11` | Bare wooden wing frame. |
| `models/wing_plan.png` | 288x144 | `siege_04`, `siege_11` | Bat wing plan chalked on the floor. |
| `music/cushion.png` | 30x22 | `castle_07`, `castle_08` | Cushion seen from above, flat. |
| `music/drum_niche.png` | 56x46 | `castle_07`, `castle_08` | Drum in an arched niche. |
| `music/flute_rack.png` | 68x38 | `castle_07`, `castle_08` | Flutes on a rack. |
| `music/harp.png` | 46x46 | `castle_07`, `castle_08` | Standing harp. |
| `music/lute_niche.png` | 56x46 | `castle_07`, `castle_08` | Lute in an arched niche. |
| `music/round_carpet.png` | 192x192 | `castle_07`, `castle_08` | Round carpet. |
| `music/song_sheets.png` | 38x22 | `castle_07`, `castle_08` | Song sheets on the floor. |
| `timber/beam_stack.png` | 112x46 | `siege_07`, `siege_09` | Stacked beams, seen from the end. |
| `timber/hoist.png` | 56x46 | `siege_07`, `siege_09` | Pulley with a hook and a hanging beam. |
| `timber/offcuts.png` | 42x22 | `siege_07`, `siege_09` | Small offcuts. |
| `timber/plank_lean.png` | 64x46 | `siege_07`, `siege_09` | Planks leaning on the wall. |
| `timber/plank_walkway.png` | 256x48 | `siege_07`, `siege_09` | Planks laid flat over the tiles. |
| `timber/saw_wall.png` | 76x40 | `siege_07`, `siege_09` | Frame saw and hand saws. |
| `timber/sawdust.png` | 60x26 | `siege_07`, `siege_09` | Flat sawdust. |
| `water_garden/leaves.png` | 36x20 | `castle_04`, `castle_05` | Fallen leaves. |
| `water_garden/plant_arch.png` | 56x46 | `castle_04`, `castle_05` | Arch with a potted plant. |
| `water_garden/planter.png` | 80x42 | `castle_04`, `castle_05` | Long trough with herbs. |
| `water_garden/star_inlay.png` | 176x176 | `castle_04`, `castle_05` | Eight-pointed stone star. |
| `water_garden/wall_fountain.png` | 56x46 | `castle_04`, `castle_05` | Bronze spout and basin in a niche. |
| `water_garden/wet_stone.png` | 52x24 | `castle_04`, `castle_05` | Damp patch. |
| `workbench/drawer_cabinet.png` | 48x46 | `room_07`, `room_14` | Cabinet of small drawers. |
| `workbench/long_bench.png` | 128x46 | `room_07`, `room_14` | Bench with vise, movement and lamp. |
| `workbench/movement_boxes.png` | 72x42 | `room_07`, `room_14` | Wall boxes with small movements. |
| `workbench/paper_scraps.png` | 36x22 | `room_07`, `room_14` | Two notes on the floor. |
| `workbench/shavings.png` | 40x18 | `room_07`, `room_14` | Wood shavings. |
| `workbench/tool_board.png` | 72x40 | `room_07`, `room_14` | Hammer, chisel, saw, tongs, rings. |
| `workbench/work_mat.png` | 240x136 | `room_07`, `room_14` | Dark cloth mat with chalked gear plans. |

## Boss health bar (`assets/ui/boss_bar/`)

| File | Size | Pivot | Notes |
|---|---|---|---|
| `under.png` | 200x8 | top-left | Empty bar: black frame, dark inside, brass end caps. Always shown. |
| `fill.png` | 200x8 | top-left | Copper fill with segment lines. It gets cropped from the right as the boss loses HP. |

## Minimap (`assets/ui/minimap/`)
Drawn at 1x on the minimap and 3x on the big map (Tab), so keep them crisp pixel art. The floor plan scenes also show the cell and icons in the editor.

| File | Size | Pivot | Notes |
|---|---|---|---|
| `cell_seen.png` | 12x9 | top-left | A room next to one you visited, not entered yet (dim). |
| `cell_visited.png` | 12x9 | top-left | A room you have been in. |
| `cell_current.png` | 12x9 | top-left | The room you are in (bright). |
| `link_h.png` | 2x3 | top-left | Door link between two rooms side by side. |
| `link_v.png` | 3x2 | top-left | Door link between two rooms above each other. |
| `icon_start_v2.png` (flag), `icon_shop_v2.png` (cog), `icon_treasure_v2.png` (chest), `icon_rest_v2.png` (moon), `icon_boss_v2.png` (skull), `icon_clock.png` (dial: the stopped clock strikes), `icon_bell.png`, `icon_lender.png` (hourglass), `icon_secret.png` (keyhole) | 7x7 | top-left | Drawn on top of the cell (transparent background). Set as `map_icon` on the room. Redrawn Dec 17; the originals without `_v2` are kept. |
| `icon_exit_v2.png` | 7x7 | top-left | Replaces the boss icon once the boss is dead and the lift is open (set as `map_icon` on `stage_lift.tscn`; placeholder: an up arrow). |

## Main menu (`assets/ui/menu/`)
| File | Size | Pivot | Used by | Notes |
|---|---|---|---|---|
| `panel.png` | 24x24 | 9-slice, 6 px margins | `ui/menu/settings_panel.tscn`, `watch_select_panel.tscn`, `collectibles_panel.tscn` (Frame), `ui/hud/unlock_toast.tscn` | Frame behind the settings, watch-select and Collectibles screens and the unlock banner; stretched, so keep the border within 6 px. The watch cards use the default button theme. |
| `menu_sky_night/_dawn.png` | 640x360 | top-left | `ui/menu/menu_night.tscn`, `menu_dawn.tscn` (Sky) | Claude, Dec 19, all menu layers: few colours on purpose. Night is black, gunmetal and brass, with velvet purple only around the clock; dawn is ivory, plaster and brown. |
| `menu_clouds_night/_dawn.png` | 1280x150 | top-left | same (Clouds) | Flat clouds, the strip wraps round and drifts. |
| `menu_tower_night/_dawn.png` | 640x360 | top-left | same (Tower) | Tower, town and hill, see-through sky. |
| `menu_hands_night/_dawn.png` | 183x61, 3 frames of 61x61 | centre of the clock | same (Hands) | Night: stuck at XIII, the minute hand twitches. Dawn: noon. |
| `menu_gear_big_*.png`, `menu_gear_small_*.png` | 4x3 frames of 41x41 and 27x27 | top-left | same (GearBig, GearSmall) | Turning gears on the tower wall. |
| `menu_you_night/_dawn.png` | 136x34, 4 frames of 34x34 | top-left | same (You) | Seen from behind: with the lantern, at dawn with the kid. |
| `menu_lantern_glow.png` | 72x48 | top-left | `menu_night.tscn` (LanternGlow) | Dithered, half see-through light. |
| `title_logo.png` | 222x63 | top-left | `ui/menu/main_menu.tscn` (Title, TextureRect) | Title logo (Claude, Dec 17): brass CLOCKWORK with gear O's over copper BULLET HELL, built from the bitmap font at 4x/3x. Keep the size or move the buttons. |

## Cursor (`assets/ui/cursor/`)
| File | Size | Hot spot | Used by | Notes |
|---|---|---|---|---|
| `crosshair.png` | 17x17 | middle | `Cursor`, `player.tscn` (Aim) | Open brass watch rim with ivory marks (Claude, Dec 19). |
| `pointer.png` | 18x18 | (1, 1) | `Cursor` | A clock's hour hand, tip up left (Claude, Dec 19). |

## Story (`assets/ui/story/`)
Pictures are 640x360, shown at 1x. The text bar covers the bottom fifth (from y 290 of 360). Claude redrew every picture without people on Dec 22, 2026 (flat colour shapes, no dithering), kept by Yasin: `tower*`, `clock_*`, `machine*`, `bench_*`, `noon_*`, `rest_*`, `dawn_*`, `master_note_v2.png`. **The pictures with people (`wind_*`, `last_*`, and the room behind the dial below) are still the Dec 19 versions: Yasin redraws those, Claude leaves them alone.**

| File | Size | Pivot | Used by | Notes |
|---|---|---|---|---|
| `tower_sky.png` | 640x450 | top-left | `ui/story/intro.tscn` (Tower/Sky) | Night sky, moon, mountains. Moves slower than the tower. |
| `tower_clouds.png` | 1280x260 | top-left | Tower/CloudLayer | Moonlit clouds, see-through, tile sideways without a seam (they drift). |
| `tower.png` | 640x570 | top-left | Tower/World | The tower, town and hill, see-through sky. 1.5 screens high: the page pans up from the door to the clock. Floors from the bottom: workshop, siege loft (timber, crane with a wing), castle clock (horseshoe arches), clock, belfry. |
| `tower_flicker.png` | 640x570 | top-left | Tower/World | Only the pixels that change when the lamps flicker; shown for moments on top of `tower.png`. Redraw it (or hide it) when `tower.png` changes. |
| `tower_gear_big.png` | 768x64 (12 frames of 64x64) | centre | Tower/World | Gear on the wall, one spoke of turning per loop. |
| `tower_gear_small.png` | 288x32 (9 frames of 32x32) | centre | Tower/World | Its small partner, played backwards. |
| `clock_face.png` | 640x360 | top-left | `ui/story/intro.tscn` (Clock) | The great dial close up, centre at (320, 146), cracked at the velvet XIII. |
| `clock_hand_hour.png` | 40x100 | (20, 78) | Clock/World | Points up; rotated by the animation. |
| `clock_hand_minute.png` | 32x140 | (16, 114) | Clock/World | Same. |
| `clock_gear_big.png` | 768x64 (12 frames) | centre | Clock/World | Gear in the dial's opening. |
| `clock_gear_small.png` | 360x40 (9 frames of 40x40) | centre | Clock/World | Its partner, played backwards. |
| `clock_flare.png` | 96x96 | centre | Clock/World/FlareHolder | Velvet flare at the XIII when the clock strikes. |
| `machines_hall.png` | 640x360 | top-left | `ui/story/intro.tscn` (Machines) | The hall behind the dial, moon through the glass. |
| `machine_soldier.png` | 420x232 (3 frames of 140x232) | centre | Machines | All machines: frame 0 asleep, 1 eyes lit, 2 twitch. Dark and cool, eyes glow in frames 1 and 2. |
| `machine_cuckoo.png` | 384x212 (3 of 128x212) | centre | Machines | Cuckoo. |
| `machine_beetle.png` | 420x100 (3 of 140x100) | centre | Machines | Tin Beetle. |
| `machine_mainspring.png` | 372x124 (3 of 124x124) | centre | Machines | The Mainspring, far back. |
| `machine_tank.png` | 480x106 (3 of 160x106) | centre | Machines | Da Vinci's tank, far back. |
| `bench_night.png` | 640x360 | top-left | `ui/story/note_panel.tscn` (Note) | The Bench by candlelight, behind the note. |
| `bench_flicker.png` | 640x360 | top-left | Note | Only the pixels that change when the candle flickers. |
| `bench_flame.png` | 64x24 (4 frames of 16x24) | centre | Note | Candle flame. |
| `bench_dawn.png` | 640x360 | top-left | `ui/story/note_panel.tscn` (Apprentice) | Same bench at dawn: candle burned down, forty marks on the wall. |
| `wind_back_*`, `wind_master_*`, `wind_wires_*`, `wind_watch_*` (`cold`, `warm`) | 640x360 | top-left | `ui/story/ending.tscn` (Winding) | Claude, Dec 19, approved by Yasin. The winding, in night and in morning light. |
| `wind_gear_1-4_*`, `wind_hand_*`, `wind_new_gear.png` | 4x3, 3x1 (160x130), 8x1 (20x20) frames | centre, hand top-left | `ending.tscn` (Winding) | The turning parts. |
| `noon_face.png`, `noon_thirteen.png`, `noon_gear_1-8.png` | 640x360, gears 4x2 frames | top-left, gears centre | `ending.tscn` (Clock) | `clock_face.png` in morning light; the XIII on its own, so it can fade. |
| `rest_hall.png`, `rest_soldier.png`, `rest_gun.png`, `rest_cuckoo.png`, `rest_beetle.png`, `rest_tank.png`, `rest_mainspring.png` | as the intro's `machine*` files, gun 16x220 | as the intro's | `ending.tscn` (Machines) | Relit from the intro. Soldier: awake, eyes out, head down; the gun is separate. |
| `dawn_sky.png`, `dawn_clouds.png`, `dawn_tower.png`, `dawn_gear_*.png`, `dawn_bird.png`, `dawn_smoke.png` | as the intro's `tower*`, bird 4 frames of 13x9, smoke 6 frames of 24x48 | as the intro's | `ending.tscn` (Morning) | The intro's tower at sunrise, with the town awake. |
| `last_room.png`, `last_table.png`, `last_kid.png`, `last_stool.png`, `last_you.png` | 640x360, 640x360, 72x144, 48x66, 5 frames of 220x190 | top-left | `ending.tscn` (Bench) | Claude, Dec 19. The Bench in full morning; `last_you` pulls the stool out. |
| `master_note_v2.png` | 300x150 | top-left | `ui/story/note_panel.tscn` (Paper) | Pinned parchment; the text is a label on top. |
| `note_icon.png` | 16x16 | centre | `data/codex/note.tres` (picture) | Small parchment, the note's icon in the codex. |
| `pages/page_01.png` .. `page_13.png` | 24x32 | centre | `data/codex/pages/page_XX.tres` (picture), also in the toast | The 13 loose pages: torn parchment, one ink sketch each (dial, unowned hour, spring, village, gear, automaton, lantern, man in the clock, pin barrel, unfinished watch, winding key, stairs, XIII), lines of mirror-writing. |

Sprites for the flashback tutorial (`assets/sprites/story/`):

| File | Size | Pivot | Used by | Notes |
|---|---|---|---|---|
| `master_v2.png` | 128x32 (4 frames of 32x32) | centre | `scenes/story/master_inventor.tscn` (Body, `Anim`) | The master, redrawn Dec 18 to match the player: bald with white side hair, long beard, brass spectacles, moss-green coat, leather tool apron. Idle only: 0 rest, 1-2 breathe, 3 blink. |
| `dial_room_night.png`, `dial_room_dawn.png` | 640x360 | top-left | `scenes/story/dial_back_room.tscn` (Night, Dawn) | Claude, Dec 19: the room behind the great dial, before and after sunrise; dawn fades in over night. |
| `dial_room_wires.png` | 640x360 | top-left | `dial_back_room.tscn` (Wires) | The cables from the wheels to the master's arms, drawn over the player. |
| `dial_gear_1.png`, `dial_gear_2.png` | 1032x86, 744x62 (12 frames) | centre | `dial_back_room.tscn` (Gears) | One sixth of a turn. |
| `master_chair.png` | 192x56 (4 frames of 48x56) | centre | `dial_back_room.tscn` (Master/Body) | The master in his chair: rest, breathe, looks up, eyes closed. |
| `dial_room_bench.png` | 144x44 (2 frames of 72x44) | centre | `dial_back_room.tscn` (Bench/Body) | The unfinished watch, without and with the gear. |
| `coat_chair.png` | 32x44 | centre | `dial_back_room.tscn` (Coat/Body) | His coat on a chair. |
| `practice_dummy.png` | 24x24 | centre | `scenes/story/practice_dummy.tscn` (Body) | Practice automaton: brass head, target on the chest, on a stand. Wobbles when hit. |

## UI theme (`assets/ui/theme/`, `assets/fonts/`)

Every menu and panel is styled by one Theme, `ui/theme/clockwork_theme.tres`, set as the project's default (Project Settings > GUI > Theme > Custom). Copper pipes, brass rims and warm lamp-amber highlights; **no neon/cyan** (Yasin, and it would clash with the blue player shots). The images are 9-slice: the corners stay as drawn and the middle stretches, so keep the margin sizes when you redraw them.

| File | Size | 9-slice margin | Used for |
|---|---|---|---|
| `panel.png`, `tab_panel.png` | 32x32 | 10 | Panel, PanelContainer, popups, tooltips; the area under the tabs. Copper pipe frame with brass corner flanges. |
| `button_normal.png`, `button_hover.png`, `button_pressed.png`, `button_disabled.png` | 24x14 | 5 | Buttons and OptionButtons: copper plate with a brass rim; hover is brighter, pressed darker, disabled iron. |
| `focus.png` | 24x14 | 2 | Keyboard/controller focus ring (lamp amber). |
| `tab_selected.png`, `tab_unselected.png`, `tab_hover.png` | 24x14 | 5 | Tabs (settings). |
| `slider_track.png`, `slider_fill.png`, `slider_grabber.png`, `slider_grabber_hover.png` | 12x6, 12x6, 9x12 | 2 | Volume sliders. |
| `check_on.png`, `check_off.png` | 11x11 | - | Check boxes. |
| `arrow_down.png` | 7x5 | - | OptionButton arrow. |
| `bar_under.png`, `bar_fill.png` | 12x8 | 3 | Generic ProgressBar. |

Font: `assets/fonts/clockwork_font.png`, a hand-drawn bitmap font (Dec 17). 16 x 8 grid of 6x10 cells, ASCII 32-126 in order (space top-left), the last cell of row 6 empty, row 7 (Dec 20) Ä Ö Ü ä ö ü ß „ “ ” – — ’ … é ×, row 8 the PlayStation buttons cross, circle, square, triangle (characters U+E000 to U+E007: 2 cells each, 9x9 button in greys with a dark symbol, the text colour turns it brass; drawn after Yasin's sketch), the last 8 cells free, white 5x7 glyphs with a 1 px gap and 2 px descenders. Imported as `font_data_image` with integer scaling, so use font sizes 10, 20, 30... for crisp text. Redraw it in Pixil keeping the grid, or swap `default_font` in the theme.

## Effects (`assets/sprites/effects/`)
| File | Size | Pivot | Used by | Notes |
|---|---|---|---|---|
| `shadow_small.png` | 14x5 | centre | `Shadow` node in the player and enemy scenes | Drop shadow at the feet. Draw it solid; the node makes it 40% see-through. Every enemy has one (scaled up to 1.8x on the big round ones). |
| `death_puff.png` | 24x24 | centre | `scenes/effects/death_puff.tscn` | Smoke puff with flying brass bits; grows and fades when an enemy or boss dies. |
| `mine_blast.png` | 64x64 | centre | `scenes/effects/mine_blast.tscn` | Spring Mine explosion (ragged fire ring, reserved bullet oranges); grows to the blast radius and fades. |
| `pickup_flash.png` | 24x24 | centre | `scenes/effects/pickup_flash.tscn` | Brass sparkle; grows and fades when a pickup is collected. |
| `petard.png` | 48x16 (3 frames of 16x16) | centre | the Petard fitting's dropped bomb | Claude, Dec 21: iron petard on a plank with a lit fuse; the frames only change the fuse spark (loop ~0.1 s per frame). No blast art: reuse an existing burst effect. |
| `ticking_lure.png` | 32x16 (2 frames of 16x16) | centre | the Ticking Lure fitting's decoy | Claude, Dec 21: brass alarm clock on little feet; the striker rocks between the bells with tick marks on that side (swap frames ~0.25 s). |
| `chain_link.png` | 8x5 | centre (left-centre when tiled) | the Chain Drive fitting's chain between two shots | Claude, Dec 21: one ring link plus an edge-on link that crosses the seam, so it tiles seamlessly left to right (`region` + texture repeat, stretch along x only). |
| `dash_dust.png` | 24x12 | centre | `scenes/effects/dash_dust.tscn` | Dust puff at the feet when a dash starts; grows and fades. |
| `muzzle_flash.png` | 42x13, 3 frames of 14x13 | left centre | `scenes/guns/gun.tscn` (MuzzleFlash) | Flash at the gun's muzzle, points right (Claude, Dec 22). |
| `hit_spark.png` | 64x15, 4 frames of 16x15 | left centre | `scenes/effects/hit_spark.tscn` | Sparks where a player bullet hits, flying right; the game turns it (Claude, Dec 22). |

Light and bits of the final boss (Claude, Dec 19), in the same folder: `dial_shade.png` and `dial_dawn.png` (832x704, centre, half transparent; `master_mechanism.tscn` Shade, Dawn), `brass_pin.png` (6x5, `brass_pin.tscn`), `dust_mote.png` (2x2, `dial_back_room.tscn` Dust).

## Audio (`assets/audio/`)
Played by the `AudioManager` autoload by file name. To replace a sound, drop in a file with the same name as `.ogg`, `.wav` or `.mp3` (`.ogg` wins if both exist) and delete the placeholder. A missing file is simply silent. Volumes are on the `Sfx` (-6 dB) and `Music` (-12 dB) buses in `default_bus_layout.tres`. Placeholders are 22 kHz mono and quiet. The `.import` files of the two boss tracks set loop mode Forward, so they loop without a gap.

| File | When it plays |
|---|---|
| (all `sfx/`) | Remixed Dec 20 (Claude) from real recordings and sampled instruments; the recipe of every sound is a line in `docs/sfx/sfx.txt` (sounds without a line there are the older synthesised files; Yasin picked them all by ear). Recordings, all CC0 from opengameart.org: 100 CC0 metal and wood SFX, 100 CC0 SFX, Fantasy Weapons and Apparel (Jan Schupke), 50 RPG sound effects and Interface Sounds (Kenney). Instruments: as in `music/`. `<name>_2`, `<name>_3` are other takes of a sound, picked at random |
| `sfx/shoot` | Player fires (very short, plays a lot) |
| `sfx/hit_enemy` | A player bullet hits an enemy or boss |
| `sfx/enemy_death`, `_2`, `_3` | An enemy or boss dies |
| `sfx/player_hurt` | The player loses a tick (or a shield) to a hit |
| `sfx/reload` | A reload starts |
| `sfx/chime` | The Elephant Clock strikes its cymbal |
| `sfx/mechanism_voice` | The Master Mechanism speaks |
| `sfx/mechanism_pins` | A pin row rolls out (music-box notes) |
| `sfx/mechanism_hand` | The short hand jumps, a numeral lights up |
| `sfx/mechanism_crash` | A fallen numeral hits the dial |
| `sfx/mechanism_record` | The barrel records you, the ghost appears |
| `sfx/mechanism_stop` | The barrel runs down before the duel |
| `sfx/end_bell`, `pins_fall`, `gun_drop`, `copy_tick`, `gear_click`, `copy_stops` | The kill of the final boss, in this order |
| `sfx/great_tick` | The great clock in the room behind the dial |
| `sfx/copy_unfold`, `copy_wake`, `copy_fall` | The Master's Watch copy: it rises, gets the watch, falls apart |
| `sfx/watch_tick`, `watch_wind`, `stool_pull` | The ending's pictures: the master's watch, winding it, the second stool |
| `sfx/note_drum`, `note_tek`, `note_tambourine` | The Musical Boat's drummer, the soft hand drum on every beat, the tambourine |
| `sfx/note_flute_0` to `_15`, `note_harp_0` to `_15` | Single notes of its flute and harp, 0, 5, 10 and 15 half steps above D; `AudioManager.play_note` bends the nearest one to the note it needs |
| `sfx/note_flute`, `note_harp` | One flute note and a full harp chord (the boat's entrance, the Encore gun) |
| `sfx/shield_block` | A player bullet hits the Pavise Automaton's shield |
| `sfx/dash` | Dash starts |
| `sfx/watch_ability` | A watch ability is used |
| `sfx/pickup` | A pickup is collected |
| `sfx/door_open` | A room's exit door unlocks |
| `sfx/room_clear` | The last enemy of a room dies (short rising chime) |
| `sfx/boss_phase` | A boss enters a new phase (and when it dies) |
| `sfx/ram` | The Da Vinci Tank starts its ram |
| `sfx/bow_creak` | The Giant Crossbow draws its string before the giant bolts |
| `sfx/menu_click` | Any main menu button |
| `sfx/unlock` | A watch unlocks, or a folio, boss part or feat is gained |
| `sfx/clock_strike` | The tower clock at the end of the flashback |
| `sfx/wave_bell` | The bell room's bell is rung |
| `sfx/wall_break` | A secret room's wall breaks; its ticking is `watch_tick` |
| `sfx/boss_bars`, `sfx/boss_slam` | Boss entrance: the bars slide in, the name slams in |
| `sfx/win` | The run is won |
| `sfx/game_over` | The run is lost |
| `music/theme` | Menu and everything without a track of its own (Claude, Dec 20, 77 s loop): the final boss's waltz, far away, on music box and strings |
| `music/floor_1`, `floor_2`, `floor_3` + `_hot` | The floors (Claude, Dec 20, 74 to 80 s loops): lute, recorder and harpsichord / horn, harp and field drum / oud, flute and dulcimer. `_hot` is a second layer of the same length that joins in a fight |
| `music/boss_<name>` + `_hot` | The ten floor bosses (Claude, Dec 20, 62 to 96 s loops); `_hot` joins in the last phase. Mainspring: the bass winds up step by step. Toolmaker: a work song, anvil on two and four. Loose Gears: limping five-four. Knight: a canter with horn calls. Water Wheel: a running three-four for harp and dulcimer. Tank: heavy 3+3+2. Ornithopter: fast six-eight. Crossbow: draws for eight bars, then lets go. Elephant Clock: 13/8. Musical Boat: no beat, because its players are the rhythm |
| (all of these) | Scores and how to render them: `docs/music/`. Instruments: MuseScore_General.sf2 (MIT; Frank Wen, Michael Cowgill, S. Christian Collins), played by FluidSynth |
| `music/master_mechanism` | The final boss, phases 1 and 2 (Claude, Dec 19, synthesised, 50 s loop): a grim waltz in D minor with music box, low strings and a ticking clock |
| `music/duel_low` | The duel's last quarter: same length and chords as `duel`, only heartbeat, clock and music box (Claude, Dec 19) |
| `music/ending` | The final boss's waltz, slow and in major, on a music box (Claude, Dec 19, synthesised, 72 s loop) |
| `music/top_ticking` | The top floor instead of music: slow ticking and wind (Claude, Dec 19, 24 s loop) |
| `music/duel` | The duel (Claude, Dec 19, synthesised, 62 s loop): same key, faster, and the music box answers each phrase like a copy |
