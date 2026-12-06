extends Node
## Autoload "AudioManager": plays sound effects by name and loops the music.
## Sounds are files in assets/audio/sfx/<name>.wav (or .ogg / .mp3), so a new
## file with the same name replaces a placeholder. Missing files are skipped.
## Volumes live on the "Sfx" and "Music" buses (default_bus_layout.tres).

const SFX_DIR: String = "res://assets/audio/sfx/"
const MUSIC_PATH: String = "res://assets/audio/music/theme"
const EXTENSIONS: Array[String] = ["ogg", "wav", "mp3"]
## The same sound never starts twice within this many seconds (rapid fire).
const MIN_GAP: float = 0.035
const VOICES: int = 12

## Small random pitch change so repeated sounds don't feel robotic.
@export var pitch_jitter: float = 0.06

var _streams: Dictionary = {}
var _last_played: Dictionary = {}
var _voices: Array[AudioStreamPlayer] = []
var _next_voice: int = 0
var _music: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in VOICES:
		var voice := AudioStreamPlayer.new()
		voice.bus = &"Sfx"
		add_child(voice)
		_voices.append(voice)
	_music = AudioStreamPlayer.new()
	_music.bus = &"Music"
	_music.stream = _load(MUSIC_PATH)
	_music.finished.connect(_music.play)  # loop, whatever the file format
	add_child(_music)
	GameState.state_changed.connect(_on_state_changed)


## Stop everything on quit so no playback is left running.
func _exit_tree() -> void:
	_music.stop()
	_music.stream = null
	for voice in _voices:
		voice.stop()
		voice.stream = null
	_streams.clear()


func play(sound: StringName, volume_db: float = 0.0) -> void:
	var now: float = Time.get_ticks_msec() / 1000.0
	if now - float(_last_played.get(sound, -1.0)) < MIN_GAP:
		return
	var stream: AudioStream = _stream(sound)
	if stream == null:
		return
	_last_played[sound] = now
	var voice: AudioStreamPlayer = _voices[_next_voice]
	_next_voice = (_next_voice + 1) % VOICES
	voice.stream = stream
	voice.volume_db = volume_db
	voice.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	voice.play()


func play_music() -> void:
	if _music.stream and not _music.playing:
		_music.play()


## For the future Settings screen: 0.0 = silent, 1.0 = default level.
func set_bus_volume(bus: StringName, linear: float) -> void:
	var index: int = AudioServer.get_bus_index(bus)
	if index >= 0:
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(linear, 0.0001)))


func _stream(sound: StringName) -> AudioStream:
	if not _streams.has(sound):
		_streams[sound] = _load(SFX_DIR + sound)
	return _streams[sound]


func _load(path_without_extension: String) -> AudioStream:
	for ext in EXTENSIONS:
		var path: String = "%s.%s" % [path_without_extension, ext]
		if ResourceLoader.exists(path):
			return load(path) as AudioStream
	return null


func _on_state_changed(new_state: int) -> void:
	match new_state:
		GameState.State.PLAYING, GameState.State.MENU:
			play_music()
		GameState.State.WON:
			play(&"win")
		GameState.State.GAME_OVER:
			play(&"game_over")