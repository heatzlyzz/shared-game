class_name Secrets
extends RefCounted
## The little secrets of the game. Nobody needs them, and nothing says where they are.
## Which ones you have found is kept in Career.records["secrets"].

## All of them. What each one does: street_secrets.gd (the first five), gameplay/purple_fire.gd, main/menu_words.gd.
const ALL: Array[String] = ["sign", "tag", "crate", "cake", "flight", "fire", "word"]
## So many are enough for the first trophy.
const SOME := 3


## Remembers a secret. Says whether it was new.
static func find(id: String) -> bool:
	if not ALL.has(id) or has(id):
		return false
	Career.records.get_or_add("secrets", {})[id] = 1
	Career.save()
	if count() >= SOME:
		Settings.win_trophy("nosy")
	if count() >= ALL.size():
		Settings.win_trophy("secrets")
	return true


static func has(id: String) -> bool:
	return Career.records.get("secrets", {}).get(id, 0) == 1


static func count() -> int:
	return ALL.filter(has).size()
