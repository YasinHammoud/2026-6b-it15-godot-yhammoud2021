class_name BossGovernor
extends Node
## Every boss's governor, the part that brakes a clock running too fast. Up to `limit` damage
## a second (BossData.damage_limit, counted over the last WINDOW seconds, so one burst is
## fine) goes through whole; of what is above it only OVER counts. The boss itself never
## changes. Boss adds one and asks it about every hit; the HUD's GovernorGauge shows it.

signal braked

const WINDOW: float = 5.0
const OVER: float = 0.25

## Damage per second that goes through whole (0 = no governor).
var limit: float = 0.0

var _now: float = 0.0
## The whole damage of the last WINDOW seconds: when, and how much.
var _hits: Array[Vector2] = []
## What rounding left over, so small hits above the limit add up.
var _rest: float = 0.0


func _physics_process(delta: float) -> void:
	_now += delta
	while not _hits.is_empty() and _now - _hits[0].x >= WINDOW:
		_hits.pop_front()


## How much of a hit of `amount` the boss takes.
func brake(amount: int) -> int:
	if limit <= 0.0:
		return amount
	var room: float = maxf(limit * WINDOW - _taken(), 0.0)
	var whole: float = minf(float(amount), room)
	if whole > 0.0:
		_hits.append(Vector2(_now, whole))
	if whole >= amount:
		return amount
	_rest += whole + (amount - whole) * OVER
	var counted: int = floori(_rest + 0.001)
	_rest -= counted
	braked.emit()
	return counted


## 0 = idle, 1 = at the limit.
func strain() -> float:
	return clampf(_taken() / (limit * WINDOW), 0.0, 1.0) if limit > 0.0 else 0.0


func _taken() -> float:
	var sum := 0.0
	for hit in _hits:
		sum += hit.y
	return sum
