extends Node
## Autoload "GameState": the run's state, score and health (in watch ticks).
## Gameplay nodes report to it and listen to its signals (signal up, call down).
## Runs while the tree is paused, so pause and restart always work.

enum State { MENU, PLAYING, PAUSED, GAME_OVER, WON }

signal state_changed(new_state: State)
signal score_changed(new_score: int)
signal health_changed(new_health: int)
signal cogs_changed(new_cogs: int)
## A player bullet hit something for mount (winds the watch's spring).
signal damage_dealt(amount: int)

## The 12 ticks of the wristwatch.
const START_HEALTH: int = 12
const MENU_SCENE: String = "res://ui/menu/main_menu.tscn"
const GAME_SCENE: String = "res://scenes/main.tscn"
const WORKSHOP_SCENE: String = "res://scenes/hub/workshop.tscn"
const FLASHBACK_SCENE: String = "res://scenes/story/flashback.tscn"
const INTRO_SCENE: String = "res://ui/story/intro.tscn"
## The room behind the dial, where the ending starts.
const ENDING_SCENE: String = "res://scenes/story/dial_back_room.tscn"
## Its five pictures.
const PICTURES_SCENE: String = "res://ui/story/ending.tscn"
## Ticks given back when the player rides the lift to the next stage (GDD: +4).
const STAGE_BONUS_TICKS: int = 4
## If saving on the way to the menu fails, it is tried once more after this long.
const SAVE_AGAIN_MSEC: int = 200
## Dev builds only: the test arena (see scripts/dev/).
const ARENA_SCENE: String = "res://scenes/dev/test_arena.tscn"

var state: State = State.MENU
var score: int = 0
var health: int = START_HEALTH
## Brass cogs: the run's currency, dropped by enemies and spent in shops.
var cogs: int = 0
## Run stats for the win and death screen (the Stage sets rooms_total and counts clears).
var run_time: float = 0.0
var rooms_cleared: int = 0
var rooms_total: int = 0
## What hit the player last (EnemyData, BossData or HazardData), for the death screen.
var last_hit_by: Resource = null
## The fittings worn when the last stair was climbed (the ending's scenes have none).
var won_with: Array[FittingData] = []
## The stage the run is on (1 = the first). Set by start_game() and next_stage().
var stage_number: int = 1
## What the player brings into the next stage while its scene loads (null otherwise).
var carry: RunCarry = null
## Set while a dev test fight runs: the save file is left alone. Kept by restart().
var practice: PracticeSetup = null
## The last test fight picked, so the DevPanel opens with it again.
var last_practice: PracticeSetup = null
## The intro was just watched: the workshop opens the master's note once.
var note_pending: bool = false
## The run is over and won, but the ending still plays (the result screen comes after it).
var ending: bool = false
## The ending was started from Collectibles: it leads to the workshop, not to a result.
var ending_replay: bool = false
## Scenes that load_ahead() has started to read.
var _ahead: PackedStringArray = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	if state == State.PLAYING and not ending:
		run_time += delta


func _unhandled_input(event: InputEvent) -> void:
	if state == State.MENU:
		return  # the menu has its own buttons
	if event.is_action_pressed("pause"):
		toggle_pause()
	elif state == State.PAUSED and Pad.is_pad(event):
		# One slip of the thumb must not end a run: the pause menu's buttons do that.
		if event.is_action_pressed(&"ui_cancel"):
			toggle_pause()
	elif event.is_action_pressed("restart") and state != State.PLAYING:  # R also reloads in play
		restart()
	elif event.is_action_pressed("menu") and state != State.PLAYING:
		go_to_menu()


func start_game() -> void:
	ending = false
	ending_replay = false
	get_tree().paused = false
	stage_number = 1
	carry = null
	score = 0
	health = START_HEALTH
	run_time = 0.0
	last_hit_by = null
	won_with = []
	rooms_cleared = 0
	cogs = 0
	score_changed.emit(score)
	cogs_changed.emit(cogs)
	health_changed.emit(health)
	if practice == null:
		Unlocks.begin_run()
		TowerMemory.begin_climb()
	_set_state(State.PLAYING)


