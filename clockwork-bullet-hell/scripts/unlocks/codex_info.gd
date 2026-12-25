class_name CodexInfo
## How the codex shows each kind of resource: WatchUnlock, EnemyData, BossData,
## FittingData, PartData and StoryEntry. Unknown things only give `hint()`.


static func is_known(subject: Resource) -> bool:
	if subject is WatchUnlock:
		return Unlocks.is_unlocked(subject)
	if subject is PartData:
		return Unlocks.owns_part(subject)
	if subject is StoryEntry:
		return (subject as StoryEntry).is_known()
	if subject is BossData and (subject as BossData).part and Unlocks.owns_part((subject as BossData).part):
		return true  # beaten before the codex kept count
	return Unlocks.codex.has_seen(subject)


static func title(subject: Resource) -> String:
	if subject is WatchUnlock:
		return (subject as WatchUnlock).watch.display_name
	if subject is StoryEntry:
		return (subject as StoryEntry).title
	return subject.get(&"display_name")


## The facts, under the name.
static func info(subject: Resource) -> String:
	if subject is WatchUnlock:
		var unlock := subject as WatchUnlock
		return _t("Tier %d watch\n%s\nEarly: up to -%d tick") % [unlock.tier, _t(unlock.watch.description), unlock.watch.tick_cost]
	if subject is EnemyData:
		return _t("Destroyed: %d") % Unlocks.codex.kills(subject)
	if subject is BossData:
		var kind: String = "Miniboss\nDefeated: %d" if (subject as BossData).mini_boss else "Boss\nDefeated: %d"
		return _t(kind) % Unlocks.codex.kills(subject)
	if subject is FittingData:
		var slot: String = ["Balance", "Barrel", "Gear train"][(subject as FittingData).slot]
		return _t("%s fitting\n%s") % [_t(slot), _t((subject as FittingData).description)] + _tuned_text(subject)
	if subject is PartData:
		return _t("Boss part\n%s") % _t((subject as PartData).description)
	return ""


## What tuning it adds, once it was tuned.
static func _tuned_text(fitting: FittingData) -> String:
	if fitting.tuned == null or not Unlocks.codex.has_seen(fitting.tuned):
		return ""
	return "\n" + _t("Tuned: %s") % _t(fitting.tuned.tuned_text)


## The story line, in the master's or the apprentice's words.
static func lore(subject: Resource) -> String:
	if subject is StoryEntry:
		return (subject as StoryEntry).text
	var source: Resource = (subject as WatchUnlock).watch if subject is WatchUnlock else subject
	var line: String = source.get(&"lore")
	return _t("\"%s\"") % _t(line) if line != "" else ""


static func hint(subject: Resource) -> String:
	if subject is WatchUnlock:
		var unlock := subject as WatchUnlock
		if unlock.is_crafted():
			return _t("Tier %d watch\nAssembled at the workshop bench") % unlock.tier
		if unlock.needs_folio:
			return _t("Tier %d watch\nIts folio hides in the tower") % unlock.tier
		return _t("Tier %d watch\n\"%s\"") % [unlock.tier, _t(unlock.hint)]
	if subject is StoryEntry:
		return (subject as StoryEntry).hint
	if subject is EnemyData or subject is BossData:
		return "Not met yet"
	if subject is PartData:
		return "Dropped by a boss"
	if subject is FittingData and (subject as FittingData).hint != "":
		return (subject as FittingData).hint
	return "Not fitted yet"


## A static function has no tr().
static func _t(text: String) -> String:
	return TranslationServer.translate(text)


## Its picture; only the first frame of an animation sheet.
static func picture(subject: Resource) -> Texture2D:
	var frames := Vector2i.ONE
	var texture: Texture2D
	if subject is WatchUnlock:
		texture = (subject as WatchUnlock).watch.icon
	elif subject is EnemyData or subject is BossData:
		texture = subject.get(&"portrait")
		frames = subject.get(&"portrait_frames")
	else:
		texture = subject.get(&"icon")
		if subject is StoryEntry:
			frames = (subject as StoryEntry).icon_frames
	if texture == null or frames == Vector2i.ONE:
		return texture
	var frame := AtlasTexture.new()
	frame.atlas = texture
	frame.region = Rect2(Vector2.ZERO, texture.get_size() / Vector2(frames))
	return frame
