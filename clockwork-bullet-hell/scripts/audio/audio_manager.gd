extends Node
## Autoload "AudioManager": plays sound effects and loops music tracks by name.
## Sounds are files in assets/audio/sfx/<name>.wav (or .ogg / .mp3), so a new
## file with the same name replaces a placeholder. Missing files are skipped. Files called
## <name>_2, <name>_3 are other takes of it: never the same one twice in a row.
## Music is assets/audio/music/<track>: `theme` in the menu, every Stage and boss has its own.
## A track with a second file `<track>_hot` has two layers that run in step: `heat(true)`
## fades the hot one in (a fight on a floor, a boss's last phase).
## Volumes live on the "Sfx" and "Music" buses (default_bus_layout.tres); Settings sets them.

const SFX_DIR: String = "res://assets/audio/sfx/"
const MUSIC_DIR: String = "res://assets/audio/music/"
const THEME: StringName = &"theme"
const SILENT_DB: float = -50.0
const EXTENSIONS: Array[String] = ["ogg", "wav", "mp3"]
## The same sound never starts twice within this many seconds (rapid fire).
const MIN_GAP: float = 0.035
const VOICES: int = 24
## Bells and tunes: they stay in tune, without `pitch_jitter`.
const TONAL: Array[StringName] = [&"chime", &"clock_strike", &"end_bell", &"wave_bell", &"room_clear", &"win",
	&"game_over", &"unlock", &"pickup", &"mechanism_pins", &"copy_wake", &"note_flute", &"note_harp",
	&"boss_slam", &"boss_phase", &"watch_ability"]
## `play_note` has a file every this many half steps.
const NOTE_STEP: int = 5
## Seconds the audio thread gets to let go of stopped streams before the game quits.
const QUIT_DELAY: float = 0.15

## Small random pitch change so repeated sounds don't feel robotic.
@export var pitch_jitter: float = 0.06

## Sound name -> its takes (Array[AudioStream], empty = no file).
var _streams: Dictionary = {}
var _last_take: Dictionary = {}
var _last_played: Dictionary = {}
var _voices: Array[AudioStreamPlayer] = []
var _next_voice: int = 0
## What plays when nothing asks for a track of its own; a Stage sets it (empty = silence).
var base_track: StringName = THEME
## The track that plays now, and the one fading out under it.
var _music: AudioStreamPlayer
var _old_music: AudioStreamPlayer
var _track: StringName = &""
var _was_paused: bool = false
var _fade: Tween
## The two layers of the track that plays now (null = it has only one).
var _layers: AudioStreamSynchronized
var _hot: bool = false
var _heat_fade: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in VOICES:
		var voice := AudioStreamPlayer.new()
		voice.bus = &"Sfx"
		add_child(voice)
		_voices.append(voice)
	_music = _new_music_player()
	_old_music = _new_music_player()
	GameState.state_changed.connect(_on_state_changed)
	get_tree().auto_accept_quit = false  # closing the window goes through quit_game()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit_game()


## Quits the game. Stopped streams are only dropped by the audio thread on its next mix,
## so the music stops first and the game waits a moment (else theme.ogg is still in use at exit).
func quit_game() -> void:
	_release_audio()
	await get_tree().create_timer(QUIT_DELAY, true, false, true).timeout
	get_tree().quit()


func _exit_tree() -> void:
	_release_audio()


## Stops and drops every stream, so no track is still in use at exit.
func _release_audio() -> void:
	for tween: Tween in [_fade, _heat_fade]:
		if tween:
			tween.kill()
	for player: AudioStreamPlayer in [_music, _old_music] + _voices:
		player.stop()
		player.stream = null
	_layers = null
	_streams.clear()


func play(sound: StringName, volume_db: float = 0.0) -> void:
	var now: float = Time.get_ticks_msec() / 1000.0
	if now - float(_last_played.get(sound, -1.0)) < MIN_GAP:
		return
	var takes: Array[AudioStream] = _takes(sound)
	if takes.is_empty():
		return
	_last_played[sound] = now
	var take: int = randi() % takes.size()
	if takes.size() > 1 and take == int(_last_take.get(sound, -1)):
		take = (take + 1) % takes.size()
	_last_take[sound] = take
	_start(takes[take], volume_db, 1.0 if sound in TONAL else 1.0 + randf_range(-pitch_jitter, pitch_jitter))


## One note of an instrument, `half_steps` above its lowest file (<instrument>_0, _5, _10...).
func play_note(instrument: StringName, half_steps: int, volume_db: float = 0.0) -> void:
	var file: int = maxi(roundi(float(half_steps) / NOTE_STEP) * NOTE_STEP, 0)
	var takes: Array[AudioStream] = _takes(StringName("%s_%d" % [instrument, file]))
	if not takes.is_empty():
		_start(takes[0], volume_db, pow(2.0, (half_steps - file) / 12.0))


