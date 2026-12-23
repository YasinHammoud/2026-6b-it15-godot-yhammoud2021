class_name PatternWords
extends RefCounted
## The sentences of personal patterns, e.g. "In a boss fight, you use your watch against about
## 9 of 10 shots you react to (otherwise 3 of 10)." The situation comes first and brings its own
## comma; the answer's text has the rest. So each language can keep its own word order.

## Situations with words of their own, by their pieces in the order of NoteTable.PIECES.
const SITUATIONS: Dictionary[String, String] = {
	"against=boss": "In a boss fight,",
	"against=room": "In an ordinary fight,",
	"fight=start": "At the start of a fight,",
	"fight=running": "In the middle of a fight,",
	"against=boss,fight=start": "At the start of a boss fight,",
	"against=boss,fight=running": "In the middle of a boss fight,",
	"against=room,fight=start": "At the start of an ordinary fight,",
	"against=room,fight=running": "In the middle of an ordinary fight,",
	"enemies=one": "When only one enemy is left,",
	"enemies=few": "When two or three enemies are left,",
	"enemies=many": "Against four or more enemies,",
	"against=boss,enemies=one": "When the boss is alone,",
	"against=boss,enemies=few": "When the boss has one or two helpers,",
	"against=boss,enemies=many": "When the boss has several helpers,",
	"against=room,enemies=one": "When only one enemy is left in an ordinary fight,",
	"against=room,enemies=few": "When two or three enemies are left in an ordinary fight,",
	"against=room,enemies=many": "In an ordinary fight against four or more enemies,",
	"fight=start,enemies=one": "At the start of a fight against a single enemy,",
	"fight=start,enemies=few": "At the start of a fight against two or three enemies,",
	"fight=start,enemies=many": "At the start of a fight against four or more enemies,",
	"fight=running,enemies=one": "When only one enemy is left in the middle of a fight,",
	"fight=running,enemies=few": "When two or three enemies are left in the middle of a fight,",
	"fight=running,enemies=many": "In the middle of a fight against four or more enemies,",
	"health=low": "With low health,",
	"health=fine": "While you have plenty of health,",
	"wound=yes": "While your watch is fully wound,",
	"wound=no": "While your watch isn't fully wound,",
	"bullets=few": "When few bullets are around,",
	"bullets=many": "When many bullets are around,",
}
## The other pairs are put together: "When {state}," or "When {state} and {other},". {fight} is
## one of FIGHTS, or left out together with the space before it.
const STATES: Dictionary[String, String] = {
	"enemies=one": "only one enemy is left",
	"enemies=few": "two or three enemies are left",
	"enemies=many": "there are four or more enemies",
	"health=low": "your health is low {fight}",
	"health=fine": "you have plenty of health {fight}",
	"wound=yes": "your watch is fully wound {fight}",
	"wound=no": "your watch isn't fully wound {fight}",
	"bullets=few": "few bullets are around {fight}",
	"bullets=many": "many bullets are around {fight}",
}
const FIGHTS: Dictionary[String, String] = {
	"against=boss": "in a boss fight",
	"against=room": "in an ordinary fight",
	"fight=start": "at the start of a fight",
	"fight=running": "in the middle of a fight",
}
## Per answer: the sentence for up to 9 of 10, and the one for 10 of 10. Being hit is no answer,
## so these are only true about shots the player reacts to; only `walk` counts the hits too.
const ANSWERS: Dictionary[String, Array] = {
	"danger:through": ["{when} you dash through about {often} of 10 shots you react to {otherwise}.",
		"{when} you almost always dash through the shots you react to {otherwise}."],
	"danger:away": ["{when} you dash out of the way of about {often} of 10 shots you react to {otherwise}.",
		"{when} you almost always dash out of the way of the shots you react to {otherwise}."],
	"danger:walk": ["{when} you walk out of the way of about {often} of 10 shots {otherwise}.",
		"{when} you almost always just walk out of the way of shots {otherwise}."],
	"danger:watch": ["{when} you use your watch against about {often} of 10 shots you react to {otherwise}.",
		"{when} you almost always use your watch against the shots you react to {otherwise}."],
	"watch:need": ["{when} about {often} of 10 times you only use your watch once you're in trouble {otherwise}.",
		"{when} you almost always wait until you're in trouble before you use your watch {otherwise}."],
	"watch:once": ["{when} about {often} of 10 times you use your watch as soon as it is wound {otherwise}.",
		"{when} you almost always use your watch as soon as it is wound {otherwise}."],
	"watch:saved": ["{when} about {often} of 10 times you keep your watch wound and wait {otherwise}.",
		"{when} you almost always keep your watch wound and wait {otherwise}."],
	"watch:between": ["{when} about {often} of 10 times you wait a few seconds once your watch is wound before you use it {otherwise}.",
		"{when} you almost always wait a few seconds once your watch is wound before you use it {otherwise}."],
	"distance:close": ["{when} you stay close to your enemies about {often} of 10 times {otherwise}.",
		"{when} you almost always stay close to your enemies {otherwise}."],
	"distance:middle": ["{when} you keep a medium distance about {often} of 10 times {otherwise}.",
		"{when} you almost always keep a medium distance {otherwise}."],
	"distance:far": ["{when} you keep far away from your enemies about {often} of 10 times {otherwise}.",
		"{when} you almost always keep far away from your enemies {otherwise}."],
	"cover:behind": ["{when} you stay behind cover about {often} of 10 times {otherwise}.",
		"{when} you almost always stay behind cover {otherwise}."],
	"cover:open": ["{when} about {often} of 10 times you stay in the open even with cover nearby {otherwise}.",
		"{when} you almost always stay in the open even with cover nearby {otherwise}."],
	"spot:corner": ["{when} you stand in a corner about {often} of 10 times {otherwise}.",
		"{when} you almost always stand in a corner {otherwise}."],
	"spot:wall": ["{when} about {often} of 10 times you stay along a wall, but out of the corners {otherwise}.",
		"{when} you almost always stay along a wall, but out of the corners {otherwise}."],
	"spot:floor": ["{when} you stay away from the walls about {often} of 10 times {otherwise}.",
		"{when} you almost always stay away from the walls {otherwise}."],
}


