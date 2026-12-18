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
		return "Tier %d watch\n%s\nEarly: up to -%d tick" % [unlock.tier, unlock.watch.description, unlock.watch.tick_cost]
	if subject is EnemyData:
		return "Destroyed: %d" % Unlocks.codex.kills(subject)
	if subject is BossData:
		return "Boss\nDefeated: %d" % Unlocks.codex.kills(subject)
	if subject is FittingData:
		var slot: String = ["Balance", "Barrel", "Gear train"][(subject as FittingData).slot]
		return "%s fitting\n%s" % [slot, (subject as FittingData).description]
	if subject is PartData:
		return "Boss part\n%s" % (subject as PartData).description
	return ""


## The story line, in the master's or the apprentice's words.
static func lore(subject: Resource) -> String:
	if subject is StoryEntry:
		return (subject as StoryEntry).text
	var source: Resource = (subject as WatchUnlock).watch if subject is WatchUnlock else subject
	var line: String = source.get(&"lore")
	return "\"%s\"" % line if line != "" else ""


static func hint(subject: Resource) -> String:
	if subject is WatchUnlock:
		var unlock := subject as WatchUnlock
		if unlock.is_crafted():
			return "Tier %d watch\nAssembled at the workshop bench" % unlock.tier
		if unlock.needs_folio:
			return "Tier %d watch\nIts folio hides in the tower" % unlock.tier
		return "Tier %d watch\n\"%s\"" % [unlock.tier, unlock.hint]
	if subject is StoryEntry:
		return (subject as StoryEntry).hint
	if subject is EnemyData or subject is BossData:
		return "Not met yet"
	if subject is PartData:
		return "Dropped by a boss"
	return "Not fitted yet"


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
