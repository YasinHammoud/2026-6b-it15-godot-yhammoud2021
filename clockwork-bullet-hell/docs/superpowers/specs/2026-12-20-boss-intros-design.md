# Boss intros (Dec 20, approved by Yasin)

**Why:** you walked into a boss room, a name flashed, and the first shots came 1.5 s later, often
before the boss was even on screen. Every boss gets a short entrance that shows who it is and
hints at its main attack.

**Decided by Yasin:** every run, always skippable, black bars and more effects "to make it look good".

**What happens (about 3.5 s):** bars slide in, the camera moves to the boss and zooms in, the
edges go dark, dust drifts. The boss does its move. Its name slams in with a shake, a brass line
grows under it and the codex line types itself into the lower bar. Then all of it leaves and the
fight starts; the boss bar appears now.

| Boss | Move |
|---|---|
| Mainspring | winds itself tighter, shakes, springs back |
| Da Vinci Tank | the turret turns once round and stops on you |
| Ornithopter | three wing beats, a gust blows at you |
| Giant Crossbow | the bow swings to you, the string creaks back, no shot |
| Elephant Clock | the ball rolls down and rings the cymbal, no bullets |
| Musical Boat | the four players join in one by one, then all at once |
| Master Mechanism | the dial lights up numeral by numeral, then it says its first line |

**Rules:** nobody moves, shoots or is hurt meanwhile. `interact` or `dash` skips, but not in the
first 0.4 s (dashing through the door must not skip it). No intro in the Test Arena. The duel's
entrance stays. Flashes and shakes follow the accessibility settings.

**Approaches:** one shared `BossIntro` that every boss adds its own move to (picked: one place to
fix things, every boss still its own); seven separate scenes (everything fixed seven times); only
camera and name (quick, but all the same).

**How:** `BossIntro` is placed in every stage. It freezes player and boss, builds one tween,
calls `Boss.play_intro(intro)` for the move and gives everything back. Skipping runs the rest of
the tween at once, so every move must end in the boss's normal pose.
