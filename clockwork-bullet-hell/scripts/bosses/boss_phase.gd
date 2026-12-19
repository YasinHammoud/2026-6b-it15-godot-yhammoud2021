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
