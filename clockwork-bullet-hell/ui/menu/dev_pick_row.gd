@tool
class_name DevPickRow
extends HBoxContainer
## One enemy or boss in the DevPanel: its name and how many to spawn.
## Placed once per type in dev_panel.tscn; `scene` is what gets spawned.

@export var scene: PackedScene
@export var label_text: String = "Enemy":
	set(value):
		label_text = value
		if is_node_ready():
			$Name.text = value
## Instead of `scene`: an arena scene of its own, with the boss placed in it (the final boss).
@export_file("*.tscn") var arena: String = ""
## True for bosses (placed at the arena's BossSpawn instead of rolled in its SpawnAreas).
@export var boss: bool = false
## Enemies per unit of the count (2 = the Pump Pair: 1 means one pair).
@export var group_size: int = 1

var count: int:
	get:
		return int($Count.value) * group_size
	set(value):
		$Count.value = value / float(group_size)


func _ready() -> void:
	$Name.text = label_text
