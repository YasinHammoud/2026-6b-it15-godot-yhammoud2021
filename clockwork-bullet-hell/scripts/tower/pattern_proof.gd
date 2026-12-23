class_name PatternProof
extends RefCounted
## How often the player gave one answer in one situation and how often otherwise, with the
## same weights as habits. Only like is compared with like: notes with the same options (see
## NoteTable) inside and outside the situation. Notes without a counterpart don't count.

const OUTSIDE: int = 0
const INSIDE: int = 1

## Of both sides: [outside, inside].
var notes: PackedInt32Array = [0, 0]
var fights: PackedInt32Array = [0, 0]
var climbs: PackedInt32Array = [0, 0]
## Worth this many fights of the same weight.
var effective: PackedFloat64Array = [0.0, 0.0]

## Per climb, third of it, half and kind of options: weight outside, inside, weight of the answer
## outside, inside.
var _sums: PackedFloat64Array = []
var _kinds: int = 0


## With `same`, another situation, that one must be the same on both sides too: what is left
## is what this situation adds to it.
static func measure(table: NoteTable, situation: int, answer: int, rules: ProofRules, same: int = -1) -> PatternProof:
	var proof := PatternProof.new()
	proof._kinds = table.option_kinds * 2
	proof._sums.resize((table.climbs.size() - 1) * 6 * proof._kinds * 4)
	var inside := table.cells_inside(situation)
	var control := table.cells_inside(same) if same >= 0 else PackedByteArray()
	control.resize(inside.size())
	var kinds := proof._kinds_with_both(table, inside, control, answer)
	var weights: Array[float] = [0.0, 0.0]
	var squares: Array[float] = [0.0, 0.0]
	var turn: Array[int] = [0, 0]
	for c in table.climbs.size() - 1:
		var climb_fights: Array[int] = [0, 0]
		for f in range(table.climbs[c], table.climbs[c + 1]):
			var count: Array[int] = [0, 0]
			for i in range(table.fights[f], table.fights[f + 1]):
				if table.choices[i][answer] > 0.0 and kinds[table.options[i] * 2 + control[table.cells[i]]]:
					count[inside[table.cells[i]]] += 1
			if count[OUTSIDE] + count[INSIDE] == 0:
				continue
			# Fights with this situation are split evenly between the halves, and so are the rest.
			var which := INSIDE if count[INSIDE] > 0 else OUTSIDE
			var start := (c * 6 + table.thirds[f] * 2 + turn[which] % 2) * proof._kinds * 4
			turn[which] += 1
			var weight: Array[float] = [0.0, 0.0]
			for side in 2:
				if count[side] > 0:
					var vote := table.fight_ages[f] * minf(float(count[side]) / rules.full_fight_notes, 1.0)
					weight[side] = vote / count[side]
					weights[side] += vote
					squares[side] += vote * vote
					proof.notes[side] += count[side]
					proof.fights[side] += 1
					climb_fights[side] += 1
			for i in range(table.fights[f], table.fights[f + 1]):
				var kind := table.options[i] * 2 + control[table.cells[i]]
				if table.choices[i][answer] > 0.0 and kinds[kind]:
					var side := inside[table.cells[i]]
					proof._sums[start + kind * 4 + side] += weight[side]
					if table.given[i] == answer:
						proof._sums[start + kind * 4 + 2 + side] += weight[side]
		for side in 2:
			proof.climbs[side] += int(climb_fights[side] > 0)
	for side in 2:
		proof.effective[side] = weights[side] * weights[side] / squares[side] if squares[side] > 0.0 else 0.0
	return proof


## Shares outside (x) and inside (y), as if both sides had the same mix of options. Zeros if
## there is nothing to compare. Without one climb, or of one half (0 or 1) if asked.
func shares(without_climb: int = -1, half: int = -1) -> Vector2:
	var sum := Vector2.ZERO
	var weights: float = 0.0
	for kind in _kinds:
		var parts: Array[float] = [0.0, 0.0, 0.0, 0.0]
		for group in _sums.size() / (_kinds * 4):
			if group / 6 != without_climb and (half < 0 or group % 2 == half):
				for i in 4:
					parts[i] += _sums[(group * _kinds + kind) * 4 + i]
		if parts[OUTSIDE] > 0.0 and parts[INSIDE] > 0.0:
			var weight := parts[OUTSIDE] * parts[INSIDE] / (parts[OUTSIDE] + parts[INSIDE])
			sum += weight * Vector2(parts[2] / parts[OUTSIDE], parts[3] / parts[INSIDE])
			weights += weight
	return (sum / weights).clampf(0.0, 1.0) if weights > 0.0 else Vector2.ZERO


func difference(without_climb: int = -1, half: int = -1) -> float:
	var both := shares(without_climb, half)
	return both.y - both.x


## The difference if notes are only compared with others from the same third of the same climb.
## Things that change in the course of every climb, like health, don't look connected then.
func difference_nearby() -> float:
	var sum: float = 0.0
	var weights: float = 0.0
	for first in range(0, _sums.size(), _kinds * 8):  # both halves
		for kind in _kinds:
			var parts: Array[float] = [0.0, 0.0, 0.0, 0.0]
			for i in 4:
				parts[i] = _sums[first + kind * 4 + i] + _sums[first + (_kinds + kind) * 4 + i]
			if parts[OUTSIDE] > 0.0 and parts[INSIDE] > 0.0:
				var weight := parts[OUTSIDE] * parts[INSIDE] / (parts[OUTSIDE] + parts[INSIDE])
				sum += weight * (parts[3] / parts[INSIDE] - parts[2] / parts[OUTSIDE])
				weights += weight
	return sum / weights if weights > 0.0 else 0.0


## Per kind of options (twice, for `control`): 1 if there are notes on both sides.
func _kinds_with_both(table: NoteTable, inside: PackedByteArray, control: PackedByteArray, answer: int) -> PackedByteArray:
	var sides: PackedByteArray = []
	sides.resize(_kinds)
	for i in table.given.size():
		if table.choices[i][answer] > 0.0:
			sides[table.options[i] * 2 + control[table.cells[i]]] |= 1 << inside[table.cells[i]]
	for kind in _kinds:
		sides[kind] = int(sides[kind] == 3)
	return sides