func _start(stream: AudioStream, volume_db: float, pitch: float) -> void:
	var voice: AudioStreamPlayer = _voices[_next_voice]
	_next_voice = (_next_voice + 1) % VOICES
	voice.stream = stream
	voice.volume_db = volume_db
	voice.pitch_scale = pitch
	voice.play()


## Seconds into the track that plays now (it starts over with every loop).
func music_position() -> float:
	if not _music.playing or _music.stream == null:
		return 0.0
	var length: float = _layers.get_sync_stream(0).get_length() if _layers else _music.stream.get_length()
	return fmod(_music.get_playback_position(), maxf(length, 0.01))


## Loops `track`, while the one before fades out in `fade` seconds. `in_step` starts it where
## the old one is now (two versions of the same piece).
func play_music(track: StringName = base_track, fade: float = 0.8, in_step: bool = false) -> void:
	if track == &"":
		stop_music(fade)
		return
	if not is_inside_tree() or (track == _track and _music.playing):
		return
	var stream: AudioStream = _load_music(track)
	if stream == null:
		return
	var from: float = _music.get_playback_position() if in_step and _music.playing else 0.0
	stop_music(fade)
	_track = track
	_layers = stream as AudioStreamSynchronized
	_hot = false
	_music.stream = stream
	_music.volume_db = 0.0
	_music.play(from)


## Fades the hot layer of the track in or out. Tracks without one don't change.
func heat(on: bool, fade: float = 1.2) -> void:
	if on == _hot:
		return
	_hot = on
	if _heat_fade:
		_heat_fade.kill()
	if _layers == null:
		return
	var from: float = db_to_linear(_layers.get_sync_stream_volume(1))
	_heat_fade = create_tween()
	_heat_fade.tween_method(_set_heat.bind(_layers), from, 1.0 if on else 0.0, fade if on else fade * 2.0)


func _set_heat(share: float, layers: AudioStreamSynchronized) -> void:
	layers.set_sync_stream_volume(1, maxf(linear_to_db(share), SILENT_DB))


func stop_music(fade: float = 0.8) -> void:
	if not is_inside_tree():
		return
	_track = &""
	if _fade:
		_fade.kill()
	var fading: AudioStreamPlayer = _music
	_music = _old_music
	_old_music = fading
	_music.stop()
	if fading.playing:
		_fade = create_tween()
		_fade.tween_property(fading, ^"volume_db", SILENT_DB, fade)
		_fade.tween_callback(fading.stop)


func _load_music(track: StringName) -> AudioStream:
	var cold: AudioStream = _load(MUSIC_DIR + track)
	var hot: AudioStream = _load(MUSIC_DIR + track + "_hot")
	for layer: AudioStream in [cold, hot]:
		if layer is AudioStreamOggVorbis:
			(layer as AudioStreamOggVorbis).loop = true
	if cold == null or hot == null:
		return cold
	var both := AudioStreamSynchronized.new()
	both.stream_count = 2
	both.set_sync_stream(0, cold)
	both.set_sync_stream(1, hot)
	both.set_sync_stream_volume(1, SILENT_DB)
	return both


func _new_music_player() -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = &"Music"
	player.finished.connect(player.play)  # loop, whatever the file format
	add_child(player)
	return player


func _takes(sound: StringName) -> Array[AudioStream]:
	if not _streams.has(sound):
		var takes: Array[AudioStream] = []
		var next: AudioStream = _load(SFX_DIR + sound)
		while next:
			takes.append(next)
			next = _load("%s%s_%d" % [SFX_DIR, sound, takes.size() + 1])
		_streams[sound] = takes
	return _streams[sound]


func _load(path_without_extension: String) -> AudioStream:
	for ext in EXTENSIONS:
		var path: String = "%s.%s" % [path_without_extension, ext]
		if ResourceLoader.exists(path):
			return load(path) as AudioStream
	return null


func _on_state_changed(new_state: int) -> void:
	var resumed: bool = _was_paused and new_state == GameState.State.PLAYING
	_was_paused = new_state == GameState.State.PAUSED
	match new_state:
		GameState.State.MENU:
			base_track = THEME
			play_music()
		GameState.State.PLAYING:
			if not resumed:  # a boss's own track goes on after a pause
				play_music()
		GameState.State.WON:
			if GameState.ending:
				stop_music(4.0)  # the ending fades out quietly
			else:
				play(&"win")
		GameState.State.GAME_OVER:
			play(&"game_over")