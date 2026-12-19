@tool
extends RefCounted
## Writes a new enemy: data/enemies/<id>.tres (EnemyData with its AttackData) and
## scenes/enemies/<id>.tscn, in the same plain format as the hand-made enemies, so both
## open and edit like any other enemy. The scene uses an existing enemy script (the
## attack behaviour) and gets the child nodes that script needs, all as placed nodes.

const Kinds := preload("res://addons/enemy_tools/enemy_kinds.gd")

var _ext := PackedStringArray()


## `p`: id, name, size, hitbox, sprite, hp, score, cogs, drop_chance, spin, move,
## move_speed, keep_distance, attack, patterns, count, spread, bullet_speed, fire_interval,
## damage, lead, bullet, windup, cooldown. Missing keys use defaults. Returns {error, scene, data}.
func create(p: Dictionary) -> Dictionary:
	var id: String = String(p.get("id", "")).strip_edges().to_snake_case()
	if id == "":
		id = String(p.get("name", "")).strip_edges().to_snake_case().replace("-", "_")
	var scene_path: String = Kinds.ENEMY_SCENES + id + ".tscn"
	var data_path: String = Kinds.ENEMY_DATA + id + ".tres"
	if not RegEx.create_from_string("^[a-z][a-z0-9_]*$").search(id):
		return {error = "Name must start with a letter and use only letters, digits and _"}
	if FileAccess.file_exists(scene_path) or FileAccess.file_exists(data_path):
		return {error = id + " already exists in scenes/enemies or data/enemies"}
	var size: int = Kinds.size_index(p.get("size", "small"))
	var attack: String = p.get("attack", "shooter")
	var move: String = p.get("move", "skirmisher")
	if size < 0:
		return {error = "Size must be small, medium or big"}
	if not Kinds.ATTACKS.has(attack):
		return {error = "Attack must be one of " + ", ".join(Kinds.ATTACKS.keys())}
	if not Kinds.MOVES.has(move):
		return {error = "Movement must be one of " + ", ".join(Kinds.MOVES.keys())}
	if not Kinds.ATTACKS[attack].moves:
		move = "stationary"
	var err := _write(data_path, data_text(id, p, size, attack, move))
	if err == "":
		err = _write(scene_path, scene_text(id, p, size, attack, data_path))
	return {error = err, scene = scene_path, data = data_path}


## The PNG the Body shows: the given path, else assets/sprites/enemies/<id>.png if it
## exists, else the size class placeholder.
static func sprite_for(id: String, p: Dictionary, size: int) -> String:
	var path: String = String(p.get("sprite", "")).strip_edges()
	if path != "" and ResourceLoader.exists(path):
		return path
	if ResourceLoader.exists(Kinds.ENEMY_ART + id + ".png"):
		return Kinds.ENEMY_ART + id + ".png"
	return Kinds.ENEMY_ART + Kinds.SIZES[size].placeholder


## The final pattern list: forced by the attack behaviour, else the picked ones.
static func patterns_for(p: Dictionary, attack: String) -> Array[int]:
	var forced: Variant = Kinds.ATTACKS[attack].pattern
	if forced != null:
		return [int(forced)]
	var picked: Array[int] = []
	for pattern: Variant in p.get("patterns", [0]):
		picked.append(int(pattern))
	return picked if not picked.is_empty() else [0]


