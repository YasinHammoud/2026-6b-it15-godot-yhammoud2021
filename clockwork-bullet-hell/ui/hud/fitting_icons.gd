class_name FittingIcons
extends Control
## The worn watch's fittings under the wristwatch, no text: one placed frame per
## slot (Slot1..Slot4, each with an Icon), always in the order Balance, Barrel,
## Gear Train; frames past the watch's slot count hide. A fitting keeps its frame
## as long as it is worn. While you stand at a fitting, `Glow` pulses on the frame
## it would go into. The full list with names is on the pause screen.

const PULSE_SECONDS := 0.45
const GLOW_LOW := 0.65

var _fittings: FittingSlots
## Slot -> what each of its frames shows (null: empty).
var _places: Dictionary[int, Array] = {}
var _pulse: Tween

@onready var _frames: Array[TextureRect] = [$Slot1, $Slot2, $Slot3, $Slot4]
@onready var _glow: TextureRect = $Glow


func bind(fittings: FittingSlots) -> void:
	_fittings = fittings
	fittings.changed.connect(refresh)
	refresh()


func refresh() -> void:
	if _fittings == null:
		return
	var shown: Array = []
	for slot: int in FittingData.Slot.values():
		_places[slot] = _placed(slot)
		shown.append_array(_places[slot])
	for i in _frames.size():
		var fitting: FittingData = shown[i] if i < shown.size() else null
		_frames[i].visible = i < shown.size()
		(_frames[i].get_node("Icon") as TextureRect).texture = fitting.icon if fitting else null
		(_frames[i].get_node("Icon/Tuned") as TextureRect).visible = fitting != null and fitting.is_tuned


## Lights the frame `fitting` would go into (null: none).
func point_at(fitting: FittingData) -> void:
	var at: int = frame_for(fitting)
	if _pulse:
		_pulse.kill()
	_glow.visible = at >= 0
	if at < 0:
		return
	_glow.position = _frames[at].position - (_glow.size - _frames[at].size) * 0.5
	_glow.modulate.a = 1.0
	_pulse = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	_pulse.tween_property(_glow, ^"modulate:a", GLOW_LOW, PULSE_SECONDS)
	_pulse.tween_property(_glow, ^"modulate:a", 1.0, PULSE_SECONDS)


## The frame `fitting` would go into: an empty one of its slot, else that of the
## fitting it swaps out. -1 when it can't be fitted or is worn already.
func frame_for(fitting: FittingData) -> int:
	if _fittings == null or not _fittings.can_fit(fitting) or _fittings.has(fitting):
		return -1
	var first := 0
	for slot: int in FittingData.Slot.values():
		if slot == fitting.slot:
			break
		first += _places[slot].size()
	var places: Array = _places[fitting.slot]
	var empty: int = places.find(null)
	return first + (empty if empty >= 0 else places.find(_fittings.get_fitting(fitting.slot)))


## The frames of `slot`: worn fittings stay where they were, new ones fill the gaps.
func _placed(slot: int) -> Array:
	var held: Array[FittingData] = _fittings.fittings_in(slot)
	var places: Array = _places.get(slot, []).duplicate()
	places.resize(_fittings.capacity(slot))
	for i in places.size():
		if places[i] not in held:
			places[i] = null
	for fitting in held:
		if fitting not in places and null in places:
			places[places.find(null)] = fitting
	return places
