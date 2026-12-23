class_name ProofRules
extends Resource
## How long the tower remembers and how much proof it needs (data/tower/proof_rules.tres).

@export_group("Climbs")
## A climb is forgotten once this many newer ones count (see short_climb_fights).
@export var climbs_kept: int = 8
## Most climb files at once, short climbs included.
@export var files_kept: int = 24
## Each climb counts this much compared with the next newer one.
@export_range(0.0, 1.0) var age_weight: float = 0.7
## Climbs with fewer fights are proof too, but don't make older ones age: starting and
## quitting often must not make the tower forget.
@export var short_climb_fights: int = 3
@export_group("Known habits")
## A habit needs this many notes ...
@export var min_notes: int = 12
## ... from this many fights, however old.
@export var min_fights: int = 6
## The habit must show in this many separate fights: their own share is above its beginning, so
## that one or two strong fights can't make a habit.
@export var min_showing_fights: int = 4
## Weak votes (old climbs, few notes) prove less: together they must be worth this many full
## ones, or a single recent fight could outvote all the others.
@export var min_effective_fights: float = 3.0
## A fight with fewer notes about a habit has a weaker vote on it.
@export var full_fight_notes: int = 4
## The share must still be high enough after taking off this many standard errors: the more
## the fights differ, the more proof it takes.
@export var sure_errors: float = 1.0

@export_group("Personal patterns")
## A pattern needs this many notes ...
@export var pattern_notes: int = 15
## ... from this many fights ...
@export var pattern_fights: int = 5
## ... in this many climbs, both in its situation and outside it.
@export var pattern_climbs: int = 2
## The share must be this much higher than otherwise ...
@export_range(0.0, 1.0) var pattern_difference: float = 0.3
## ... and at least half of that, and this much, among notes from the same part of the same climb ...
@export_range(0.0, 1.0) var pattern_nearby: float = 0.2
## ... and this much higher is full strength.
@export_range(0.0, 1.0) var pattern_full: float = 0.6
## Luck: the notes are shuffled this often, and a pattern has to be clearer than the clearest
## thing found in this many of the copies.
@export var shuffles: int = 100
@export var beats: int = 95
## If the answer is a habit anyway, the pattern's share has to be this much above it.
@export_range(0.0, 1.0) var over_habit: float = 0.2
## Two pieces are one too many if one of them alone makes this part of the difference.
@export_range(0.0, 1.0) var piece_alone: float = 0.8
## Rejected patterns to keep for the debug view.
@export var rejected_kept: int = 20
