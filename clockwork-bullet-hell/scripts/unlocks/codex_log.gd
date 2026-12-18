class_name CodexLog
extends RefCounted
## What the player has met so far, for the codex (Collectibles): how often each
## enemy or boss was killed, and which of them and which fittings were seen at all.
## Owned by the Unlocks autoload (`Unlocks.codex`), which saves it in save.cfg.
## Entries are keyed by their .tres path under data/ ("enemies/ballista"), so don't
## rename those files once players have a save.

const SECTION: String = "codex"

var _seen: Dictionary[String, int] = {}


static func key(subject: Resource) -> String:
	return subject.resource_path.trim_prefix("res://data/").get_basename()


func has_seen(subject: Resource) -> bool:
	return _seen.has(key(subject))


## Times killed (0 for things that are only seen).
func kills(subject: Resource) -> int:
	return _seen.get(key(subject), 0)


## Returns true if this is the first time.
func note_seen(subject: Resource) -> bool:
	if subject == null or subject.resource_path.is_empty() or has_seen(subject):
		return false
	_seen[key(subject)] = 0
	return true


func note_killed(subject: Resource) -> void:
	note_seen(subject)
	if has_seen(subject):
		_seen[key(subject)] += 1


func save_to(cfg: ConfigFile) -> void:
	for entry in _seen:
		cfg.set_value(SECTION, entry, _seen[entry])


func load_from(cfg: ConfigFile) -> void:
	if cfg.has_section(SECTION):
		for entry in cfg.get_section_keys(SECTION):
			_seen[entry] = cfg.get_value(SECTION, entry, 0)
