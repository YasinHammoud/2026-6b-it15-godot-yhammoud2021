class_name MusicalBoat
extends Boss
## The Musical Boat, after al-Jazari's boat of automatic musicians. It drifts in a figure of
## eight on its pool while its players go through a song of `song_beats` beats, over and over
## (BossPhase "Song": who plays on which beat). Every bullet is a NoteBullet: it moves in the
## first part of a beat and hangs still in the rest, so you walk between the notes in time.
## Every `encore_every`th song ends in an encore: silence, every note still in the air glows,
## then they all turn and fly at the player. The song is the boss's own timer, not the music.

## How far it drifts from where it was placed.
@export var drift: Vector2 = Vector2(150.0, 55.0)
## The chords of its music (docs/music, Boat), one every `chord_time` s: 0 D, 1 Gm, 2 Cm, 3 Eb.
@export var harmony: Array[int] = [0, 0, 1, 1, 2, 2, 0, 0, 1, 2, 3, 3, 1, 2, 0, 0, 0, 3, 1, 1, 2, 3, 0, 0]
@export var chord_time: float = 4.0

## Notes of those chords in half steps above D.
const CHORDS: Array[PackedInt32Array] = [[0, 4, 7], [0, 5, 8], [1, 5, 10], [1, 5, 8]]

var _home: Vector2
var _sail: float = 0.0
var _bob: float = 0.0
var _beat: int = -1
## Seconds into the current beat (negative: the pause before a song).
var _song_time: float = 0.0
var _encore_left: float = 0.0
var _encore_done: bool = false

@onready var _hull: Sprite2D = $Body/Hull
@onready var _players: Array[BoatMusician] = [$Body/Drummer, $Body/Flutist, $Body/Harpist, $Body/Tambourine]


func _ready() -> void:
	phase_changed.connect(_on_phase_changed)
	super._ready()
	_home = global_position


func _exit_tree() -> void:
	NoteBullet.end_song()


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	delta *= TimeWarp.enemy_scale()
	_drift_on(delta)
	if player == null or not player.visible:
		return
	if _encore_left > 0.0:
		_hold(delta, player)
	else:
		_play_on(delta)
	for musician in _players:
		musician.tick(delta)


func _drift_on(delta: float) -> void:
	var speed: float = current_phase().move_speed
	_sail += delta * speed / maxf(drift.x, 1.0)
	_bob += delta
	var spot: Vector2 = _home + Vector2(sin(_sail), sin(_sail * 2.0)) * drift
	velocity = ((spot - global_position) * 4.0).limit_length(speed * 2.0) * TimeWarp.enemy_scale()
	move_and_slide()
	_body.position.y = roundf(sin(_bob * 2.0) * 1.5)


func _play_on(delta: float) -> void:
	var phase := current_phase()
	_song_time += delta
	if _song_time >= phase.beat_time:
		_song_time -= phase.beat_time
		_beat += 1
		if _encore_due(phase):
			_start_encore(phase)
			return
		_play_beat(phase)
	var share: float = fposmod(_song_time / phase.beat_time, 1.0)
	NoteBullet.flow = _step(share, phase.move_share)
	var next: Array[BoatMusician] = _on_beat(phase, _beat + 1)
	for musician in _players:
		musician.warn(share if musician in next and _song_time >= 0.0 else 0.0)


## A smooth step over the first `move_share` of the beat, then a rest. It averages 1 over
## the beat, so `bullet_speed` is still how far a note gets in a second.
func _step(share: float, move_share: float) -> float:
	return PI / 2.0 / move_share * sin(PI * share / move_share) if share < move_share else 0.0


func _play_beat(phase: BossPhase) -> void:
	_encore_done = false
	_hull.frame = posmod(_beat, _hull.hframes)  # the peg cylinder turns on
	AudioManager.play(&"note_tek", -9.0 if _beat % 2 == 1 else -14.0)  # a soft hand drum on every beat
	for part in phase.song_parts:
		if part.beats.has(_beat % phase.song_beats):
			_players[part.player].play(part.attack, _chord())


## The notes that fit its music right now.
func _chord() -> PackedInt32Array:
	var bar: int = floori(AudioManager.music_position() / chord_time)
	return CHORDS[harmony[bar % harmony.size()]]


func _on_beat(phase: BossPhase, beat: int) -> Array[BoatMusician]:
	var found: Array[BoatMusician] = []
	for part in phase.song_parts:
		if part.beats.has(beat % phase.song_beats):
			found.append(_players[part.player])
	return found


func _encore_due(phase: BossPhase) -> bool:
	if phase.encore_every <= 0 or _encore_done or _beat <= 0 or _beat % phase.song_beats != 0:
		return false
	return (_beat / phase.song_beats) % phase.encore_every == 0


func _start_encore(phase: BossPhase) -> void:
	_encore_left = phase.encore_hold
	NoteBullet.flow = 0.0
	for musician in _players:
		musician.hush()


## Silence: every note hangs and glows, then all of them turn to the player.
func _hold(delta: float, player: Node2D) -> void:
	var phase := current_phase()
	_encore_left -= delta
	NoteBullet.glow = clampf(1.0 - _encore_left / phase.encore_hold, 0.0, 1.0)
	if _encore_left > 0.0:
		return
	NoteBullet.glow = 0.0
	_encore_done = true
	_beat -= 1
	_song_time = phase.beat_time  # the first beat of the next song starts right away
	for note: Node in get_tree().get_nodes_in_group(&"enemy_bullets"):
		if note is NoteBullet:
			var bullet := note as NoteBullet
			var speed: float = bullet.velocity.length() * phase.encore_speed
			bullet.setup(bullet.global_position, bullet.global_position.direction_to(player.global_position) * speed, bullet.damage)
	AudioManager.play(&"chime", -3.0)
	Fx.shake(self, &"volley")


## Every phase is a new song, after a short silence.
func _on_phase_changed(index: int) -> void:
	_encore_left = 0.0
	_encore_done = false
	NoteBullet.glow = 0.0
	_beat = -1
	_song_time = -data.phase_change_pause if index > 0 else -0.6
	for musician in _players:
		musician.hush()


## Entrance: the players join in one after another, then all play at once and stop.
func play_intro(intro: BossIntro) -> void:
	for musician in _players:
		intro.sound(BoatMusician.SOUNDS[musician.instrument], -3.0)
		intro.tween.tween_callback(musician.pose.bind(true))
		intro.tween.tween_property(_hull, ^"frame", (_hull.frame + 1) % _hull.hframes, 0.0)
		intro.tween.tween_interval(0.28)
		intro.tween.tween_callback(musician.pose.bind(false))
	for musician in _players:
		intro.sound(BoatMusician.SOUNDS[musician.instrument], -5.0)
		intro.tween.tween_callback(musician.pose.bind(true))
	intro.shake(&"volley")
	intro.tween.tween_interval(0.35)
	for musician in _players:
		intro.tween.tween_callback(musician.pose.bind(false))
