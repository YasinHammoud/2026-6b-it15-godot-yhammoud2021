class_name HabitTracker
extends Node
## Watches the player fight in The Tower Remembers and writes down their choices as MomentNotes
## for TowerMemory. It knows when a fight runs, when a choice counts and what the situation is;
## the children find the moments: `Danger` (DangerWatcher), `Watch` (WatchWatcher) and `Place`
## (PlaceWatcher). Placed in every stage after the Player, so that it sees where they went this
## frame. It is off when nothing records.

signal noted(note: MomentNote)

@export var player: Player
@export var rules: TrackingRules
## The test arena: notes are made and shown, but TowerMemory doesn't keep them.
@export var live: bool = false

## Moments that were no choice (`forced`), no danger after all (`false_alarm`), or over before
## anybody could react, because the player was moving anyway (`drift`).
var discarded: Dictionary[StringName, int] = {&"forced": 0, &"false_alarm": 0, &"drift": 0}
var _room: Room
var _fighting: bool = false
## Seconds of this fight in which the player was in control.
var _fight_time: float = 0.0
var _in_control: bool = false
var _recording: bool = false

@onready var danger: DangerWatcher = $Danger
@onready var watch: WatchWatcher = $Watch
@onready var place: PlaceWatcher = $Place


func _ready() -> void:
	set_physics_process(false)
	danger.setup(self)
	watch.setup(self)
	place.setup(self)
	player.watch_slot.about_to_use.connect(_on_watch_about_to_use)
	player.watch_slot.used.connect(_on_watch_used)
	player.died.connect(_end_fight)


func _exit_tree() -> void:
	_end_fight()


## Called by the Stage (and the test arena) for every room the player enters.
func enter_room(room: Room) -> void:
	_end_fight()
	_room = room
	set_physics_process(live or TowerMemory.is_recording())


func _physics_process(delta: float) -> void:
	if _fighting and _room.is_cleared:
		_end_fight()
	var enemies: int = living_enemies().size()
	if not _fighting and enemies > 0:
		_fighting = true
		_fight_time = 0.0
	_in_control = (_fighting and enemies > 0 and player.can_process() and player.health.is_alive()
		and GameState.state == GameState.State.PLAYING and not GameState.ending)
	_recording = _in_control and not player.health.is_invulnerable()
	if _fighting and player.can_process():
		_fight_time += delta
	danger.tick(delta)
	watch.tick(delta)
	place.tick(delta)


## From the first living enemy until the room is cleared, the player dies or leaves. The
## pauses between waves belong to it.
func in_fight() -> bool:
	return _fighting


## Enemies are there and the player can do something about them (a boss's entrance and other
## scenes hold them).
func is_in_control() -> bool:
	return _in_control


## What they do now counts. It doesn't while nothing can hurt them. As of the last frame: a
## dash or a lunge makes them untouchable at once, but pressing it still counts.
func is_recording() -> bool:
	return _recording


## The room the player is in.
func current_room() -> Room:
	return _room


func living_enemies() -> Array[Node]:
	return _room.get_enemies().filter(func(enemy: Node) -> bool:
		var health := enemy.get(&"health") as Health
		return health == null or health.is_alive())


## The situation right now, as pieces of a note.
func situation() -> Dictionary[StringName, StringName]:
	var enemies: Array[Node] = living_enemies()
	var slot: WatchSlot = player.watch_slot
	var wound: bool = slot.wind >= 1.0 and not slot.is_lent()
	return {
		&"health": &"low" if player.health.hp <= rules.low_health else &"fine",
		&"enemies": &"one" if enemies.size() <= 1 else (&"few" if enemies.size() <= rules.few_enemies else &"many"),
		&"fight": &"start" if _fight_time < rules.start_seconds else &"running",
		&"against": &"boss" if enemies.any(func(enemy: Node) -> bool: return enemy is Boss and not enemy is MiniBoss) else &"room",
		&"bullets": &"many" if _many_bullets() else &"few",
		&"wound": &"yes" if wound else &"no",
		&"gun": _name_of(player.gun.data),
		&"worn": _name_of(slot.watch),
	}


## Writes a note down. `possible` never has `none`. `chances`: see MomentNote.
func note(question: StringName, answer: StringName, possible: Array[StringName], at: Dictionary[StringName, StringName],
		chances: Dictionary[StringName, float] = {}) -> void:
	var made := MomentNote.new()
	made.question = question
	made.answer = answer
	made.possible = possible
	made.situation = at
	made.chances = chances
	TowerMemory.add_note(made)
	noted.emit(made)


## A moment was thrown away (see `discarded`).
func discard(kind: StringName) -> void:
	discarded[kind] += 1
	TowerMemory.add_discarded(kind)


func _many_bullets() -> bool:
	var count: int = 0
	var reach: float = rules.bullet_radius * rules.bullet_radius
	for bullet: Node2D in get_tree().get_nodes_in_group(&"enemy_bullets"):
		if bullet.global_position.distance_squared_to(player.global_position) <= reach:
			count += 1
			if count >= rules.many_bullets:
				return true
	return false


## A watch or gun is called by its file.
func _name_of(gear: Resource) -> StringName:
	return StringName(gear.resource_path.get_file().get_basename()) if gear else &""


## Nothing has been spent and nothing has happened yet. After before_watch(),
## danger.is_watch_needed() says whether a bullet would hit them without it.
func _on_watch_about_to_use() -> void:
	danger.before_watch()
	watch.used()


## One place for the use, so that the order is certain: `danger` closes its moment last.
func _on_watch_used(_watch: WatchData) -> void:
	danger.watch_used()


func _end_fight() -> void:
	if not _fighting:
		return
	_fighting = false
	_in_control = false
	_recording = false
	danger.drop()
	watch.drop()
	place.drop()
	TowerMemory.finish_fight()