## A later stage's scene is ready (its Stage has given `carry` to its Player):
## the run goes on with the same score, cogs, time and save-file run.
func continue_run() -> void:
	get_tree().paused = false
	carry = null
	score_changed.emit(score)
	cogs_changed.emit(cogs)
	health_changed.emit(health)
	_set_state(State.PLAYING)


## The lift was ridden: keeps `next` (the Player's state, +STAGE_BONUS_TICKS) and
## loads `scene_path`, whose main.gd then calls continue_run().
func next_stage(next: RunCarry, scene_path: String) -> void:
	if state != State.PLAYING:
		return
	next.health = mini(next.health + STAGE_BONUS_TICKS, START_HEALTH)
	carry = next
	stage_number += 1
	get_tree().paused = false
	_change_to(scene_path)


## Called by the workshop's tower door.
func play() -> void:
	practice = null
	stage_number = 1  # offers read it in _ready, before start_game()
	get_tree().paused = false
	_change_to(GAME_SCENE)  # main.gd then calls start_game()


## Reads a big scene from disk in the background, so changing to it later doesn't freeze
## the game (the workshop does it for the first floor, a beaten boss for the next one).
func load_ahead(scene_path: String) -> void:
	if ResourceLoader.load_threaded_get_status(scene_path) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		ResourceLoader.load_threaded_request(scene_path)
		if not scene_path in _ahead:
			_ahead.append(scene_path)


