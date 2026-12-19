extends SceneTree
## Headless room maker, the same as the Rooms dock's Create button:
##   godot --headless --path . -s res://addons/room_tools/cli_new_room.gd -- --name room_10
##     --kind fight --size 896x512 --doors top,left,right --spawns room_01_spawns.tres
##     [--boss mainspring.tscn] [--title "TEXT"] [--no-stage] [--stage 2]
## --stage N places it in stage N's scene (StageRegistry.STAGES) and paints it with
## that stage's tiles (STAGE_TILES).
## kind: fight, treasure, rest, special, shop or boss. Then checks the new room.
## Run `--import` afterwards so Godot gives the new files their uids.

const Writer := preload("res://addons/room_tools/room_writer.gd")
const Registry := preload("res://addons/room_tools/stage_registry.gd")
const Report := preload("res://addons/room_tools/room_report.gd")
const SIDES: Array[String] = ["top", "bottom", "left", "right"]
## Tile set per stage (index 0 = stage 1, empty = room_base's own).
const STAGE_TILES: Array[String] = ["", "res://scenes/rooms/room_tileset_siege.tres",
	"res://scenes/rooms/room_tileset_castle.tres", "res://scenes/rooms/room_tileset_top.tres"]


func _initialize() -> void:
	var args := _parse(OS.get_cmdline_user_args())
	var size_text: PackedStringArray = String(args.get("size", "832x480")).split("x")
	var doors := 0
	for side: String in String(args.get("doors", "top,bottom,left,right")).split(","):
		if SIDES.has(side.strip_edges()):
			doors |= 1 << SIDES.find(side.strip_edges())
	var kind: String = args.get("kind", "fight")
	var stage_i: int = clampi(int(args.get("stage", "1")) - 1, 0, Registry.STAGES.size() - 1)
	var result := Writer.new().create({
		name = args.get("name", ""), kind = kind, doors = doors, title = args.get("title", ""),
		size = Vector2(int(size_text[0]), int(size_text[1]) if size_text.size() > 1 else 368),
		spawns_template = "res://data/rooms/" + String(args.get("spawns", "room_01_spawns.tres")),
		boss_scene = "res://scenes/bosses/" + String(args.boss) if args.has("boss") else "",
		tileset = STAGE_TILES[stage_i]})
	if result.error != "":
		printerr("ERROR: ", result.error)
		quit(1)
		return
	print("Created ", result.scene, "  ", result.spawns)
	if not args.has("no-stage"):
		var err := Registry.register(result.scene, Writer.POOL_KIND[kind],
			String(result.scene).get_file().get_basename().to_pascal_case(), Registry.STAGES[stage_i])
		if err == "":
			print("Placed in ", Registry.STAGES[stage_i].get_file(), " under ", Registry.POOL_OF[Writer.POOL_KIND[kind]])
		else:
			printerr("ERROR: ", err)
	var root := (ResourceLoader.load(result.scene, "", ResourceLoader.CACHE_MODE_REPLACE) as PackedScene).instantiate()
	var section := Report.check_room(root, result.scene)
	root.free()
	print(Report.to_text([section]))
	quit(0)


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
