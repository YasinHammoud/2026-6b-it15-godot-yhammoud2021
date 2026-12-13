@tool
extends VBoxContainer
## The Enemies dock: makes an enemy scene + EnemyData (EnemyWriter) from an existing
## movement preset and attack behaviour (EnemyKinds), adds it to the picked rooms' spawn
## rules and the test arena (EnemyRegistry), opens it and checks it (EnemyChecker).
## "Open enemy" checks the edited scene, "All enemies" every enemy. Double-click a result to go to it.

const Kinds := preload("res://addons/enemy_tools/enemy_kinds.gd")
const Writer := preload("res://addons/enemy_tools/enemy_writer.gd")
const Registry := preload("res://addons/enemy_tools/enemy_registry.gd")
const Checker := preload("res://addons/enemy_tools/enemy_checker.gd")
const ICONS: Array[StringName] = [&"StatusSuccess", &"StatusWarning", &"StatusError"]

@onready var _f: GridContainer = $Form
@onready var _rooms: ItemList = $Rooms
@onready var _results: ItemList = $Results
@onready var _preview: Control = $Preview
@onready var _about: Label = $About
@onready var _file_dialog: FileDialog = $SpriteDialog


func _ready() -> void:
	if EditorInterface.get_edited_scene_root() and EditorInterface.get_edited_scene_root().is_ancestor_of(self):
		return  # enemy_dock.tscn opened as a scene: stay a plain layout
	_fill(_f.get_node(^"Size"), Kinds.SIZES.map(func(s: Dictionary) -> String: return s.name))
	_fill(_f.get_node(^"Move"), Kinds.MOVES.keys())
	_fill(_f.get_node(^"Attack"), Kinds.ATTACKS.keys())
	_fill(_f.get_node(^"Pattern"), Kinds.PATTERN_NAMES)
	_fill(_f.get_node(^"Pattern2"), ["none"] + Kinds.PATTERN_NAMES)
	_f.get_node(^"Move").select(Kinds.MOVES.keys().find("skirmisher"))
	for path in Registry.spawn_files():
		_rooms.add_item(path.get_file().trim_suffix("_spawns.tres"))
		_rooms.set_item_metadata(_rooms.item_count - 1, path)
	for child in _f.get_children():
		if child is SpinBox:
			child.value_changed.connect(func(_v: float) -> void: _update())
		elif child is OptionButton:
			child.item_selected.connect(_on_option.bind(child.name))
		elif child is LineEdit:
			child.text_changed.connect(func(_t: String) -> void: _update())
	$SpriteRow/Pick.pressed.connect(func() -> void: _file_dialog.popup_centered_ratio(0.6))
	_file_dialog.file_selected.connect(func(path: String) -> void:
		$SpriteRow/Sprite.text = path
		_update())
	$Create.pressed.connect(_on_create)
	$CheckButtons/CheckOpen.pressed.connect(_on_check_open)
	$CheckButtons/CheckAll.pressed.connect(func() -> void: _show(Checker.check_all()))
	_results.item_activated.connect(_on_result_activated)
	_on_option(0, &"Move")
	_on_option(0, &"Size")


func _fill(button: OptionButton, items: Array) -> void:
	button.clear()
	for item: String in items:
		button.add_item(item)


func _value(field: String) -> Variant:
	var node := _f.get_node(field)
	if node is SpinBox:
		return node.value
	if node is OptionButton:
		return node.get_item_text(node.selected)
	return node.text


## A preset fills in its numbers; an attack that never moves locks the movement.
func _on_option(_index: int, field: StringName) -> void:
	var attack: Dictionary = Kinds.ATTACKS[_value("Attack")]
	var move_box: OptionButton = _f.get_node(^"Move")
	if not attack.moves:
		move_box.select(Kinds.MOVES.keys().find("stationary"))
	elif move_box.disabled:
		move_box.select(Kinds.MOVES.keys().find("skirmisher"))  # was locked by popout/mine
	move_box.disabled = not attack.moves
	if field == &"Attack":
		_f.get_node(^"Count").value = attack.count
		_f.get_node(^"Windup").value = attack.windup
		_f.get_node(^"Cooldown").value = attack.cooldown
	if field == &"Move" or field == &"Attack":
		var move: Dictionary = Kinds.MOVES[_value("Move")]
		_f.get_node(^"Speed").value = move.move_speed
		_f.get_node(^"Keep").value = move.get("keep_distance", 0.0)
	if field == &"Size":
		_f.get_node(^"Hitbox").value = Kinds.SIZES[_f.get_node(^"Size").selected].hitbox
	var forced: Variant = attack.pattern
	_f.get_node(^"Pattern").disabled = forced != null
	_f.get_node(^"Pattern2").disabled = forced != null
	if forced != null:
		_f.get_node(^"Pattern").select(int(forced))
		_f.get_node(^"Pattern2").select(0)
	_update()


