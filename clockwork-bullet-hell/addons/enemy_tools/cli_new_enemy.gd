extends Node
## Headless enemy maker, the same as the Enemies dock's Create button:
##   godot --headless --path . res://addons/enemy_tools/cli_new_enemy.tscn -- --name "Tin Beetle"
##     --size small --move chaser --attack burst [--id tin_beetle] [--sprite res://...png]
##     [--hp 10] [--score 100] [--cogs 1] [--drop 0.2] [--speed 75] [--keep 60] [--hitbox 7]
##     [--patterns ring,fan] [--count 5] [--spread 40] [--bullet-speed 110] [--interval 1.6]
##     [--damage 1] [--lead 0.3] [--windup 0.8] [--cooldown 2] [--bullet enemy_bullet]
##     [--rooms room_03,room_09 | all] [--weight 1] [--max 2] [--no-arena]
## size: small, medium, big. move: chaser, skirmisher, holder, heavy, sniper, stationary.
## attack: shooter, burst, popout, sniper, mine. Then checks the new enemy.
## Run `--import` afterwards so Godot gives the new files their uids.

const Writer := preload("res://addons/enemy_tools/enemy_writer.gd")
const Kinds := preload("res://addons/enemy_tools/enemy_kinds.gd")
const Registry := preload("res://addons/enemy_tools/enemy_registry.gd")
const Checker := preload("res://addons/enemy_tools/enemy_checker.gd")
## CLI flag -> writer key.
const NUMBERS := {"hp": "hp", "score": "score", "cogs": "cogs", "drop": "drop_chance", "speed": "move_speed",
	"keep": "keep_distance", "hitbox": "hitbox", "count": "count", "spread": "spread", "bullet-speed": "bullet_speed",
	"interval": "fire_interval", "damage": "damage", "lead": "lead", "windup": "windup", "cooldown": "cooldown", "spin": "spin"}


func _ready() -> void:
	var args := _parse(OS.get_cmdline_user_args())
	var p := {name = args.get("name", ""), id = args.get("id", ""), size = args.get("size", "small"),
		move = args.get("move", "skirmisher"), attack = args.get("attack", "shooter"), sprite = args.get("sprite", "")}
	if args.has("bullet"):
		p.bullet = args.bullet
	for flag: String in NUMBERS:
		if args.has(flag):
			p[NUMBERS[flag]] = float(args[flag])
	if args.has("patterns"):
		p.patterns = []
		for name: String in String(args.patterns).split(","):
			p.patterns.append(Kinds.PATTERN_NAMES.find(name.strip_edges()))
		if p.patterns.has(-1):
			_fail("Patterns are " + ", ".join(Kinds.PATTERN_NAMES))
			return
	var result := Writer.new().create(p)
	if result.error != "":
		_fail(result.error)
		return
	print("Created ", result.scene, "  ", result.data)
	var label: String = p.name if p.name != "" else String(result.scene).get_file().get_basename().capitalize()
	if not args.has("no-arena"):
		_note(Registry.add_to_dev_panel(result.scene, label), "Added to the test arena list")
	for spawns in _rooms(String(args.get("rooms", ""))):
		_note(Registry.add_to_spawns(spawns, result.scene, float(args.get("weight", 1.0)), int(args.get("max", 2))),
			"Spawns in " + spawns.get_file())
	print(Checker.to_text([Checker.check_scene(result.scene)]))
	get_tree().quit(0)


func _rooms(text: String) -> Array[String]:
	if text == "all":
		return Registry.spawn_files()
	var paths: Array[String] = []
	for name in text.split(",", false):
		paths.append(Registry.SPAWNS_DIR + name.strip_edges().trim_suffix("_spawns.tres") + "_spawns.tres")
	return paths


func _note(err: String, done: String) -> void:
	if err == "":
		print(done)
	else:
		printerr("ERROR: ", err)


func _fail(text: String) -> void:
	printerr("ERROR: ", text)
	get_tree().quit(1)


## "--key value" pairs and bare "--flag"s.
func _parse(raw: PackedStringArray) -> Dictionary:
	var args: Dictionary = {}
	var i := 0
	while i < raw.size():
		var key := raw[i].trim_prefix("--")
		if i + 1 < raw.size() and not raw[i + 1].begins_with("--"):
			args[key] = raw[i + 1]
			i += 2
		else:
			args[key] = true
			i += 1
	return args