func data_text(id: String, p: Dictionary, size: int, attack: String, move: String) -> String:
	var a := PackedStringArray(['[sub_resource type="Resource" id="Attack_main"]', 'script = ExtResource("2_attack")',
		'bullet_scene = ExtResource("3_bullet")'])
	var patterns := patterns_for(p, attack)
	a.append("patterns = Array[int](%s)" % str(patterns))
	a.append("fire_interval = %s" % _num(p.get("fire_interval", 1.6)))
	a.append("bullet_speed = %s" % _num(p.get("bullet_speed", 110.0)))
	a.append("bullet_damage = %d" % int(p.get("damage", 1)))
	a.append("lead_target = %s" % _num(p.get("lead", 0.0)))
	var count := int(p.get("count", Kinds.ATTACKS[attack].count))
	for pattern in patterns:
		a.append("%s = %d" % [Kinds.COUNT_FIELD[pattern], count])
	a.append("fan_spread_degrees = %s" % _num(p.get("spread", 40.0)))
	if attack == "burst":
		a.append("salvo_interval = 0.12")
	var repeats: Dictionary = {"rings": [3, 0.45], "rows": [3, 0.32], "shield": [2, 0.5], "charge": [1, 0.1]}
	if repeats.has(attack):
		a.append("repeat_count = %d" % repeats[attack][0])
		a.append("repeat_interval = %s" % _num(repeats[attack][1]))
	if attack == "rows":
		a.append("row_bullets = %d" % count)
	var r := PackedStringArray(["[resource]", 'script = ExtResource("1_enemy")'])
	r.append('display_name = "%s"' % String(p.get("name", id.capitalize())).replace("\"", "'"))
	r.append("size_class = %d" % size)
	r.append("max_hp = %d" % int(p.get("hp", 10)))
	r.append("score = %d" % int(p.get("score", 100)))
	r.append("drop_chance = %s" % _num(p.get("drop_chance", 0.2)))
	r.append("cogs = %d" % int(p.get("cogs", 1)))
	r.append("spin_speed = %s" % _num(p.get("spin", 0.0)))
	var brain: Dictionary = Kinds.MOVES[move].duplicate()
	brain.erase("like")
	if move != "stationary":
		for key in ["move_speed", "keep_distance"]:
			if p.has(key):
				brain[key] = float(p[key])
	for key: String in brain:
		r.append("%s = %s" % [key, str(brain[key]) if brain[key] is bool else _num(brain[key])])
	if attack == "mine" or attack == "rings":
		r.append("needs_line_of_sight = false")
	if attack == "burst":
		r.append("min_attack_distance = %s" % _num(roundf(float(brain.get("keep_distance", 100.0)) * 0.5)))
	r.append('attack = SubResource("Attack_main")')
	r.append_array(_timed_lines(p, attack))
	var bullet: String = Kinds.BULLETS.get(p.get("bullet", "ballista_bolt" if attack == "sniper" else "enemy_bullet"), Kinds.BULLETS.enemy_bullet)
	return "\n".join(['[gd_resource type="Resource" script_class="EnemyData" format=3]', "",
		'[ext_resource type="Script" path="res://scripts/enemies/enemy_data.gd" id="1_enemy"]',
		'[ext_resource type="Script" path="res://scripts/enemies/attack_data.gd" id="2_attack"]',
		'[ext_resource type="PackedScene" path="%s" id="3_bullet"]' % bullet, "",
		"\n".join(a), "", "\n".join(r), ""])


func _timed_lines(p: Dictionary, attack: String) -> PackedStringArray:
	var out := PackedStringArray()
	if not Kinds.ATTACKS[attack].get("timed", false):
		return out
	var kind: Dictionary = Kinds.ATTACKS[attack]
	out.append("windup_time = %s" % _num(p.get("windup", kind.windup)))
	out.append("recover_time = %s" % ("0.2" if attack == "mine" else "0.5"))
	out.append("cooldown = %s" % _num(p.get("cooldown", kind.cooldown)))
	match attack:
		"burst":
			out.append("windup_damage_multiplier = 2.0")
		"sniper":
			out.append("lock_time = 0.35")
		"mine":
			out.append("trigger_range = 80.0")
			out.append("blast_radius = 56.0")
		"rows":
			out.append("lock_time = 0.3")
		"shield":
			out.append("shield_arc_degrees = 110.0")
			out.append("shield_turn_speed = 2.2")
		"charge":
			out.append("lock_time = 0.25")
			out.append("charge_speed = 240.0")
			out.append("charge_time = 0.75")
	return out


