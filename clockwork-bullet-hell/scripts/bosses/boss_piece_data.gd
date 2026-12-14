class_name BossPieceData
extends Resource
## Numbers for one breakable boss piece (BossPiece). One .tres per piece in data/bosses/.

@export var display_name: String = "Piece"
@export var max_hp: int = 40
## Added to the score when the piece breaks.
@export var score: int = 300
## Dropped on the floor when it breaks (run-only, fitted with E). Empty = no drop.
@export var fitting: FittingData
