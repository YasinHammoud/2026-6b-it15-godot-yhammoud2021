class_name PatternWords
extends RefCounted
## The sentences of personal patterns, e.g. "In a boss fight with low health, you reach for
## your watch in danger about 9 of 10 times (otherwise 3 of 10)." The situation comes first; the
## answer's text has the rest, so that each language can keep its own word order.

## Pieces that say what kind of fight it is ...
const FIGHTS: Dictionary[String, String] = {
	"against=boss": "in a boss fight",
	"against=room": "in an ordinary fight",
	"fight=start": "at the start of a fight",
	"fight=running": "in the middle of a fight",
	"against=boss,fight=start": "at the start of a boss fight",
	"against=boss,fight=running": "in the middle of a boss fight",
	"against=room,fight=start": "at the start of an ordinary fight",
	"against=room,fight=running": "in the middle of an ordinary fight",
}
## ... and those that come after "with".
const STATES: Dictionary[String, String] = {
	"enemies=one": "only one enemy left",
	"enemies=few": "two or three enemies left",
	"enemies=many": "four or more enemies",
	"health=low": "low health",
	"health=fine": "enough health",
	"wound=yes": "a fully wound watch",
	"wound=no": "a watch that isn't fully wound",
	"bullets=few": "few bullets around you",
	"bullets=many": "many bullets around you",
}
const ANSWERS: Dictionary[String, String] = {
	"danger:through": "{when}, you dash through about {often} of 10 shots (otherwise {otherwise} of 10).",
	"danger:away": "{when}, you dash out of the way of about {often} of 10 shots (otherwise {otherwise} of 10).",
	"danger:walk": "{when}, you walk out of the way of about {often} of 10 shots (otherwise {otherwise} of 10).",
	"danger:watch": "{when}, you reach for your watch in danger about {often} of 10 times (otherwise {otherwise} of 10).",
	"watch:need": "{when}, about {often} of 10 times you only use your watch once you're in trouble (otherwise {otherwise} of 10).",
	"watch:once": "{when}, you use your watch as soon as it is wound about {often} of 10 times (otherwise {otherwise} of 10).",
	"watch:saved": "{when}, you keep your watch wound and wait about {often} of 10 times (otherwise {otherwise} of 10).",
	"watch:between": "{when}, you wait a few seconds before using your wound watch about {often} of 10 times (otherwise {otherwise} of 10).",
	"distance:close": "{when}, you fight up close about {often} of 10 times (otherwise {otherwise} of 10).",
	"distance:middle": "{when}, you keep a medium distance about {often} of 10 times (otherwise {otherwise} of 10).",
	"distance:far": "{when}, you fight from far away about {often} of 10 times (otherwise {otherwise} of 10).",
	"cover:behind": "{when}, you stay behind cover about {often} of 10 times (otherwise {otherwise} of 10).",
	"cover:open": "{when}, you fight without cover about {often} of 10 times (otherwise {otherwise} of 10).",
	"spot:corner": "{when}, you fight in a corner about {often} of 10 times (otherwise {otherwise} of 10).",
	"spot:wall": "{when}, you stay close to a wall about {often} of 10 times (otherwise {otherwise} of 10).",
	"spot:floor": "{when}, you stay away from the walls about {often} of 10 times (otherwise {otherwise} of 10).",
}


## Empty for something this version doesn't know.
static func sentence(finding: TowerFinding) -> String:
	var when := _situation(finding.data.get("when"))
	var answer: String = ANSWERS.get("%s:%s" % [finding.data.get("question"), finding.data.get("answer")], "")
	if when.is_empty() or answer.is_empty():
		return ""
	return TowerWords.translate(answer).format({"when": when[0].to_upper() + when.substr(1),
		"often": TowerWords.tenths(finding.share), "otherwise": TowerWords.tenths(finding.other_share)})


## In the order of NoteTable.PIECES, which reads best.
static func _situation(pieces: Variant) -> String:
	if not pieces is Dictionary:
		return ""
	var fight: PackedStringArray = []
	var states: PackedStringArray = []
	for piece in NoteTable.PIECES:
		if pieces.has(String(piece)):
			var key := "%s=%s" % [piece, pieces[String(piece)]]
			if STATES.has(key):
				states.append(TowerWords.translate(STATES[key], "with"))
			else:
				fight.append(key)
	if fight.size() + states.size() != pieces.size() or not (fight.is_empty() or FIGHTS.has(",".join(fight))):
		return ""
	var words := TowerWords.translate(FIGHTS[",".join(fight)]) if fight else ""
	match [fight.is_empty(), states.size()]:
		[false, 0]:
			return words
		[false, 1]:
			return TowerWords.translate("{fight} with {state}").format({"fight": words, "state": states[0]})
		[true, 1]:
			return TowerWords.translate("with {state}").format({"state": states[0]})
		[true, 2]:
			return TowerWords.translate("with {state} and {other}").format({"state": states[0], "other": states[1]})
	return ""