## Empty for something this version doesn't know.
static func sentence(finding: TowerFinding) -> String:
	var when := _situation(finding.data.get("when"))
	var texts: Array = ANSWERS.get("%s:%s" % [finding.data.get("question"), finding.data.get("answer")], [])
	if when.is_empty() or texts.is_empty():
		return ""
	var often := TowerWords.tenths(finding.share)
	var rarely := TowerWords.tenths(finding.other_share)
	var otherwise := TowerWords.translate("(otherwise almost never)") if rarely == 0 else TowerWords.translate("(otherwise {n} of 10)").format({"n": rarely})
	return TowerWords.translate(texts[int(often == 10)]).format({"when": when, "often": often, "otherwise": otherwise})


static func _situation(pieces: Variant) -> String:
	if not pieces is Dictionary:
		return ""
	var keys: PackedStringArray = []
	for piece in NoteTable.PIECES:
		if pieces.has(String(piece)):
			keys.append("%s=%s" % [piece, pieces[String(piece)]])
	if keys.is_empty() or keys.size() != pieces.size():
		return ""
	var own := ",".join(keys)
	if SITUATIONS.has(own):
		return TowerWords.translate(SITUATIONS[own])
	if keys.size() != 2 or not STATES.has(keys[1]):
		return ""
	var state := TowerWords.translate(STATES[keys[1]])
	if FIGHTS.has(keys[0]):
		return TowerWords.translate("When {state},").format({"state": state.format({"fight": TowerWords.translate(FIGHTS[keys[0]])})})
	if not STATES.has(keys[0]):
		return ""
	var both := TowerWords.translate("When {state} and {other},").format({"state": TowerWords.translate(STATES[keys[0]]), "other": state})
	return both.replace(" {fight}", "")
