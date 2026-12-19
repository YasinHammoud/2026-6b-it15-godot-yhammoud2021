class_name MechanismPhase
extends BossPhase
## One phase of the Master Mechanism: the line its voice says and the numbers of its attacks.
## `attacks` run one after another, over and over; the clock hands run next to them.

enum Attack { HOUR_STRIKE, PIN_ROWS, FALLING_NUMERALS, GHOST }

## Said when the phase starts (the pin-barrel copy, in the master's voice).
@export_multiline var line: String = ""
## Track in assets/audio/music/ from this phase on (empty = the one before goes on).
@export var music: StringName = &""
## Ticks the player gets back when the phase starts (a breather before the duel).
@export var player_heal: int = 0
@export var attacks: Array[Attack] = []
## Rest between two attacks.
@export var attack_pause: float = 1.2
@export_group("Hour strike")
## Places struck in a row, clockwise (13 = once round the dial).
@export var strike_count: int = 13
@export var strike_every: float = 0.42
## How long a numeral glows before it fires.
@export var strike_warning: float = 0.6
@export var strike_shots: int = 3
@export var strike_spread_degrees: float = 26.0
@export var strike_speed: float = 112.0
@export_group("Pin rows")
@export var pin_rows: int = 6
@export var pin_every: float = 0.85
## The red line shows where the rows start this long before the first one.
@export var pin_warning: float = 0.9
@export var pin_speed: float = 92.0
## Pins left out of each row, and how many pins the gap moves between two rows.
@export var pin_gap: int = 3
@export var pin_gap_step: int = 2
@export_group("Clock hands")
@export var hands: bool = false
## Seconds the hands show, harmless, before they move.
@export var hands_warning: float = 1.6
## Radians per second of the long hand.
@export var long_hand_speed: float = 0.36
## Seconds between two jumps of the short hand.
@export var short_hand_every: float = 1.1
@export_group("Falling numerals")
@export var fall_count: int = 5
@export var fall_every: float = 0.7
@export var fall_warning: float = 0.95
@export var fall_shots: int = 10
@export var fall_speed: float = 88.0
@export_group("Ghost")
## Seconds of the player's path that are recorded and walked again.
@export var ghost_time: float = 5.0
@export var ghost_shot_every: float = 0.9
@export var ghost_shot_speed: float = 140.0
