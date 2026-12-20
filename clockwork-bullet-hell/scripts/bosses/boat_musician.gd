class_name BoatMusician
extends Node2D
## One of the Musical Boat's four players. The boat tells it when to play; the instrument
## decides the pattern:
## - DRUM: a ring of `ring_count`, turned half a gap every time.
## - FLUTE: a run of `repeat_count` aimed notes, one every `repeat_interval` s.
## - HARP: `row_bullets` strings side by side, `row_spacing` px apart, towards the player.
## - TAMBOURINE: an aimed fan of `fan_count`.
## Flute and harp play the notes of the `chord` the boat hands them (half steps above D).

enum Instrument { DRUM, FLUTE, HARP, TAMBOURINE }

const SOUNDS: Array[StringName] = [&"note_drum", &"note_flute", &"note_harp", &"note_tambourine"]
const PLAY_TIME: float = 0.25
## The harp's chord: so many strings, so many seconds apart.
const STRUM_NOTES: int = 4
const STRUM_GAP: float = 0.04

@export var instrument: Instrument = Instrument.DRUM

var _turn: float = 0.0
var _run_left: int = 0
var _run_timer: float = 0.0
var _playing: float = 0.0
var _chord: PackedInt32Array
## Which note of the run or strum comes next, and how many the strum still has.
var _note: int = 0
var _strum_left: int = 0
var _strum_timer: float = 0.0

@onready var _sprite: Sprite2D = $Sprite
@onready var _emitter: BulletEmitter = $BulletEmitter


## Leans in and brightens before it plays, `share` 0 to 1.
func warn(share: float) -> void:
	_sprite.scale = Vector2.ONE * (1.0 + 0.18 * share)
	_sprite.self_modulate = Color.WHITE.lerp(Color(1.5, 1.4, 1.15), share)


func play(attack: AttackData, chord: PackedInt32Array) -> void:
	_emitter.attack = attack
	_playing = PLAY_TIME
	_chord = chord
	_note = 0
	if instrument == Instrument.DRUM or instrument == Instrument.TAMBOURINE:
		AudioManager.play(SOUNDS[instrument], -4.0)
	match instrument:
		Instrument.DRUM:
			for i in attack.ring_count:
				_emitter.fire(_turn + TAU * i / attack.ring_count)
			_turn += PI / maxi(attack.ring_count, 1)
		Instrument.FLUTE:
			_run_left = attack.repeat_count
			_run_timer = 0.0
		Instrument.HARP:
			_strings(attack)
			_strum_left = STRUM_NOTES
			_strum_timer = 0.0
		Instrument.TAMBOURINE:
			_emitter.perform(BulletEmitter.Pattern.FAN)


## Holds the playing pose, lit up, without a note (the boat's entrance).
func pose(on: bool) -> void:
	_sprite.frame = 1 if on else 0
	warn(1.0 if on else 0.0)


## Stops a run halfway (the encore silences everyone).
func hush() -> void:
	_run_left = 0
	_strum_left = 0
	warn(0.0)


## Called by the boat every frame with the warped delta.
func tick(delta: float) -> void:
	_playing = maxf(_playing - delta, 0.0)
	_sprite.frame = 1 if _playing > 0.0 or _run_left > 0 else 0
	_strum_timer -= delta
	if _strum_left > 0 and _strum_timer <= 0.0:
		_strum_timer += STRUM_GAP
		_strum_left -= 1
		_sing(-5.0)
	if _run_left <= 0:
		return
	_run_timer -= delta
	while _run_timer <= 0.0 and _run_left > 0:
		_run_timer += _emitter.attack.repeat_interval
		_run_left -= 1
		_emitter.fire(_emitter.aim_angle())
		_sing(-6.0)


## The next note up the chord, and on into the next octave.
func _sing(volume_db: float) -> void:
	var half_steps: int = _chord[_note % _chord.size()] + 12 * (_note / _chord.size())
	AudioManager.play_note(SOUNDS[instrument], half_steps, volume_db)
	_note += 1


func _strings(attack: AttackData) -> void:
	var angle: float = _emitter.aim_angle()
	var side: Vector2 = Vector2.from_angle(angle).orthogonal()
	for i in attack.row_bullets:
		var offset: float = (i - (attack.row_bullets - 1) / 2.0) * attack.row_spacing
		_emitter.fire(angle, _emitter.global_position + side * offset)
