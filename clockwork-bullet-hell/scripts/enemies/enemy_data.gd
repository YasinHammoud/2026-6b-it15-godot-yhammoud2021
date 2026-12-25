class_name EnemyData
extends Resource
## Tunable numbers for one enemy type. New enemies = new .tres in data/enemies/.

## Art size from the size table in assets/README.md: SMALL 20-24 px, MEDIUM 24-32, BIG 32-48.
## The enemy checker (addons/enemy_tools) compares the Body sprite with it.
enum SizeClass { SMALL, MEDIUM, BIG }

@export var display_name: String = "Cog Turret"
## One line shown in the codex (Collectibles) once this was found.
@export_multiline var lore: String = ""
## Codex picture: the Body sprite (its first frame if it is a sheet of `portrait_frames` columns x rows).
@export var portrait: Texture2D
@export var portrait_frames: Vector2i = Vector2i.ONE
@export var size_class: SizeClass = SizeClass.MEDIUM
@export var max_hp: int = 15
## Points added to the score when it dies.
@export var score: int = 100
## Chance (0-1) to drop a pickup from the stage's drop table when it dies.
@export var drop_chance: float = 0.2
## Brass cogs (the shop currency) dropped when it dies.
@export var cogs: int = 1
## Sprite spin in radians per second (0 = no spin).
@export var spin_speed: float = 1.2
@export_group("Movement")
@export var move_speed: float = 30.0
## The enemy drifts to stay roughly this far from the player.
@export var keep_distance: float = 130.0
@export_group("AI")
## Speed change per second; lower = heavier, smoother turns.
@export var acceleration: float = 400.0
## Other enemies closer than this push it away, so groups don't stack.
@export var separation_radius: float = 26.0
## Share of move_speed used to circle the player while at keep_distance (0 = stand still).
@export_range(0.0, 1.0) var strafe: float = 0.5
## Seconds between switching the circling direction (randomised +-40%, also flips on walls).
@export var strafe_switch_time: float = 2.5
## Approach at this angle instead of head-on, so enemies come from the sides.
@export_range(0.0, 80.0) var flank_angle_degrees: float = 25.0
## Holds fire without a clear line to the player and moves around cover to find one.
@export var needs_line_of_sight: bool = true
## Chance (0-1) to sidestep a player bullet that is about to hit it.
@export_range(0.0, 1.0) var dodge_chance: float = 0.0
@export var dodge_speed: float = 150.0
## Timed enemies only start their wind-up when at least this far from the player.
@export var min_attack_distance: float = 0.0
@export_group("Attack")
@export var attack: AttackData
@export_group("Timed attack")
## Used by enemies with a telegraphed attack cycle (Cuckoo, Spring Mine, Ballista, Wind-up Soldier).
## Warning time before the attack (pop out, wind up, aim, wind the key).
@export var windup_time: float = 0.6
## Last part of the wind-up where the aim stops following the player (Ballista).
@export var lock_time: float = 0.0
## Time after the attack before the next cycle starts (e.g. Cuckoo stays out).
@export var recover_time: float = 0.4
## Time between attack cycles.
@export var cooldown: float = 2.0
## Hour Figure: it strikes every this many beats of the room's TowerClock (0 = unused).
@export var beat_interval: int = 0
## Player must be this close to start the wind-up (0 = any distance).
@export var trigger_range: float = 0.0
## Spring Mine: the explosion hurts the player within this radius (damage = attack.bullet_damage).
@export var blast_radius: float = 0.0
## Damage taken is multiplied by this during the wind-up.
@export var windup_damage_multiplier: float = 1.0
@export_group("Charge and shield")
## Scythed Chariot: speed and longest time of its straight charge (a wall ends it sooner).
@export var charge_speed: float = 0.0
@export var charge_time: float = 0.0
## Pavise Automaton: player bullets coming in within this arc of the shield are blocked,
## and the shield turns towards the player this fast (radians per second) while it walks.
@export var shield_arc_degrees: float = 0.0
@export var shield_turn_speed: float = 0.0
@export_group("Beam, drum and candle")
## Mirror Sentry: how long its beam shines and how far it swings in that time.
@export var beam_time: float = 0.0
@export var sweep_degrees: float = 0.0
## Drum Major: enemies this close wait `boost_rate` times faster between their attacks.
@export var boost_radius: float = 0.0
@export var boost_rate: float = 1.0
## Candle Clock: how long its candle burns, and the cooldown once it is burnt down.
@export var burn_time: float = 0.0
@export var burnt_cooldown: float = 0.0
@export_group("Trail and pair")
## Moving Egg: how long the sparks it leaves behind burn.
@export var trail_time: float = 0.0
## Pump Pair: seconds until the two swap pushing and drawing, and how many times the damage
## the one that draws takes.
@export var swap_time: float = 0.0
@export var open_damage_multiplier: float = 1.0
@export_group("Thrown stone")
## Trebuchet: how long its stone is in the air (`blast_radius` is where it hurts).
@export var flight_time: float = 0.0
