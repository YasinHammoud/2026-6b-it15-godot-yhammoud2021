@tool
extends RefCounted
## What the Enemies dock can pick from. Nothing here is new AI: a movement is a set of
## EnemyBrain numbers (EnemyData "Movement"/"AI" groups) copied from an existing enemy,
## and an attack is one of the existing enemy scripts with the child nodes it needs.

const ENEMY_SCENES := "res://scenes/enemies/"
const ENEMY_DATA := "res://data/enemies/"
const ENEMY_ART := "res://assets/sprites/enemies/"
const BULLETS := {"enemy_bullet": "res://scenes/bullets/enemy_bullet.tscn",
	"ballista_bolt": "res://scenes/bullets/ballista_bolt.tscn"}

## Scripts of enemies that walk on water too (mask 3: world and player).
const OVER_WATER: Array[String] = ["res://scripts/enemies/moving_egg.gd"]

## Size classes (EnemyData.SizeClass order): sprite size range in px, default hitbox radius
## and the placeholder PNG used until the enemy's own art exists.
const SIZES: Array[Dictionary] = [
	{name = "small", low = 20, high = 24, hitbox = 7.0, placeholder = "spring_mine.png"},
	{name = "medium", low = 24, high = 32, hitbox = 10.0, placeholder = "steam_mortar.png"},
	{name = "big", low = 32, high = 48, hitbox = 13.0, placeholder = "cog_turret.png"},
]

## Movement presets: EnemyData fields, copied from the enemy named in `like`.
const MOVES := {
	"chaser": {like = "Spring Hopper: rushes in close, circles fast, dodges", move_speed = 75.0,
		keep_distance = 60.0, acceleration = 650.0, separation_radius = 22.0, strafe = 0.85,
		strafe_switch_time = 1.4, flank_angle_degrees = 50.0, dodge_chance = 0.45, dodge_speed = 170.0},
	"skirmisher": {like = "Wind-up Soldier: flanks, circles at mid range", move_speed = 32.0,
		keep_distance = 110.0, acceleration = 400.0, separation_radius = 26.0, strafe = 0.6,
		strafe_switch_time = 2.0, flank_angle_degrees = 35.0},
	"holder": {like = "Cog Turret: drifts to mid range and circles slowly", move_speed = 30.0,
		keep_distance = 130.0, acceleration = 400.0, separation_radius = 26.0, strafe = 0.6,
		strafe_switch_time = 3.0, flank_angle_degrees = 20.0},
	"heavy": {like = "Steam Mortar: slow, far, shoots over cover", move_speed = 15.0,
		keep_distance = 200.0, acceleration = 150.0, separation_radius = 34.0, strafe = 0.35,
		strafe_switch_time = 4.0, flank_angle_degrees = 0.0, needs_line_of_sight = false},
	"sniper": {like = "Ballista: keeps very far away", move_speed = 12.0, keep_distance = 260.0,
		acceleration = 200.0, separation_radius = 30.0, strafe = 0.4, strafe_switch_time = 3.5,
		flank_angle_degrees = 0.0},
	"stationary": {like = "Cuckoo / Spring Mine: never moves", move_speed = 0.0},
}

## Attack behaviours: the enemy script, the pattern it really uses (null = any list),
## whether it moves at all, the extra nodes (name, png, position) its script needs, and the
## starting Count / Wind-up / Cooldown the dock fills in (copied from the enemy in `like`).
const ATTACKS := {
	"shooter": {like = "Cog Turret / Hopper / Mortar: fires its patterns in a loop while it sees you",
		script = "res://scripts/enemies/enemy.gd", pattern = null, moves = true, nodes = [],
		count = 5, windup = 0.8, cooldown = 2.0},
	"burst": {like = "Wind-up Soldier: stops, winds its key (double damage), then an aimed burst (salvo)",
		script = "res://scripts/enemies/windup_soldier.gd", pattern = 4, moves = true, timed = true,
		nodes = [["Key", "windup_key.png", "key"]], count = 4, windup = 1.0, cooldown = 2.2},
	"popout": {like = "Cuckoo: hidden (bullets pass), pops out and fires one aimed fan",
		script = "res://scripts/enemies/cuckoo.gd", pattern = 2, moves = false, timed = true,
		nodes = [["Bird", "cuckoo_bird.png", "bird"]], count = 1, windup = 0.5, cooldown = 2.2},
	"sniper": {like = "Ballista: aim line follows you, locks, blinks, one fast bolt",
		script = "res://scripts/enemies/ballista.gd", pattern = 2, moves = true, timed = true,
		nodes = [["AimLine", "ballista_aim.png", "aim"]], count = 1, windup = 1.2, cooldown = 1.8},
	"mine": {like = "Spring Mine: winds up when you come close, then explodes (no bullets)",
		script = "res://scripts/enemies/spring_mine.gd", pattern = 0, moves = false, timed = true,
		nodes = [["BlastRadius", "mine_blast_radius.png", "blast"]], count = 8, windup = 0.8, cooldown = 2.0},
	"rings": {like = "Aerial Screw: flies over cover (mask player only), hovers, drops slow rings",
		script = "res://scripts/enemies/aerial_screw.gd", pattern = 0, moves = true, timed = true,
		flies = true, nodes = [], count = 10, windup = 0.7, cooldown = 2.4},
	"rows": {like = "Organ Gun: barrels aim, lock, then sweeping rows of parallel bullets",
		script = "res://scripts/enemies/organ_gun.gd", pattern = 0, moves = true, timed = true,
		nodes = [["Barrels", "organ_gun_barrels.png", "barrels"]], count = 5, windup = 0.9, cooldown = 2.6},
	"shield": {like = "Pavise Automaton: shield blocks shots from the front, plants it to fire fans",
		script = "res://scripts/enemies/pavise_automaton.gd", pattern = 2, moves = true, timed = true,
		nodes = [["Shield", "pavise_shield.png", "shield"]], count = 5, windup = 0.6, cooldown = 1.8},
	"charge": {like = "Scythed Chariot: aims an arrow, charges straight, blades shed bullets sideways",
		script = "res://scripts/enemies/scythed_chariot.gd", pattern = 0, moves = true, timed = true,
		nodes = [["Arrow", "chariot_arrow.png", "arrow"]], count = 1, windup = 0.8, cooldown = 2.0},
}

## Which AttackData field the dock's "count" sets, per BulletEmitter.Pattern.
const COUNT_FIELD: Array[String] = ["ring_count", "spiral_shots", "fan_count", "cannon_count", "salvo_shots"]
const PATTERN_NAMES: Array[String] = ["ring", "spiral", "fan", "cannon_volley", "salvo"]


## The attack behaviour of an enemy script path, or "" for an unknown script.
static func attack_of_script(path: String) -> String:
	for key: String in ATTACKS:
		if ATTACKS[key].script == path:
			return key
	return ""


## Index in SIZES (= EnemyData.SizeClass) of a size name, or -1.
static func size_index(name: String) -> int:
	for i in SIZES.size():
		if SIZES[i].name == name:
			return i
	return -1
