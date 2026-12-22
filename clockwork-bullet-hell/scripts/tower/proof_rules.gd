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
## Weak votes (old climbs, few notes) prove less: together they must be worth this many full
## ones, or a single recent fight could outvote all the others.
@export var min_effective_fights: float = 3.0
## A fight with fewer notes about a habit has a weaker vote on it.
@export var full_fight_notes: int = 4
## The share must still be high enough after taking off this many standard errors: the more
## the fights differ, the more proof it takes.
@export var sure_errors: float = 1.0
