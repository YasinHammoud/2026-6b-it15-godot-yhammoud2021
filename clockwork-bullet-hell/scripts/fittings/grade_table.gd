class_name GradeTable
extends Resource
## Hidden fitting grades D..S: floor odds, shop prices and the dealing of fittings
## (data/fittings/grade_table.tres). Pure functions; callers pass their own RNG.

const PATH := "res://data/fittings/grade_table.tres"
const TOP := 4

static var _shared: GradeTable

## Grade weights (D, C, B, A, S) for floors 1, 2 and 3.
@export var floor_odds: Array[PackedFloat32Array] = []
## Shop price in cogs per grade (D..S).
@export var prices: PackedInt32Array = PackedInt32Array()
## An S fitting's shop price is rolled between these (inclusive) instead.
@export var s_price_min: int = 80
@export var s_price_max: int = 110
## Chance that a boss room offers the boss's own fitting.
@export var boss_chance: float = 0.2
## Lowest grade a boss room deals (2 = B).
@export var boss_min_grade: int = 2


static func shared() -> GradeTable:
	if _shared == null:
		_shared = load(PATH) as GradeTable
	return _shared


## The odds row for a stage (clamped to floors 1..3).
func floor_row(stage: int) -> PackedFloat32Array:
	return floor_odds[clampi(stage, 1, floor_odds.size()) - 1]


## A grade between `lo` and `hi`, weighted by the stage's row. All-zero weights: uniform.
func roll_grade(stage: int, lo: int, hi: int, rng: RandomNumberGenerator) -> int:
	lo = clampi(lo, 0, TOP)
	hi = clampi(hi, lo, TOP)
	var row: PackedFloat32Array = floor_row(stage)
	var total := 0.0
	for g in range(lo, hi + 1):
		total += row[g]
	if total <= 0.0:
		return rng.randi_range(lo, hi)
	var pick: float = rng.randf() * total
	for g in range(lo, hi + 1):
		pick -= row[g]
		if pick < 0.0:
			return g
	return hi


func price(grade: int) -> int:
	return prices[clampi(grade, 0, prices.size() - 1)]


## The shop price for a fitting of `grade`: S rolls s_price_min..s_price_max with `rng`.
func price_for(grade: int, rng: RandomNumberGenerator) -> int:
	if grade >= TOP:
		return rng.randi_range(s_price_min, s_price_max)
	return price(grade)


## Picks up to `count` fittings of `pool`. Nothing below `min_grade` unless nothing
## else is left; a second pick stays within one grade of the first (nearest if none).
## `first` (if given) is the first pick. Fittings whose `min_stage` is above `stage` are never dealt.
func deal(pool: Array[FittingData], count: int, stage: int, min_grade: int, rng: RandomNumberGenerator, first: FittingData = null) -> Array[FittingData]:
	var candidates: Array[FittingData] = []
	for f in pool:
		if f != null and f != first and f.min_stage <= stage:
			candidates.append(f)
	if candidates.any(func(f: FittingData) -> bool: return f.grade >= min_grade):
		candidates = candidates.filter(func(f: FittingData) -> bool: return f.grade >= min_grade)
	var picked: Array[FittingData] = []
	if first != null:
		picked.append(first)
	while picked.size() < count and not candidates.is_empty():
		var lo: int = min_grade
		var hi: int = TOP
		if not picked.is_empty():
			lo = maxi(lo, picked[0].grade - 1)
			hi = picked[0].grade + 1
		var want: int = roll_grade(stage, lo, hi, rng)
		var group: Array[FittingData] = _nearest(candidates, want)
		var got: FittingData = group[rng.randi() % group.size()]
		picked.append(got)
		candidates.erase(got)
	return picked


func _nearest(candidates: Array[FittingData], want: int) -> Array[FittingData]:
	var best := 99
	var group: Array[FittingData] = []
	for f in candidates:
		var d: int = absi(f.grade - want)
		if d < best:
			best = d
			group.clear()
		if d == best:
			group.append(f)
	return group
