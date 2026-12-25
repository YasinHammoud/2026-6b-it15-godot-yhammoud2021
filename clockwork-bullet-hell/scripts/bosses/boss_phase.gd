class_name BossPhase
extends Resource
## One phase of a boss fight. A phase starts when the boss's HP fraction
## drops to `start_fraction` or below (first phase: 1.0).

@export_range(0.0, 1.0) var start_fraction: float = 1.0
## Side-to-side sway speed.
@export var move_speed: float = 40.0
## How fast the boss sprite spins (radians per second), for show.
@export var spin_speed: float = 0.6
@export var attack: AttackData
@export_group("Ram")
## Seconds between rams (0 = this boss never rams). Used by the Da Vinci Tank.
@export var ram_interval: float = 0.0
## Warning time before a ram: the boss stops and shows where it will go.
@export var ram_telegraph: float = 0.9
@export var ram_speed: float = 260.0
@export var ram_time: float = 1.0
## Bullets in the ring that bursts from the wall it rams into (0 = none).
@export var ram_ring: int = 0
## Damage when the boss runs into the player while ramming (or lands on them).
@export var contact_damage: int = 1
@export_group("Second attack")
## Fired at the same time by the boss's extra emitters (the Giant Crossbow's arm tips, the Elephant Clock's rider).
@export var extra_attack: AttackData
@export_group("Flight")
## Ornithopter: seconds in the air per flight (0 = never takes off).
@export var fly_time: float = 0.0
@export var fly_speed: float = 120.0
## Seconds before it swaps between following the player and circling them.
@export var fly_switch_time: float = 1.4
## Distance from the player while circling.
@export var circle_radius: float = 80.0
## How fast it can change direction in the air (px/s per second).
@export var fly_turn: float = 420.0
## Seconds between two bombs dropped while flying.
@export var bomb_interval: float = 0.6
## Bullets in the ring each bomb bursts into.
@export var bomb_ring: int = 6
## Seconds the shadow marks the landing spot before it lands.
@export var land_telegraph: float = 0.9
## Seconds on the ground (firing `attack`) before it takes off again.
@export var ground_time: float = 3.0
## How hard wing gusts bend player bullets while landed (0 = no gusts).
@export var gust_strength: float = 0.0
@export_group("Giant bolts")
## Giant Crossbow: seconds between giant bolts (0 = none).
@export var bolt_interval: float = 0.0
## Bolts per shot, spread `bolt_spread_degrees` apart.
@export var bolt_count: int = 1
@export var bolt_spread_degrees: float = 18.0
@export var bolt_speed: float = 420.0
@export var bolt_damage: int = 2
## Wind-up before the bolts fly: the bow stops, draws its string and glows.
@export var bolt_telegraph: float = 1.0
@export_group("Chime")
## Elephant Clock: seconds it walks between two chimes.
@export var chime_interval: float = 3.0
## How long the ball rolls down before it strikes the cymbal (the warning).
@export var chime_telegraph: float = 0.9
## Rings of `attack.ring_count` bullets per chime, and the pause between them.
@export var chime_rings: int = 2
@export var chime_ring_gap: float = 0.5
## Every this many chimes is the thirteenth: two rings of `thirteenth_count` at once (0 = never).
@export var thirteenth_every: int = 0
@export var thirteenth_count: int = 26
@export var thirteenth_telegraph: float = 1.4
@export_group("Chime balls")
## Elephant Clock: most balls rolling through the room at once; one is thrown per chime (0 = none).
@export var ball_limit: int = 2
@export var ball_speed: float = 80.0
## Damage that breaks a ball.
@export var ball_hp: int = 8
## Bullets in the ring every ball fires with each chime (twice on the thirteenth).
@export var ball_ring: int = 8
@export_group("Song")
## Musical Boat: seconds per beat, and beats in one song before it starts over.
@export var beat_time: float = 0.6
@export var song_beats: int = 8
## Share of every beat in which the notes move; the rest of it they hang still.
@export_range(0.1, 1.0) var move_share: float = 0.65
@export var song_parts: Array[SongPart] = []
## Every this many songs ends in an encore (0 = never): the notes glow for `encore_hold`
## seconds, then fly at the player at `encore_speed` times their speed.
@export var encore_every: int = 0
@export var encore_hold: float = 1.0
@export var encore_speed: float = 1.2
@export_group("Workbench")
## Toolmaker: seconds between two hammer attacks, and strikes in a row per attack.
@export var hammer_interval: float = 2.6
@export var hammer_hits: int = 1
## Seconds the mark shows where it lands, and how far the arm reaches.
@export var hammer_warning: float = 0.6
@export var hammer_reach: float = 210.0
## Places in the ring of every strike, how many gaps it has and how many places each gap takes.
@export var hammer_ring: int = 24
@export var hammer_gaps: int = 3
@export var hammer_gap_size: int = 2
## Seconds between two throws, gears per throw and the angle between them.
@export var gear_interval: float = 4.0
@export var gear_count: int = 1
@export var gear_spread_degrees: float = 25.0
@export var gear_warning: float = 0.5
@export var gear_speed: float = 260.0
## Seconds a gear stays in the wall before it flies back.
@export var gear_stick_time: float = 1.0
## Both arms may attack at the same time.
@export var arms_together: bool = false
## Seconds between the starts of two builds (0 = it builds nothing) and how long one takes.
@export var build_interval: float = 0.0
@export var build_time: float = 5.0
@export var build_hp: int = 10
## Plates used at once, and most helpers (finished or not) at the same time.
@export var build_plates: int = 1
@export var helper_limit: int = 2
@export_group("Loose gears")
## Loose Gears: seconds until two gears look for each other again.
@export var mesh_interval: float = 2.5
## How long two gears grind before they burst apart (the warning).
@export var mesh_time: float = 0.5
## Bullets per ring where they met, and rings at once.
@export var mesh_ring: int = 14
@export var mesh_rings: int = 1
## Seconds between charges (0 = none), gears per charge, the warning and the speed.
@export var charge_interval: float = 0.0
@export var charge_count: int = 1
@export var charge_warning: float = 0.5
@export var charge_speed: float = 280.0
@export_group("Sword and cart")
## Mechanical Knight: seconds between two sword attacks on foot.
@export var slash_interval: float = 2.4
## Warning before a slash or thrust, and before every further swing of a combo.
@export var sword_warning: float = 0.5
@export var combo_warning: float = 0.3
## Swings in a row (the third goes all the way round) and the rest after them.
@export var combo_swings: int = 1
@export var sword_recover: float = 0.5
## Bullets per half circle, per full circle and per thrust.
@export var slash_bullets: int = 9
@export var spin_bullets: int = 18
@export var thrust_bullets: int = 5
## Thrusts in a row, each aimed anew, and how fast it lunges on foot.
@export var thrust_count: int = 1
@export var lunge_speed: float = 260.0
## On foot it keeps walking at the player this fast while it slashes.
@export var slash_step: float = 0.0
## The cart breaks when this phase starts: back on foot, and furious.
@export var breaks_cart: bool = false
@export_group("Water wheel")
## Water Wheel: how fast the water carries the player along its slant, px/s (they walk 120,
## 80 when soaked).
@export var current_speed: float = 60.0
## The middle band flows against the other two.
@export var split_river: bool = false
## Bullets in the water are carried at this share of that speed (0 = not at all).
@export var bullet_drift: float = 0.0
## Seconds until the wheel turns round, and how long everything stands still before that.
@export var turn_interval: float = 8.0
@export var turn_warning: float = 0.6
## Seconds between buckets, buckets at once (2 = one to each side), the warning, drops each.
@export var bucket_interval: float = 1.2
@export var bucket_sides: int = 1
@export var bucket_warning: float = 0.4
@export var bucket_drops: int = 6
## Seconds between waves, rows per wave, the warning, the gaps' width and the speed as a
## share of `attack.bullet_speed`.
@export var wave_interval: float = 6.0
@export var wave_count: int = 1
@export var wave_warning: float = 0.5
@export var wave_gap: float = 90.0
@export var wave_speed: float = 0.85
## Every this many turns all buckets empty at once (0 = never), and their drops.
@export var flood_every: int = 0
@export var flood_drops: int = 20
## On foot it thrusts when the player is further away than this.
@export var thrust_distance: float = 130.0
## Radians per second. At 70 px the player runs round it with about 1.7.
@export var shield_turn_speed: float = 0.8
@export var ride_speed: float = 190.0
## The wheels turn to the next lane for this long (the warning).
@export var ride_turn_time: float = 0.5
@export_group("Ball Tower")
## Balls on the track at once, turns per round, and seconds for the first and the last turn.
@export var tower_balls: int = 1
@export var tower_turns: float = 4.0
@export var tower_first_turn: float = 2.4
@export var tower_last_turn: float = 1.4
## Seconds between two bullets of a ball.
@export var tower_fire_gap: float = 0.25
## Seconds of the lift, and how long before its end the bell rings (the warning).
@export var tower_lift: float = 1.5
@export var tower_bell: float = 0.5
@export_group("Siege Tower")
## Seconds shut (it rolls at `move_speed`, armoured), the flaps' rattle (the warning) and open.
@export var siege_shut_time: float = 4.5
@export var siege_rattle: float = 0.6
@export var siege_open_time: float = 4.0
## Seconds between two rows while shut and while open (0 = none), and the slits' warning glow.
@export var siege_row_gap: float = 1.5
@export var siege_open_row_gap: float = 0.0
@export var siege_row_warning: float = 0.5
## Helpers per opening, and the most of them alive at once.
@export var siege_helpers: int = 2
@export var siege_helper_limit: int = 4
@export_group("Combination Chest")
## Seconds the dials turn, how fast (radians per second) and the time between their shots.
@export var chest_dial_time: float = 6.0
@export var chest_dial_speed: float = 1.1
@export var chest_fire_gap: float = 0.4
## All dials line up on the player: the warning, how long before the shot the aim stays put,
## the block of bullets, how many blocks, and the warning before a further one.
@export var chest_warning: float = 0.7
@export var chest_lock: float = 0.15
@export var chest_volley: AttackData
@export var chest_volleys: int = 1
@export var chest_next_warning: float = 0.5
## Seconds the lid stands open, and the damage it takes then (times).
@export var chest_open_time: float = 2.5
@export var chest_open_damage: float = 2.0
