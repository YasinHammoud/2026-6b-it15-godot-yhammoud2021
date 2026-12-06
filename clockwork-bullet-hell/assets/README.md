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

## Sprites (`assets/sprites/`)

| File | Size | Pivot | Used by | Notes |
|---|---|---|---|---|
| `player/player.png` | 16x16 | centre | `scenes/player/player.tscn` (Body) | Top-down, does not rotate. |
| `player/shield.png` | 24x24 | centre | `scenes/player/player.tscn` (Shield) | Ring around the player while a Brass Shield is active. |
| `guns/brass_pistol.png` | 16x10 | left edge, 4 px from top | `scenes/guns/gun.tscn` | Draw it pointing **right**. The pivot is the hand; the muzzle is at x=16. The game flips it when aiming left. |
| `enemies/cog_turret.png` | 32x32 | centre | `scenes/enemies/cog_turret.tscn` (Body) | Slowly spins in game. |
| `enemies/spring_hopper.png` | 16x16 | centre | `scenes/enemies/spring_hopper.tscn` (Body) | Small fast chaser. Does not spin. Hitbox radius is 7 px. |
| `enemies/steam_mortar.png` | 28x28 | centre | `scenes/enemies/steam_mortar.tscn` (Body) | Slow and tanky. Spins very slowly. Hitbox radius is 13 px. |
| `bullets/player_bullet.png` | 6x6 | centre | `scenes/bullets/player_bullet.tscn` | Rotated to face its flight direction (right = forward). |
| `bullets/player_bullet_charged.png` | 8x8 | centre | `scenes/bullets/player_bullet.tscn` (`charged_texture`) | Used for Gearheart shots, which pierce and deal double damage. |
| `bullets/enemy_bullet.png` | 8x8 | centre | `scenes/bullets/enemy_bullet.tscn` | Same as above. Tinted blue while time is slowed. |
| `watches/pocket_bellows_blast.png` | 64x64 | centre | `scenes/watches/pocket_bellows_blast.tscn` | Scaled up to the blast radius and faded out, so draw one full ring. |
| `watches/tempo_regulator_pulse.png` | 64x64 | centre | `scenes/watches/tempo_regulator.tscn` | Pulses once per second around the player while time is slowed. |
| `watches/gearheart_burst.png` | 32x32 | centre | `scenes/watches/gearheart.tscn` | Short burst on the player when Gearheart is used. |
| `bosses/mainspring.png` | 64x64 | centre | `scenes/bosses/mainspring.tscn` (Body) | Spins, faster in later phases. Hitbox is a 26 px radius circle. |
| `bosses/davinci_tank_hull.png` | 56x56 | centre | `scenes/bosses/davinci_tank.tscn` (Body) | Round wooden war machine seen from above, drawn over the cannons. Does not rotate. Hitbox is a 28 px radius circle. |
| `bosses/davinci_tank_cannons.png` | 88x88 | centre | `scenes/bosses/davinci_tank.tscn` (Turret/Cannons) | Ring of 8 cannons pointing outward (first one to the right). The turret turns; volleys leave from the muzzles at 40 px. |
| `bosses/ram_warning.png` | 96x12 | left-centre (offset 78,0) | `scenes/bosses/davinci_tank.tscn` (RamWarning) | Arrow pointing right; rotated to the ram direction and shown only while the tank winds up. |
| `rooms/floor_tile.png` | 64x64 | top-left | `scenes/rooms/room_base.tscn` (Floor) | Tiled across the floor, so it must tile seamlessly. |
| `rooms/wall_tile.png` | 16x16 | top-left | `scenes/rooms/room_base.tscn` (Walls), `low_wall_h.tscn`, `low_wall_v.tscn` | Tiled along all four walls (walls are 16 px thick) and the 96x16 cover walls inside rooms. |
| `rooms/door_locked.png` | 32x16 | centre | `scenes/rooms/door.tscn` | Exit door in the top wall while enemies are alive. |
| `rooms/door_open.png` | 32x16 | centre | `scenes/rooms/door.tscn` | Same door once the room is cleared. The player walks up through it. |
| `rooms/pillar.png` | 24x24 | centre | `scenes/rooms/pillar.tscn` | Solid cover; blocks bullets. |
| `pickups/tick_refill.png` | 12x12 | centre | `scenes/pickups/tick_refill.tscn` | Restores 1 tick. Bobs up and down in game. |
| `pickups/power_spring.png` | 12x12 | centre | `scenes/pickups/power_spring.tscn` | Damage boost. |
| `pickups/brass_shield.png` | 12x12 | centre | `scenes/pickups/brass_shield.tscn` | Blocks the next hit. |

## Wristwatch HUD (`assets/ui/wristwatch/`)

| File | Size | Pivot | Notes |
|---|---|---|---|
| `face.png` | 64x64 | centre | Strap, case, bezel and dial. Leave the dial area plain: ticks and hands sit on top. |
| `tick_lit.png` | 3x6 | top centre | One full HP pip. Draw it as the 12 o'clock tick: the top edge is the outer rim and it reaches down toward the centre. The 12 tick sprites are placed and rotated in `ui/hud/hud.tscn`. |
| `tick_dim.png` | 3x3 | top centre | One empty HP pip. Same rules as `tick_lit.png`. |
| `hand_hour.png` | 2x14 | bottom centre | Points at the current HP. Draw it pointing **up**. |
| `hand_second.png` | 2x20 | bottom centre | Decorative ticking hand. Draw it pointing **up**. |
| `hub.png` | 5x5 | centre | Cap over the centre of the hands. |

The outer end of each tick sits 22 px from the dial centre. If your dial is a different size,
move the `Tick01`..`Tick12` nodes in `ui/hud/hud.tscn`.

## Watch icons (`assets/ui/watches/`)

| File | Size | Pivot | Notes |
|---|---|---|---|
| `pocket_bellows.png` | 16x16 | top-left | Shown in the HUD next to the active watch's name. |
| `tempo_regulator.png` | 16x16 | top-left | Same. |
| `gearheart.png` | 16x16 | top-left | Same. |

## Boss health bar (`assets/ui/boss_bar/`)

| File | Size | Pivot | Notes |
|---|---|---|---|
| `under.png` | 200x8 | top-left | Empty bar / frame, always shown. |
| `fill.png` | 200x8 | top-left | Full bar. It gets cropped from the right as the boss loses HP. |

## Main menu (`assets/ui/menu/`)
| File | Size | Pivot | Used by | Notes |
|---|---|---|---|---|
| `menu_background.png` | 640x360 | top-left | `ui/menu/main_menu.tscn` (Background) | Full-screen background. The title is a Label for now and the buttons use the default theme. |
