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
## Set while a dev test fight runs: the save file is left alone. Kept by restart().
var practice: PracticeSetup = null
## The last test fight picked, so the DevPanel opens with it again.
var last_practice: PracticeSetup = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	if state == State.PLAYING:
		run_time += delta


func _unhandled_input(event: InputEvent) -> void:
	if state == State.MENU:
		return  # the menu has its own buttons
	if event.is_action_pressed("pause"):
		toggle_pause()
	elif event.is_action_pressed("restart") and state != State.PLAYING:  # R also reloads in play
		restart()
	elif event.is_action_pressed("menu") and state != State.PLAYING:
		go_to_menu()


func start_game() -> void:
	get_tree().paused = false
	score = 0
	health = START_HEALTH
	run_time = 0.0
	rooms_cleared = 0
	cogs = 0
	score_changed.emit(score)
	cogs_changed.emit(cogs)
	health_changed.emit(health)
	if practice == null:
		Unlocks.begin_run()
	_set_state(State.PLAYING)


## Called by the workshop's tower door.
func play() -> void:
	practice = null
	get_tree().paused = false
	get_tree().change_scene_to_file(GAME_SCENE)  # main.gd then calls start_game()


## Dev builds only: a test fight in the arena with what `setup` picks.
func go_to_arena(setup: PracticeSetup) -> void:
	if not OS.is_debug_build():
		return
	practice = setup
	last_practice = setup
	get_tree().paused = false
	get_tree().change_scene_to_file(ARENA_SCENE)  # test_arena.gd then calls start_game()


## The watchmaker's workshop between runs (menu Play, run-end screen).
func go_to_workshop() -> void:
	practice = null
	get_tree().paused = false
	get_tree().change_scene_to_file(WORKSHOP_SCENE)  # workshop.gd then calls enter_menu()


## Back to the main menu (from pause, game over or win).
func go_to_menu() -> void:
	practice = null
	get_tree().paused = false
	get_tree().change_scene_to_file(MENU_SCENE)  # main_menu.gd then calls enter_menu()


func enter_menu() -> void:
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
		_set_state(State.GAME_OVER)


func win() -> void:
	if state == State.PLAYING:
		if practice == null:
			Unlocks.end_run(true, score, cogs)
		_set_state(State.WON)


func toggle_pause() -> void:
	if state == State.PLAYING:
		_set_state(State.PAUSED)
	elif state == State.PAUSED:
		_set_state(State.PLAYING)


## Reloads the main scene; its _ready calls start_game() again.
func restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _set_state(new_state: State) -> void:
	state = new_state
	get_tree().paused = state == State.PAUSED
	state_changed.emit(state)
