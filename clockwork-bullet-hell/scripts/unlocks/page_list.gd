class_name PageList
extends Resource
## The loose pages (StoryEntry) hidden on one floor, in reading order. One .tres per
## floor in data/codex/pages/, set as `pages` on treasure chests and sealed cases.

@export var pages: Array[StoryEntry] = []


## The first page not found yet, so they turn up in order. Null once all are found.
func next_missing() -> StoryEntry:
	for page in pages:
		if not page.is_known():
			return page
	return null