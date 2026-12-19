class_name SongPart
extends Resource
## One musician's part in a phase of the Musical Boat's song: who plays, on which beats of
## the song (0 = the first), and with which numbers. How the bullets are laid out depends on
## the instrument (see BoatMusician).

@export var player: BoatMusician.Instrument = BoatMusician.Instrument.DRUM
@export var beats: PackedInt32Array = PackedInt32Array([0])
@export var attack: AttackData