## Waits for scenes still being read. The arena shares scripts with them, and the game can hang
## for good if both are loaded at the same moment.
func _finish_loading_ahead() -> void:
	for scene_path in _ahead:
		if ResourceLoader.load_threaded_get_status(scene_path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			ResourceLoader.load_threaded_get(scene_path)
	_ahead.clear()


## Changes to a scene that was perhaps loaded ahead (waits for the rest if it isn't done).
func _change_to(scene_path: String) -> void:
	var ready_scene: PackedScene = null
	if ResourceLoader.load_threaded_get_status(scene_path) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		ready_scene = ResourceLoader.load_threaded_get(scene_path) as PackedScene
	if ready_scene:
		get_tree().change_scene_to_packed(ready_scene)
	else:
		get_tree().change_scene_to_file(scene_path)


## Dev builds only: a test fight in the arena with what `setup` picks.
func go_to_arena(setup: PracticeSetup) -> void:
	if not OS.is_debug_build():
		return
	practice = setup
	last_practice = setup
	stage_number = 1
	get_tree().paused = false
	_finish_loading_ahead()
	get_tree().change_scene_to_file(ARENA_SCENE if setup.arena == "" else setup.arena)  # test_arena.gd then calls start_game()


## Menu Play: the story parts not seen yet (see Unlocks.mark_seen), then the workshop.
func play_from_menu() -> void:
	if not Unlocks.has_seen(&"flashback"):
		go_to_flashback()
	elif not Unlocks.has_seen(&"intro"):
		go_to_intro()
	else:
		go_to_workshop()


## The flashback tutorial (first launch, or the menu's Tutorial button); leads to the
## intro. A practice game, so the save file's stats and unlocks are left alone.
func go_to_flashback() -> void:
	practice = PracticeSetup.new()
	get_tree().paused = false
	get_tree().change_scene_to_file(FLASHBACK_SCENE)  # flashback.gd then calls start_game()


## The story intro (first launch, or replayed from Collectibles); leads to the workshop.
func go_to_intro() -> void:
	practice = null
	get_tree().paused = false
	get_tree().change_scene_to_file(INTRO_SCENE)


## The watchmaker's workshop between runs (menu Play, run-end screen).
func go_to_workshop() -> void:
	practice = null
	get_tree().paused = false
	get_tree().change_scene_to_file(WORKSHOP_SCENE)  # workshop.gd then calls enter_menu()


## Back to the main menu (from pause, game over or win). Saves first: the menu may switch to
## the other save file, and what an abandoned run changed is only in memory.
func go_to_menu() -> void:
	if practice == null and Unlocks.save() != OK and not Unlocks.save_unreadable:
		OS.delay_msec(SAVE_AGAIN_MSEC)  # perhaps a virus scanner is still busy with the file
		Unlocks.save()
	practice = null
	get_tree().paused = false
	get_tree().change_scene_to_file(MENU_SCENE)  # main_menu.gd then calls enter_menu()


func enter_menu() -> void:
	ending = false
	ending_replay = false
	_set_state(State.MENU)


func add_score(points: int) -> void:
	if state != State.PLAYING:
		return
	score += points
	score_changed.emit(score)


func add_cogs(amount: int) -> void:
	cogs += amount
	cogs_changed.emit(cogs)


## Pays `price` cogs if there are enough. Returns false (and pays nothing) otherwise.
func spend_cogs(price: int) -> bool:
	if cogs < price:
		return false
	cogs -= price
	cogs_changed.emit(cogs)
	return true


func report_damage(amount: int) -> void:
	if state == State.PLAYING:
		damage_dealt.emit(amount)


func damage_player(amount: int = 1) -> void:
	set_health(health - amount)


## The player's Health node reports every change here; 0 ends the run.
func set_health(value: int) -> void:
	if value == health:
		return
	health = maxi(value, 0)
	health_changed.emit(health)
	if health == 0:
		game_over()


func game_over() -> void:
	if state == State.PLAYING:
		if practice == null:
			Unlocks.end_run(false, score, cogs)
			TowerMemory.end_climb()
		_set_state(State.GAME_OVER)


func win() -> void:
	if state == State.PLAYING:
		if practice == null and not ending:  # the ending's run was counted at its start
			Unlocks.end_run(true, score, cogs)
			TowerMemory.end_climb()
		_set_state(State.WON)


## The last stair was climbed: the run is won and saved here, so closing the game during
## the ending loses nothing.
func go_to_ending() -> void:
	if state != State.PLAYING or ending:
		return
	Unlocks.end_run(true, score, cogs)
	TowerMemory.end_climb()
	ending = true
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player:
		won_with = player.fittings.all()
	get_tree().change_scene_to_file(ENDING_SCENE)


## The ending's scenes call this; started on its own (test arena, F6) nothing is saved.
func enter_ending() -> void:
	if not ending and practice == null:
		practice = PracticeSetup.new()
	ending = true
	_set_state(State.PLAYING)


## Watched again from Collectibles; a practice game, nothing is saved.
func replay_ending() -> void:
	practice = PracticeSetup.new()
	ending = true
	ending_replay = true
	get_tree().paused = false
	get_tree().change_scene_to_file(ENDING_SCENE)


## Only someone who saw it to the end once may skip it (test games always).
func can_skip_ending() -> bool:
	return practice != null or Unlocks.has_seen(&"ending")


## After the last picture, or skipped.
func finish_ending() -> void:
	if ending_replay:
		go_to_workshop()
	else:
		win()


func toggle_pause() -> void:
	if state == State.PLAYING:
		_set_state(State.PAUSED)
	elif state == State.PAUSED:
		_set_state(State.PLAYING)


## Starts the run again from stage 1 (a test fight reloads the arena).
## The scene's _ready calls start_game() again.
func restart() -> void:
	get_tree().paused = false
	carry = null
	if practice == null and stage_number > 1:
		stage_number = 1  # offers read it in _ready, before start_game()
		get_tree().change_scene_to_file(GAME_SCENE)
	else:
		get_tree().reload_current_scene()


func _set_state(new_state: State) -> void:
	state = new_state
	get_tree().paused = state == State.PAUSED
	state_changed.emit(state)
