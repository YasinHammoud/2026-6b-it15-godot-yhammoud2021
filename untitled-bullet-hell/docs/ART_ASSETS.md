# Replacing sprites

Gameplay loads separate PNG files from `assets/pixel/`. Draw your own art in any image editor and replace the matching file; no gameplay code changes are needed.

| File | Current canvas |
| --- | ---: |
| `player_body.png` | 32×40 |
| `staff.png` | 28×10 |
| `rimebound_warden.png` | 80×80 |
| `floor_a.png`, `floor_b.png`, `wall.png` | 32×32 each |
| `staff_bolt.png` | 16×10 |
| `ice_shard.png`, `ember_orb.png` | 16×16 each |
| `frost_blast.png` | 24×16 |
| `ice_crystal_prop.png` | 40×40 |
| `broken_pillar_prop.png` | 48×48 |
| `rubble_prop.png` | 40×28 |

Keep the filenames and canvas sizes for a drop-in replacement. Use transparent PNG backgrounds for characters, props, and projectiles; tiles should fill their canvas. Godot uses nearest-neighbor filtering for crisp pixels.

The existing files are placeholders. Back them up before replacing. `tools/generate_visual_slice.gd` only writes sample versions to `tools/generated_visual_slice/`; it does not overwrite your active sprites. Replacing spritesheets or changing canvas sizes requires updating the gameplay references/layout separately.