func scene_text(id: String, p: Dictionary, size: int, attack: String, data_path: String) -> String:
	var info: Dictionary = Kinds.ATTACKS[attack]
	var sprite := sprite_for(id, p, size)
	var tex := load(sprite) as Texture2D
	var half_h: float = (tex.get_height() if tex else Kinds.SIZES[size].high) / 2.0
	_ext = PackedStringArray()
	_res("Script", info.script, "1_enemy")
	_res("Resource", data_path, "2_data")
	_res("Texture2D", sprite, "3_tex")
	var root := PackedStringArray(['[node name="%s" type="CharacterBody2D" groups=["enemies"]]' % id.to_pascal_case(),
		"collision_layer = 4", "collision_mask = %d" % (2 if info.get("flies", false) else 35), "motion_mode = 1", 'script = ExtResource("1_enemy")', 'data = ExtResource("2_data")'])
	var before := PackedStringArray()  # drawn under the Body
	var after := PackedStringArray()  # drawn over it
	for node: Array in info.nodes:
		var tex_id := _res("Texture2D", Kinds.ENEMY_ART + node[1], "3_" + node[2])
		var head := '[node name="%s" type="Sprite2D" parent="."]' % node[0]
		match node[2]:
			"key":
				before.append('%s\nposition = Vector2(0, %d)\ntexture = ExtResource("%s")' % [head, -ceili(half_h + 1.0), tex_id])
			"bird":
				after.append('%s\nposition = Vector2(0, 2)\ntexture = ExtResource("%s")' % [head, tex_id])
			"aim":
				before.append('%s\nscale = Vector2(4, 1)\ntexture = ExtResource("%s")\ncentered = false\noffset = Vector2(0, -1)' % [head, tex_id])
			"blast":
				before.append('%s\nmodulate = Color(1, 1, 1, 0.4)\nscale = Vector2(1.75, 1.75)\ntexture = ExtResource("%s")' % [head, tex_id])
				root.append('wound_texture = ExtResource("%s")' % _res("Texture2D", Kinds.ENEMY_ART + "spring_mine_wound.png", "3_wound"))
			"arrow":
				before.append('%s\ntexture = ExtResource("%s")\ncentered = false\noffset = Vector2(4, -4)' % [head, tex_id])
			_:  # barrels, shield: over the body, centred, turned by the script
				after.append('%s\ntexture = ExtResource("%s")' % [head, tex_id])
	_res("Script", "res://scripts/components/health.gd", "4_health")
	_res("Script", "res://scripts/enemies/bullet_emitter.gd", "5_emitter")
	var nodes := PackedStringArray(["\n".join(root),
		'[node name="CollisionShape2D" type="CollisionShape2D" parent="."]\nshape = SubResource("CircleShape2D_enemy")'])
	nodes.append_array(before)
	nodes.append('[node name="Body" type="Sprite2D" parent="."]\ntexture = ExtResource("3_tex")')
	nodes.append_array(after)
	nodes.append('[node name="Health" type="Node" parent="."]\nscript = ExtResource("4_health")')
	var emitter_pos := "\nposition = Vector2(0, 2)" if attack == "popout" else ""
	nodes.append('[node name="BulletEmitter" type="Node2D" parent="."]%s\nscript = ExtResource("5_emitter")' % emitter_pos)
	var radius: float = float(p.get("hitbox", Kinds.SIZES[size].hitbox))
	return "[gd_scene format=3]\n\n%s\n\n[sub_resource type=\"CircleShape2D\" id=\"CircleShape2D_enemy\"]\nradius = %s\n\n%s\n" \
		% ["\n".join(_ext), _num(radius), "\n\n".join(nodes)]


func _res(type: String, path: String, id: String) -> String:
	_ext.append('[ext_resource type="%s" path="%s" id="%s"]' % [type, path, id])
	return id


func _write(path: String, text: String) -> String:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return "Can't write " + path
	file.store_string(text)
	return ""


static func _num(value: Variant) -> String:
	var f := float(value)
	return str(int(f)) + ".0" if is_equal_approx(f, roundf(f)) else str(snappedf(f, 0.001))
