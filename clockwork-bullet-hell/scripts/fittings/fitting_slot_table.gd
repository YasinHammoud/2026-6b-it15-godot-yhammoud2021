class_name FittingSlotTable
extends Resource
## How many fittings of each slot a watch tier can hold (docs/GDD.md "Watch
## fittings"). One shared .tres: data/fittings/slot_table.tres. Each array is
## [Balance, Barrel, Gear Train]; 0 = that slot is closed.

@export var brass: PackedInt32Array = PackedInt32Array([1, 1, 0])
@export var silver: PackedInt32Array = PackedInt32Array([1, 1, 1])
@export var gold: PackedInt32Array = PackedInt32Array([1, 1, 2])


## Slots of `slot` a watch of `tier` (1-3) has.
func capacity(tier: int, slot: FittingData.Slot) -> int:
	var row: PackedInt32Array = brass if tier <= 1 else (silver if tier == 2 else gold)
	return row[slot] if slot < row.size() else 0