func _params() -> Dictionary:
	var patterns: Array = [_f.get_node(^"Pattern").selected]
	if _f.get_node(^"Pattern2").selected > 0:
		patterns.append(_f.get_node(^"Pattern2").selected - 1)
	return {name = _value("Name"), size = _value("Size"), hitbox = _value("Hitbox"), sprite = $SpriteRow/Sprite.text,
		hp = _value("Hp"), score = _value("Score"), cogs = _value("Cogs"), drop_chance = _value("Drop"),
		move = _value("Move"), move_speed = _value("Speed"), keep_distance = _value("Keep"), attack = _value("Attack"),
		patterns = patterns, count = _value("Count"), spread = _value("Spread"), bullet_speed = _value("BulletSpeed"),
		fire_interval = _value("Interval"), damage = _value("Damage"), lead = _value("Lead"),
		windup = _value("Windup"), cooldown = _value("Cooldown")}


func _update() -> void:
	var p := _params()
	var size: int = _f.get_node(^"Size").selected
	var id := String(p.name).strip_edges().to_snake_case().replace("-", "_")
	var attack: Dictionary = Kinds.ATTACKS[p.attack]
	_about.text = "Moves like %s.\nAttacks like %s." % [Kinds.MOVES[p.move].like, attack.like]
	_preview.show_enemy({texture = load(Writer.sprite_for(id, p, size)), hitbox = p.hitbox, size_class = size,
		pattern = _f.get_node(^"Pattern").selected, count = int(p.count), spread = p.spread,
		keep_distance = p.keep_distance, moves = attack.moves and p.move_speed > 0.0})


func _on_create() -> void:
	var p := _params()
	var result := Writer.new().create(p)
	if result.error != "":
		_show([{title = "Create enemy", scene = "", issues = [{level = 2, text = result.error, node = NodePath()}]}])
		return
	var notes: Array = [{level = 0, text = "Created %s and %s" % [result.scene, result.data], node = NodePath()}]
	var touched: Array[String] = [result.data, result.scene]
	if $AddToArena.button_pressed:
		_save_if_open(Registry.DEV_PANEL)
		notes.append(_note(Registry.add_to_dev_panel(result.scene, p.name), "Added to the test arena list"))
		touched.append(Registry.DEV_PANEL)
	for i in _rooms.get_selected_items():
		var spawns: String = _rooms.get_item_metadata(i)
		notes.append(_note(Registry.add_to_spawns(spawns, result.scene, $Spawn/Weight.value, int($Spawn/Max.value)),
			"Spawns in " + spawns.get_file()))
		touched.append(spawns)
	var fs := EditorInterface.get_resource_filesystem()
	for path in touched:
		fs.update_file(path)
		if path.ends_with(".tres") and ResourceLoader.has_cached(path):
			ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REPLACE)  # drop the stale copy
	if EditorInterface.get_open_scenes().has(Registry.DEV_PANEL):
		EditorInterface.reload_scene_from_path(Registry.DEV_PANEL)
	EditorInterface.open_scene_from_path(result.scene)
	var section := Checker.check_scene(result.scene, EditorInterface.get_edited_scene_root())
	section.issues = notes + section.issues
	_show([section])
	_f.get_node(^"Name").clear()


## Saves open scenes first when `path` is open, so its unsaved edits aren't lost.
func _save_if_open(path: String) -> void:
	if EditorInterface.get_open_scenes().has(path):
		EditorInterface.save_all_scenes()


func _note(err: String, done: String) -> Dictionary:
	return {level = 0 if err == "" else 2, text = done if err == "" else err, node = NodePath()}


func _on_check_open() -> void:
	var root := EditorInterface.get_edited_scene_root()
	if root == null or not root is Enemy:
		_show([{title = "Open an enemy scene first", scene = "", issues = []}])
		return
	_show([Checker.check_scene(root.scene_file_path, root)])


func _show(sections: Array) -> void:
	_results.clear()
	for section: Dictionary in sections:
		var worst := 0
		for issue: Dictionary in section.issues:
			worst = maxi(worst, issue.level)
		_add_line(section.title, worst, section.scene, NodePath())
		for issue: Dictionary in section.issues:
			_add_line("    " + issue.text, issue.level, section.scene, issue.node)


func _add_line(text: String, level: int, scene: String, node: NodePath) -> void:
	var index := _results.add_item(text, get_theme_icon(ICONS[level], &"EditorIcons"))
	_results.set_item_tooltip(index, text.strip_edges())
	_results.set_item_metadata(index, {scene = scene, node = node})


## Opens the enemy the line is about and selects its node.
func _on_result_activated(index: int) -> void:
	var meta: Dictionary = _results.get_item_metadata(index)
	if meta.scene == "":
		return
	EditorInterface.open_scene_from_path(meta.scene)
	var root := EditorInterface.get_edited_scene_root()
	var node := root.get_node_or_null(meta.node) if root and not (meta.node as NodePath).is_empty() else null
	if node:
		EditorInterface.get_selection().clear()
		EditorInterface.get_selection().add_node(node)
		EditorInterface.edit_node(node)
