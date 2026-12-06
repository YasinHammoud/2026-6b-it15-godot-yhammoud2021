extends Node2D
## Test arena: counts enemies, refills ticks on clear, restarts with R.

## Ticks given back when every enemy in the room is dead (see GDD).
@export var clear_refill_ticks: int = 1

var _enemies_left: int = 0

@onready var _player: Player = $Player
@onready var _hud: Hud = $Hud
@onready var _enemies: Node2D = $Enemies


func _ready() -> void:
	_hud.bind(_player)
	_player.died.connect(_on_player_died)
	for child in _enemies.get_children():
		var enemy := child as Enemy
		if enemy:
			_enemies_left += 1
			enemy.died.connect(_on_enemy_died)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()


func _on_enemy_died(_enemy: Enemy) -> void:
	_enemies_left -= 1
	if _enemies_left > 0 or not _player.health.is_alive():
		return
	for bullet: Node in get_tree().get_nodes_in_group("enemy_bullets"):
		bullet.queue_free()
	_player.health.heal(clear_refill_ticks)
	_hud.show_message("ROOM CLEARED  +%d tick\nPress R to play again" % clear_refill_ticks)


func _on_player_died() -> void:
	_hud.show_message("YOUR WATCH STOPPED\nPress R to restart")
