class_name FittingPairTable
extends Resource
## Every fitting pair in the game (data/fittings/pair_table.tres).

@export var pairs: Array[FittingPair] = []


## The pairs that `worn` completes.
func active(worn: Array[FittingData]) -> Array[FittingPair]:
	var out: Array[FittingPair] = []
	for pair in pairs:
		var ids: Array = worn.map(func(f: FittingData) -> StringName: return f.id)
		if pair.first in ids and pair.second in ids:
			out.append(pair)
	return out